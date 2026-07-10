import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get_it/get_it.dart';
import 'package:sky_high/core/services/api_service.dart';
import 'package:sky_high/core/services/storage_service.dart';

class ProfileDetailsPage extends StatefulWidget {
  const ProfileDetailsPage({super.key});

  @override
  State<ProfileDetailsPage> createState() => _ProfileDetailsPageState();
}

class _ProfileDetailsPageState extends State<ProfileDetailsPage> {
  bool _isLoading = true;
  bool _isEditing = false;
  Map<String, dynamic>? _profileData;
  String? _errorMessage;

  // Controllers for editing
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _dobController = TextEditingController();
  final _qualificationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _fatherNameController.dispose();
    _dobController.dispose();
    _qualificationController.dispose();
    super.dispose();
  }

  Future<void> _fetchProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final dio = ApiService().dio;
      final response = await dio.get('${ApiService.baseUrl}/auth/me');
      if (response.statusCode == 200 && response.data != null) {
        setState(() {
          _profileData = response.data;
          _nameController.text = _profileData?['name'] ?? '';
          _phoneController.text = _profileData?['phone'] ?? '';
          _fatherNameController.text = _profileData?['father_name'] ?? '';
          _dobController.text = _profileData?['dob'] != null ? (_profileData!['dob'].toString().split('T')[0]) : '';
          _qualificationController.text = _profileData?['qualification'] ?? '';
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load profile details.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred while fetching details.';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateProfile() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final fatherName = _fatherNameController.text.trim();
    final dob = _dobController.text.trim();
    final qualification = _qualificationController.text.trim();

    if (name.isEmpty) {
      _showErrorSnackBar('Please enter your full name');
      return;
    }
    if (phone.isEmpty) {
      _showErrorSnackBar('Please enter your phone number');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final dio = ApiService().dio;
      final response = await dio.put(
        '${ApiService.baseUrl}/auth/profile',
        data: {
          'name': name,
          'phone': phone,
          'father_name': fatherName,
          'dob': dob,
          'qualification': qualification,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final updatedUser = response.data['user'];
        if (updatedUser != null) {
          final storage = GetIt.I<StorageService>();
          await storage.setUserData(updatedUser);
        }
        setState(() {
          _profileData = updatedUser ?? response.data['user'];
          _isEditing = false;
          _isLoading = false;
        });
        _showSuccessSnackBar('Profile updated successfully');
      } else {
        setState(() => _isLoading = false);
        _showErrorSnackBar('Failed to update profile details.');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('An error occurred while updating profile.');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'Not Specified';
    try {
      final date = DateTime.parse(dateStr);
      final months = [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  int _calculateRemainingDays(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 0;
    try {
      final endDate = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = endDate.difference(now).inDays;
      return difference > 0 ? difference : 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime initialDate = DateTime.now().subtract(const Duration(days: 365 * 18));
    if (_dobController.text.isNotEmpty) {
      try {
        initialDate = DateTime.parse(_dobController.text);
      } catch (_) {}
    }
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'Profile Details',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF1E293B),
          ),
        ),
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDark ? Colors.white : const Color(0xFF1E293B),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF3B82F6),
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: Colors.red,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            color: isDark ? Colors.white70 : const Color(0xFF475569),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _fetchProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3B82F6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Retry', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Card
                      _buildHeaderCard(isDark, screenWidth),
                      const SizedBox(height: 24),

                      // Subscription Details Section
                      _buildSubscriptionDetails(isDark, screenWidth),
                      const SizedBox(height: 24),

                      // Personal Details Section
                      _buildPersonalDetails(isDark, screenWidth),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeaderCard(bool isDark, double screenWidth) {
    final name = _profileData?['name'] ?? 'User';
    final email = _profileData?['email'] ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B82F6).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Icon(
              Icons.stars_rounded,
              size: 140,
              color: Colors.white.withOpacity(0.08),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  child: Text(
                    initial,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionDetails(bool isDark, double screenWidth) {
    final isPremium = _profileData?['subscription_active'] == true;
    final startDateStr = _profileData?['subscription_start_date'];
    final endDateStr = _profileData?['subscription_end_date'];
    final remainingDays = _calculateRemainingDays(endDateStr);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.workspace_premium_rounded, color: Color(0xFFF59E0B), size: 22),
              const SizedBox(width: 8),
              Text(
                'Subscription Details',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              // Status Card
              Expanded(
                child: _buildSubInfoCard(
                  title: 'Status',
                  value: isPremium ? 'Active' : 'Inactive',
                  valueColor: isPremium ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  bgColor: isPremium
                      ? const Color(0xFF10B981).withOpacity(0.08)
                      : const Color(0xFFEF4444).withOpacity(0.08),
                  icon: Icons.check_circle_outline_rounded,
                  iconColor: isPremium ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                ),
              ),
              const SizedBox(width: 12),
              // Start Date Card
              Expanded(
                child: _buildSubInfoCard(
                  title: 'Start Date',
                  value: _formatDate(startDateStr),
                  valueColor: isDark ? Colors.white : const Color(0xFF1E293B),
                  bgColor: const Color(0xFF3B82F6).withOpacity(0.08),
                  icon: Icons.calendar_today_rounded,
                  iconColor: const Color(0xFF3B82F6),
                ),
              ),
            ],
          ),
          if (isPremium) ...[
            const SizedBox(height: 12),
            // Valid Until Card
            _buildSubInfoCard(
              title: 'Valid Until',
              value: _formatDate(endDateStr),
              valueColor: isDark ? Colors.white : const Color(0xFF1E293B),
              bgColor: const Color(0xFF8B5CF6).withOpacity(0.08),
              icon: Icons.hourglass_empty_rounded,
              iconColor: const Color(0xFF8B5CF6),
              subtitle: '$remainingDays days remaining',
              subtitleColor: const Color(0xFF8B5CF6),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSubInfoCard({
    required String title,
    required String value,
    required Color valueColor,
    required Color bgColor,
    required IconData icon,
    required Color iconColor,
    String? subtitle,
    Color? subtitleColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: iconColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: subtitleColor ?? Colors.grey,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPersonalDetails(bool isDark, double screenWidth) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.person_rounded, color: Color(0xFF3B82F6), size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Personal Details',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  if (_isEditing) ...[
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isEditing = false;
                          // Reset input fields to current details
                          _nameController.text = _profileData?['name'] ?? '';
                          _phoneController.text = _profileData?['phone'] ?? '';
                          _fatherNameController.text = _profileData?['father_name'] ?? '';
                          _dobController.text = _profileData?['dob'] != null ? (_profileData!['dob'].toString().split('T')[0]) : '';
                          _qualificationController.text = _profileData?['qualification'] ?? '';
                        });
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.red.withOpacity(0.08),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  TextButton(
                    onPressed: _isEditing ? _updateProfile : () {
                      setState(() {
                        _isEditing = true;
                      });
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6).withOpacity(0.08),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      _isEditing ? 'Save' : 'Edit',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF3B82F6),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildDetailRow(
            icon: Icons.person_outline_rounded,
            label: 'Full Name',
            value: _profileData?['name'] ?? 'Not Specified',
            isDark: isDark,
            isEditing: _isEditing,
            controller: _nameController,
          ),
          const Divider(height: 24, thickness: 1, color: Colors.black12),
          _buildDetailRow(
            icon: Icons.email_outlined,
            label: 'Email Address',
            value: _profileData?['email'] ?? 'Not Specified',
            isDark: isDark,
            isEditing: false, // Email cannot be edited
            controller: null,
          ),
          const Divider(height: 24, thickness: 1, color: Colors.black12),
          _buildDetailRow(
            icon: Icons.phone_android_rounded,
            label: 'Phone Number',
            value: _profileData?['phone'] ?? 'Not Specified',
            isDark: isDark,
            isEditing: _isEditing,
            controller: _phoneController,
            keyboardType: TextInputType.phone,
          ),
          const Divider(height: 24, thickness: 1, color: Colors.black12),
          _buildDetailRow(
            icon: Icons.family_restroom_rounded,
            label: "Father's Name",
            value: _profileData?['father_name'] ?? 'Not Specified',
            isDark: isDark,
            isEditing: _isEditing,
            controller: _fatherNameController,
          ),
          const Divider(height: 24, thickness: 1, color: Colors.black12),
          _buildDetailRow(
            icon: Icons.calendar_month_outlined,
            label: 'Date of Birth',
            value: _formatDate(_profileData?['dob']),
            isDark: isDark,
            isEditing: _isEditing,
            controller: _dobController,
            readOnly: true,
            onTap: () => _selectDate(context),
          ),
          const Divider(height: 24, thickness: 1, color: Colors.black12),
          _buildDetailRow(
            icon: Icons.school_outlined,
            label: 'Qualification',
            value: _profileData?['qualification'] ?? 'Not Specified',
            isDark: isDark,
            isEditing: _isEditing,
            controller: _qualificationController,
          ),
          const Divider(height: 24, thickness: 1, color: Colors.black12),
          _buildDetailRow(
            icon: Icons.g_translate_rounded,
            label: 'Languages Known',
            value: _profileData?['languages_known'] ?? 'Not Specified',
            isDark: isDark,
            isEditing: false, // Languages cannot be edited here
            controller: null,
          ),
          const Divider(height: 24, thickness: 1, color: Colors.black12),
          _buildDetailRow(
            icon: Icons.groups_outlined,
            label: 'Community',
            value: _profileData?['community'] ?? 'Not Specified',
            isDark: isDark,
            isEditing: false, // Community cannot be edited here
            controller: null,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
    required bool isEditing,
    required TextEditingController? controller,
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (isDark ? Colors.white : const Color(0xFF1E293B)).withOpacity(0.06),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: isDark ? Colors.white70 : const Color(0xFF475569),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: isDark ? Colors.white38 : const Color(0xFF94A3B8),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              isEditing && controller != null
                  ? GestureDetector(
                      onTap: onTap,
                      child: AbsorbPointer(
                        absorbing: onTap != null,
                        child: TextField(
                          controller: controller,
                          readOnly: readOnly,
                          keyboardType: keyboardType,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF1E293B),
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 4),
                            border: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.black12),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF3B82F6)),
                            ),
                            hintText: 'Enter $label',
                            hintStyle: GoogleFonts.inter(
                              color: isDark ? Colors.white24 : Colors.black26,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    )
                  : Text(
                      value,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
            ],
          ),
        ),
      ],
    );
  }
}
