import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get_it/get_it.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sky_high/core/services/storage_service.dart';
import 'package:sky_high/core/services/localization_service.dart';
import 'package:sky_high/core/services/exam_service.dart';
import 'package:sky_high/core/services/api_service.dart';
import 'package:sky_high/pages/auth/login_page.dart';
import 'package:sky_high/pages/subscription/payment_screen.dart';
import 'package:sky_high/pages/exams/mock_test_history_page.dart';
import 'package:sky_high/pages/courses/my_certificates_page.dart';
import 'package:sky_high/main.dart';
import 'package:sky_high/core/theme/app_colors.dart';

class ProfileTab extends StatefulWidget {
  final VoidCallback onAuthStatusChanged;

  const ProfileTab({super.key, required this.onAuthStatusChanged});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  int _testCount = 0;
  int _certificateCount = 0;
  double _avgAccuracy = 0.0;
  bool _statsLoading = true;
  int? _loadedUserId;

  @override
  void initState() {
    super.initState();
    _checkAndLoadStats();
  }

  void _checkAndLoadStats() {
    final storage = GetIt.I<StorageService>();
    final user = storage.getUserData();
    if (user != null) {
      final userId = user['id'] as int?;
      if (userId != null && userId != _loadedUserId) {
        _loadedUserId = userId;
        _loadStats(userId);
      }
    } else {
      _loadedUserId = null;
    }
  }

