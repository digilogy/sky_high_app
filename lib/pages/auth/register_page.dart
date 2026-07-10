import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get_it/get_it.dart';
import 'package:sky_high/core/services/storage_service.dart';
import 'package:sky_high/core/services/payment_service.dart';
import 'package:sky_high/core/services/api_service.dart';
import 'package:sky_high/pages/dashboard/dashboard_page.dart';
import 'dart:math' as math;
import 'dart:async';
import 'package:sky_high/core/services/localization_service.dart';

enum RegisterStep { emailInput, otpInput, profileDetails }

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  RegisterStep _currentStep = RegisterStep.emailInput;
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  Timer? _resendTimer;
  int _resendSeconds = 0;
  final LocalizationService _l10n = LocalizationService();

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    setState(() => _resendSeconds = 60);
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds > 0) {
        setState(() => _resendSeconds--);
      } else {
        _resendTimer?.cancel();
      }
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter(color: Colors.white)),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: const Color(0xFF0F172A),
      ),
    );
  }

  Future<void> _checkEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showSnackBar(_l10n.tr('enter_email'));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final dio = ApiService().dio;
      final response = await dio.post(
        '${ApiService.baseUrl}/auth/check-email',
        data: {'email': email},
      );

      if (response.data['exists'] == true) {
        setState(() => _isLoading = false);
        _showSnackBar('Email already exists. Please login instead.');
        // Navigate back to Login Screen
        if (mounted) {
          Navigator.of(context).pop();
        }
      } else {
        // Send OTP
        await _sendOtp(silent: true);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Failed to verify email. Please try again.');
    }
  }

  Future<void> _sendOtp({bool silent = false}) async {
    if (!silent) setState(() => _isLoading = true);
    try {
      final dio = ApiService().dio;
      await dio.post(
        '${ApiService.baseUrl}/auth/send-otp',
        data: {'email': _emailController.text.trim()},
      );
      setState(() {
        _currentStep = RegisterStep.otpInput;
        _isLoading = false;
      });
      _startResendTimer();
      _showSnackBar(_l10n.tr('otp_sent_success'));
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar(_l10n.tr('otp_send_failed'));
    }
  }

  String? _resetToken;

  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.isEmpty) {
      _showSnackBar(_l10n.tr('enter_otp'));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final dio = ApiService().dio;
      final response = await dio.post(
        '${ApiService.baseUrl}/auth/verify-otp',
        data: {
          'email': _emailController.text.trim(),
          'otp': otp,
          'device_fingerprint': 'SkyHighApp_Mobile_Client_v1.0',
        },
      );

      if (response.statusCode == 200) {
        final verifyData = response.data;
        _resetToken = verifyData['resetToken'];
        setState(() {
          _currentStep = RegisterStep.profileDetails;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar(_l10n.tr('invalid_otp_failed'));
    }
  }

  Future<void> _registerUser() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty) {
      _showSnackBar('Please enter your full name');
      return;
    }
    if (phone.isEmpty) {
      _showSnackBar('Please enter your phone number');
      return;
    }
    if (password.isEmpty) {
      _showSnackBar(_l10n.tr('enter_password'));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final dio = ApiService().dio;
      final response = await dio.post(
        '${ApiService.baseUrl}/auth/register',
        data: {
          'name': name,
          'phone': phone,
          'password': password,
          'email': _emailController.text.trim(),
          'verificationToken': _resetToken,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        final token = data['token'];
        final user = data['user'];

        if (token != null) {
          final storage = GetIt.I<StorageService>();
          await storage.setToken(token);
          if (user != null) {
            await storage.setUserData(user);
          }
          PaymentService().checkAndVerifyPendingPayment();
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const DashboardPage()),
              (route) => false,
            );
          }
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Registration failed. Please try again.');
    }
  }

  Widget _buildModernInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword && _obscurePassword,
        keyboardType: keyboardType,
        style: GoogleFonts.inter(color: const Color(0xFF0F172A), fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(
            color: const Color(0xFF94A3B8),
            fontSize: 15,
          ),
          prefixIcon: Icon(icon, color: const Color(0xFF94A3B8), size: 20),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    color: const Color(0xFF94A3B8),
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 20,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const _LightBackground(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final rawWidth = MediaQuery.of(context).size.width;
                final screenHeight = MediaQuery.of(context).size.height;
                final screenWidth = math.min(rawWidth, 450.0);
                return SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.08,
                        ),
                        child: Column(
                          children: [
                            SizedBox(height: screenHeight * 0.08),

                            // Premium Logo Icon
                            Container(
                              width: screenWidth * 0.25,
                              height: screenWidth * 0.25,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF3B82F6,
                                    ).withOpacity(0.05),
                                    blurRadius: 40,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                'assets/Icons/sky_high_original_logo.png',
                              ),
                            ).animate().scale(
                              duration: 800.ms,
                              curve: Curves.easeInOut,
                            ),

                            SizedBox(height: screenHeight * 0.04),

                            Text(
                                  'Sky High',
                                  style: GoogleFonts.inter(
                                    fontSize: screenWidth * 0.085,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF0F172A),
                                    letterSpacing: -0.5,
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 200.ms)
                                .slideY(begin: 0.2),

                            SizedBox(height: screenHeight * 0.01),

                            Text(
                                  _currentStep == RegisterStep.emailInput
                                      ? 'Create Account'
                                      : _currentStep == RegisterStep.otpInput
                                      ? 'Verify OTP'
                                      : 'Profile Details',
                                  style: GoogleFonts.inter(
                                    fontSize: screenWidth * 0.042,
                                    color: const Color(0xFF64748B),
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 400.ms)
                                .slideY(begin: 0.2),

                            SizedBox(height: screenHeight * 0.05),

                            // Dynamic Input Form based on current step
                            _buildFormStep(screenWidth, screenHeight),

                            SizedBox(height: screenHeight * 0.04),

                            // Back to login/home
                            if (_currentStep == RegisterStep.emailInput)
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'Already have an account? ',
                                    style: GoogleFonts.inter(
                                      color: const Color(0xFF94A3B8),
                                      fontSize: screenWidth * 0.035,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: Text(
                                      'Sign in instead',
                                      style: GoogleFonts.inter(
                                        color: const Color(0xFFF9A826),
                                        fontWeight: FontWeight.w700,
                                        fontSize: screenWidth * 0.038,
                                      ),
                                    ),
                                  ),
                                ],
                              ).animate().fadeIn(delay: 800.ms)
                            else
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    if (_currentStep == RegisterStep.otpInput) {
                                      _currentStep = RegisterStep.emailInput;
                                    } else if (_currentStep ==
                                        RegisterStep.profileDetails) {
                                      _currentStep = RegisterStep.otpInput;
                                    }
                                  });
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.arrow_back_rounded,
                                      color: Color(0xFF64748B),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Go Back',
                                      style: GoogleFonts.inter(
                                        color: const Color(0xFF64748B),
                                        fontWeight: FontWeight.w600,
                                        fontSize: screenWidth * 0.036,
                                      ),
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn(),

                            SizedBox(height: screenHeight * 0.06),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormStep(double screenWidth, double screenHeight) {
    switch (_currentStep) {
      case RegisterStep.emailInput:
        return Column(
          children: [
            _buildModernInput(
              controller: _emailController,
              hint: _l10n.tr('email_address'),
              icon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
            ).animate().fadeIn().slideY(begin: 0.1),

            SizedBox(height: screenHeight * 0.03),

            _buildActionButton(text: 'Continue', onPressed: _checkEmail),
          ],
        );

      case RegisterStep.otpInput:
        return Column(
          children: [
            Text(
              'Enter the OTP sent to ${_emailController.text}',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: const Color(0xFF64748B),
                fontSize: 14,
              ),
            ).animate().fadeIn(),
            SizedBox(height: screenHeight * 0.02),
            _buildModernInput(
              controller: _otpController,
              hint: _l10n.tr('otp_hint'),
              icon: Icons.security_rounded,
              keyboardType: TextInputType.number,
            ).animate().fadeIn().slideY(begin: 0.1),

            SizedBox(height: screenHeight * 0.015),

            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: _resendSeconds == 0 ? () => _sendOtp() : null,
                child: Text(
                  _resendSeconds > 0
                      ? "${_l10n.tr('resend_otp_in')} ${_resendSeconds}s"
                      : _l10n.tr('resend_otp'),
                  style: GoogleFonts.inter(
                    color: _resendSeconds > 0
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF3B82F6),
                    fontWeight: FontWeight.w700,
                    fontSize: screenWidth * 0.035,
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 200.ms),

            SizedBox(height: screenHeight * 0.03),

            _buildActionButton(
              text: 'Verify & Continue',
              onPressed: _verifyOtp,
            ),
          ],
        );

      case RegisterStep.profileDetails:
        return Column(
          children: [
            // Verified Email Display
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _emailController.text.trim(),
                  style: GoogleFonts.inter(
                    color: const Color(0xFF1E293B),
                    fontWeight: FontWeight.w700,
                    fontSize: screenWidth * 0.045,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF4CAF50),
                  size: 20,
                ),
              ],
            ).animate().fadeIn(),

            SizedBox(height: screenHeight * 0.03),

            // Full Name Field
            _buildFieldLabel('Full Name'),
            _buildModernInput(
              controller: _nameController,
              hint: 'Enter your full name',
              icon: Icons.person_outline_rounded,
            ).animate().fadeIn().slideY(begin: 0.1),

            SizedBox(height: screenHeight * 0.02),

            // Phone Number Field
            _buildFieldLabel('Phone Number'),
            _buildModernInput(
              controller: _phoneController,
              hint: '+91 00000 00000',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ).animate().fadeIn(delay: 50.ms).slideY(begin: 0.1),

            SizedBox(height: screenHeight * 0.02),

            // Password Field
            _buildFieldLabel('Password'),
            _buildModernInput(
              controller: _passwordController,
              hint: 'Create a secure password',
              icon: Icons.lock_outline_rounded,
              isPassword: true,
            ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

            SizedBox(height: screenHeight * 0.035),

            _buildActionButton(text: 'Continue', onPressed: _registerUser),
          ],
        );
    }
  }

  Widget _buildFieldLabel(String label) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
        child: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '* ',
                style: GoogleFonts.inter(
                  color: const Color(0xFFEF4444),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              TextSpan(
                text: label,
                style: GoogleFonts.inter(
                  color: const Color(0xFF475569),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B82F6).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    text,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ],
              ),
      ),
    ).animate().fadeIn(delay: 600.ms);
  }
}

class _LightBackground extends StatelessWidget {
  const _LightBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Subtle Blue Glow 1
        Positioned(
          top: -100,
          right: -50,
          child:
              Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF3B82F6).withOpacity(0.05),
                          const Color(0xFF3B82F6).withOpacity(0),
                        ],
                      ),
                    ),
                  )
                  .animate(onPlay: (c) => c.repeat())
                  .moveY(
                    begin: -20,
                    end: 20,
                    duration: 6.seconds,
                    curve: Curves.easeInOut,
                  ),
        ),

        // Subtle Indigo Glow 2
        Positioned(
          bottom: 100,
          left: -100,
          child:
              Container(
                    width: 400,
                    height: 400,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF101844).withOpacity(0.03),
                          const Color(0xFF101844).withOpacity(0),
                        ],
                      ),
                    ),
                  )
                  .animate(onPlay: (c) => c.repeat())
                  .moveX(
                    begin: -30,
                    end: 30,
                    duration: 8.seconds,
                    curve: Curves.easeInOut,
                  ),
        ),
      ],
    );
  }
}