  Future<void> _loadStats(int userId) async {
    if (!mounted) return;
    setState(() {
      _statsLoading = true;
    });

    try {
      // Load mock test results
      final examService = ExamService();
      final results = await examService.getMockTestResults(userId);
      final testCount = results.length;
      double avgAccuracy = 0.0;
      if (results.isNotEmpty) {
        avgAccuracy =
            results.map((r) => r.accuracy).reduce((a, b) => a + b) / testCount;
      }

      // Load certificates count
      final dio = ApiService().dio;
      final response = await dio.get('/certificates/my-certificates');
      int certCount = 0;
      if (response.statusCode == 200 && response.data != null) {
        final success = response.data['success'] ?? false;
        if (success) {
          final List<dynamic> certs = response.data['data'] ?? [];
          certCount = certs.length;
        }
      }

      if (mounted) {
        setState(() {
          _testCount = testCount;
          _avgAccuracy = avgAccuracy;
          _certificateCount = certCount;
          _statsLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading stats for profile: $e");
      if (mounted) {
        setState(() {
          _statsLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocalizationService();
    final storage = GetIt.I<StorageService>();
    final token = storage.getToken();
    final user = storage.getUserData();
    final isLoggedIn = token != null && token.isNotEmpty;
    final userName = user?['name'] ?? 'User';

    if (isLoggedIn && user != null && user['id'] != _loadedUserId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkAndLoadStats();
      });
    }

    if (!isLoggedIn) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                : [const Color(0xFFF8FAFC), const Color(0xFFEEF2F6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryButton.withOpacity(0.1),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryButton,
                            AppColors.primaryButton.withOpacity(0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryButton.withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        size: 44,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ).animate().scale(duration: 600.ms, curve: Curves.easeInOut),
                const SizedBox(height: 32),
                Text(
                  l10n.tr('identity_required'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onSurface,
                    letterSpacing: -0.5,
                  ),
                ).animate().slideY(begin: 0.2),
                const SizedBox(height: 12),
                Text(
                  l10n.tr('signin_sync'),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ).animate().slideY(begin: 0.2),
                const SizedBox(height: 40),
                GestureDetector(
                  onTap: () async {
                    final success = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const LoginPage(returnToPreviousPage: true),
                      ),
                    );
                    if (success == true) {
                      setState(() {});
                      widget.onAuthStatusChanged();
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: AppColors.primaryButton,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryButton.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      l10n.tr('signin_now').toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ).animate().slideY(begin: 0.2),
              ],
            ),
          ),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final firstLetter = userName.trim().isNotEmpty
        ? userName.trim()[0].toUpperCase()
        : 'U';

    return SingleChildScrollView(
      child: Column(
        children: [
          // 1. Ultra-Premium Gradient Backdrop & Avatar
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [
                            const Color(0xFF1E1B4B),
                            const Color(0xFF311042),
                            const Color(0xFF4C1D95),
                          ]
                        : [
                            AppColors.primaryButton,
                            AppColors.primaryButton.withOpacity(0.85),
                            AppColors.primaryButton.withOpacity(0.7),
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(40),
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -20,
                      right: -20,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -30,
                      left: -40,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.06),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: -50,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryButton.withOpacity(0.5),
                        AppColors.primaryButton,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryButton.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark ? const Color(0xFF0F172A) : Colors.white,
                      border: Border.all(
                        color: isDark ? const Color(0xFF0F172A) : Colors.white,
                        width: 4,
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 98,
                        height: 98,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: isDark
                                ? [
                                    const Color(0xFF1E293B),
                                    const Color(0xFF334155),
                                  ]
                                : [
                                    AppColors.primaryButton,
                                    AppColors.primaryButton.withOpacity(0.8),
                                  ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            firstLetter,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 64),

          // 2. Identity Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                Text(
                  userName,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onSurface,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?['email'] ?? 'student@skyhigh.com',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                _buildMemberStatusBadge(user?['subscription_status'] == 'paid'),
              ],
            ),
          ),

          // 3. User Statistics Dashboard
          Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: _statsLoading
                      ? _buildStatsLoadingShimmer(isDark)
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatMetricItem(
                              label: 'Tests Taken',
                              value: '$_testCount',
                              icon: Icons.assignment_rounded,
                              iconColor: AppColors.primaryButton,
                              onTap: () {
                                final userId = user?['id'] as int? ?? 14;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        MockTestHistoryPage(userId: userId),
                                  ),
                                );
                              },
                            ),
                            _buildStatSeparator(isDark),
                            _buildStatMetricItem(
                              label: 'Avg. Score',
                              value: _testCount > 0
                                  ? '${_avgAccuracy.toStringAsFixed(0)}%'
                                  : '-',
                              icon: Icons.analytics_rounded,
                              iconColor: AppColors.primaryButton,
                              onTap: () {
                                final userId = user?['id'] as int? ?? 14;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        MockTestHistoryPage(userId: userId),
                                  ),
                                );
                              },
                            ),
                            _buildStatSeparator(isDark),
                            _buildStatMetricItem(
                              label: 'Certificates',
                              value: '$_certificateCount',
                              icon: Icons.workspace_premium_rounded,
                              iconColor: AppColors.primaryButton,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const MyCertificatesPage(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                ),
              )
              .animate()
              .fadeIn(delay: 100.ms)
              .slideY(begin: 0.1, duration: 400.ms),

          // 4. Action List (Settings Style)
          Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader('Progress & Achievements'),
                    _buildSettingsItem(
                      Icons.person_outline_rounded,
                      l10n.tr('edit_profile'),
                      () => _showWIPAlert(context, 'Edit Profile'),
                      subtitle: 'Update your personal information',
                      gradientColors: [
                        AppColors.primaryButton,
                        AppColors.primaryButton.withOpacity(0.6),
                      ],
                    ),
                    _buildSettingsItem(
                      Icons.assignment_turned_in_outlined,
                      l10n.tr('test_results'),
                      () {
                        final userId = user?['id'] as int? ?? 14;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MockTestHistoryPage(userId: userId),
                          ),
                        );
                      },
                      subtitle: 'View detailed performance statistics',
                      gradientColors: [
                        AppColors.primaryButton,
                        AppColors.primaryButton.withOpacity(0.6),
                      ],
                    ),
                    _buildSettingsItem(
                      Icons.card_membership_rounded,
                      l10n.tr('my_certificates'),
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MyCertificatesPage(),
                          ),
                        );
                      },
                      subtitle: 'Access earned course certificates',
                      gradientColors: [
                        AppColors.primaryButton,
                        AppColors.primaryButton.withOpacity(0.6),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildSectionHeader('Preferences & Account'),
                    _buildSettingsItem(
                      Icons.workspace_premium_outlined,
                      l10n.tr('premium_status'),
                      () {
                        if (user?['subscription_status'] == 'paid') {
                          _showPlanDetailsSheet(context);
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PaymentScreen(),
                            ),
                          ).then((_) {
                            setState(() {});
                            widget.onAuthStatusChanged();
                          });
                        }
                      },
                      subtitle: 'Manage subscription benefits',
                      isPremium: true,
                      premiumStatus: user?['subscription_status'] ?? 'free',
                      gradientColors: [
                        AppColors.primaryButton,
                        AppColors.primaryButton.withOpacity(0.6),
                      ],
                    ),
                    _buildSettingsItem(
                      Icons.palette_outlined,
                      'Appearance',
                      () => _showThemePreferenceSheet(context),
                      subtitle: 'Choose between Light and Dark themes',
                      gradientColors: [
                        AppColors.primaryButton,
                        AppColors.primaryButton.withOpacity(0.6),
                      ],
                    ),
                    _buildSettingsItem(
                      Icons.logout_rounded,
                      l10n.tr('logout'),
                      () => _showLogoutDialog(context),
                      subtitle: 'Log out of your current session',
                      isDestructive: true,
                      gradientColors: [
                        const Color(0xFFF87171),
                        const Color(0xFFEF4444),
                      ],
                    ),
                  ],
                ),
              )
              .animate()
              .fadeIn(delay: 200.ms)
              .slideY(begin: 0.1, duration: 400.ms),
          const SizedBox(height: 120), // padding for bottom nav
        ],
      ),
    );
  }

  Widget _buildMemberStatusBadge(bool isPremium) {
    if (isPremium) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryButton,
              AppColors.primaryButton.withOpacity(0.75),
            ],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryButton.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.workspace_premium_rounded,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              'ELITE MEMBER',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PaymentScreen()),
        ).then((_) {
          setState(() {});
          widget.onAuthStatusChanged();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primaryButton,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryButton.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Text(
              'UPGRADE TO ELITE',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12, top: 12),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : AppColors.primaryButton,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildStatsLoadingShimmer(bool isDark) {
    final baseCol = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final highlightCol = isDark
        ? const Color(0xFF475569)
        : const Color(0xFFF1F5F9);
    return Shimmer.fromColors(
      baseColor: baseCol,
      highlightColor: highlightCol,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(
          3,
          (index) => Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 18,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 68,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatMetricItem({
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatSeparator(bool isDark) {
    return Container(
      height: 40,
      width: 1,
      color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
    );
  }

  Widget _buildSettingsItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    String? subtitle,
    bool isPremium = false,
    String premiumStatus = 'free',
    bool isDestructive = false,
    Widget? trailing,
    required List<Color> gradientColors,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white10 : const Color(0xFFF1F5F9),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDestructive
                          ? [const Color(0xFFF87171), const Color(0xFFEF4444)]
                          : gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color:
                            (isDestructive
                                    ? const Color(0xFFEF4444)
                                    : gradientColors.first)
                                .withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isDestructive
                              ? const Color(0xFFEF4444)
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (isPremium)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: premiumStatus == 'paid'
                          ? const Color(0xFF10B981).withOpacity(0.1)
                          : const Color(0xFFFBBF24).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      premiumStatus == 'paid' ? 'Active' : 'Inactive',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: premiumStatus == 'paid'
                            ? const Color(0xFF10B981)
                            : const Color(0xFFD97706),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                if (trailing != null) trailing,
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: isDark ? Colors.white30 : const Color(0xFFCBD5E1),
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showWIPAlert(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.construction_rounded,
                  color: Color(0xFFF59E0B),
                  size: 36,
                ),
              ).animate().shake(duration: 500.ms),
              const SizedBox(height: 20),
              Text(
                'Coming Soon',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'The "$feature" feature is currently under development to give you the best experience.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButton,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Got it',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPlanDetailsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.7,
          builder: (_, controller) => Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(32),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: ListView(
              controller: controller,
              children: [
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[700] : Colors.grey[200],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryButton,
                        AppColors.primaryButton.withOpacity(0.7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryButton.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.workspace_premium_rounded,
                        color: Colors.white,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Sky High Elite',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'One Year Unlimited Access',
                        style: GoogleFonts.inter(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Current Plan Details',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 16),
                _buildPlanDetailRow(
                  Icons.calendar_today_rounded,
                  'Duration',
                  '365 Days',
                  isDark,
                ),
                _buildPlanDetailRow(
                  Icons.payments_outlined,
                  'Price Paid',
                  '₹1,180.00',
                  isDark,
                ),
                _buildPlanDetailRow(
                  Icons.check_circle_outline_rounded,
                  'Status',
                  'Active',
                  isDark,
                ),
                const SizedBox(height: 32),
                Text(
                  'Plan Benefits',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 16),
                _buildBenefitItem(
                  'Access to all Premium Learning Modules',
                  isDark,
                ),
                _buildBenefitItem('Unlimited Mock Tests & PYQs', isDark),
                _buildBenefitItem('Priority Customer Support', isDark),
                _buildBenefitItem('Downloadable Study Materials', isDark),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryButton,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Close',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlanDetailRow(
    IconData icon,
    String label,
    String value,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.inter(
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontSize: 14,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.inter(
              color: isDark ? Colors.white : const Color(0xFF1E293B),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(String benefit, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(Icons.check_rounded, color: Color(0xFF10B981), size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              benefit,
              style: GoogleFonts.inter(
                color: isDark
                    ? const Color(0xFFCBD5E1)
                    : const Color(0xFF475569),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
        final primaryColor = isDark ? Colors.white : const Color(0xFF1E293B);
        final contentColor = isDark ? Colors.white70 : const Color(0xFF475569);
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF2F2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFEF4444),
                  size: 36,
                ),
              ).animate().shake(duration: 400.ms),
              const SizedBox(height: 20),
              Text(
                'Logout',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Are you sure you want to log out of your account?',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: contentColor,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: isDark
                              ? Colors.white24
                              : const Color(0xFFE2E8F0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.plusJakartaSans(
                          color: isDark
                              ? Colors.white70
                              : const Color(0xFF64748B),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(dialogContext);
                        await GetIt.I<StorageService>().clearUserRelatedData();
                        setState(() {});
                        widget.onAuthStatusChanged();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Logout',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showThemePreferenceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final storage = GetIt.I<StorageService>();
            final currentPreference = storage.getThemePreference();
            final theme = Theme.of(context);
            final isDark = theme.brightness == Brightness.dark;

            return Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark
                            ? theme.colorScheme.outlineVariant
                            : const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Appearance',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Customize how the app looks.',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildThemeOptionCard(
                    context: context,
                    title: 'Light Theme',
                    subtitle: 'Always use light mode.',
                    icon: Icons.light_mode_outlined,
                    value: 'light',
                    currentValue: currentPreference,
                    gradientColors: [
                      const Color(0xFFFBBF24),
                      const Color(0xFFF59E0B),
                    ],
                    onSelect: (val) async {
                      await storage.setThemePreference(val);
                      if (context.mounted) {
                        MyApp.setThemePreference(context, val);
                      }
                      setSheetState(() {});
                      setState(() {});
                    },
                  ),
                  _buildThemeOptionCard(
                    context: context,
                    title: 'Dark Theme',
                    subtitle: 'Always use dark mode.',
                    icon: Icons.dark_mode_outlined,
                    value: 'dark',
                    currentValue: currentPreference,
                    gradientColors: [
                      const Color(0xFF8B5CF6),
                      const Color(0xFF101844),
                    ],
                    onSelect: (val) async {
                      await storage.setThemePreference(val);
                      if (context.mounted) {
                        MyApp.setThemePreference(context, val);
                      }
                      setSheetState(() {});
                      setState(() {});
                    },
                  ),
                  _buildThemeOptionCard(
                    context: context,
                    title: 'App Preference',
                    subtitle:
                        'Follows saved settings and ignores device theme.',
                    icon: Icons.smartphone_outlined,
                    value: 'app_preference',
                    currentValue: currentPreference,
                    gradientColors: [
                      AppColors.primaryButton,
                      const Color(0xFFEC4899),
                    ],
                    onSelect: (val) async {
                      await storage.setThemePreference(val);
                      if (context.mounted) {
                        MyApp.setThemePreference(context, val);
                      }
                      setSheetState(() {});
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildThemeOptionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
    required String currentValue,
    required ValueChanged<String> onSelect,
    required List<Color> gradientColors,
  }) {
    final isSelected = currentValue == value;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = AppColors.primaryButton;

    return GestureDetector(
      onTap: () => onSelect(value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withOpacity(0.06)
              : (isDark ? const Color(0xFF1E293B) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? primaryColor
                : (isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: primaryColor, size: 22)
            else
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? Colors.white30 : const Color(0xFFCBD5E1),
                    width: 2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
