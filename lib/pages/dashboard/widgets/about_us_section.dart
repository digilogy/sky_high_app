import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sky_high/core/services/localization_service.dart';
import 'package:sky_high/pages/dashboard/widgets/dashboard_dialogs.dart';
import 'package:sky_high/pages/other/web_view_page.dart';

class AboutUsSection extends StatelessWidget {
  const AboutUsSection({super.key});

  void _openWebView(BuildContext context, String url, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WebViewPage(url: url, title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocalizationService();
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width >= 800;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      color: isDark
          ? Theme.of(context).scaffoldBackgroundColor
          : const Color(
              0xFFF9F9FB,
            ), // Light/dark gray background behind the card
      // Increased bottom padding to 110 to clear the floating bottom nav bar completely
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 110),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Container(
            decoration: BoxDecoration(
              color: isDark
                  ? Theme.of(context).colorScheme.surface
                  : Colors.white,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: isDark
                    ? Colors.white10
                    : const Color(0xFFE2E8F0).withOpacity(0.6),
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.2)
                      : const Color(0xFF0F172A).withOpacity(0.03),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 40 : 24,
              vertical: 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left brand and description section
                      Expanded(
                        flex: 4,
                        child: _buildBrandSection(context, l10n, isDark),
                      ),
                      const SizedBox(width: 60),
                      // Right link and contact columns
                      Expanded(
                        flex: 5,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Expanded(child: _buildCompanyColumn(context, l10n, isDark)),
                            Expanded(child: _buildContactColumn(l10n, isDark)),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  // Mobile stack layout
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBrandSection(context, l10n, isDark),
                      const SizedBox(height: 32),
                      Divider(
                        color: isDark
                            ? Colors.white10
                            : const Color(0xFFF1F5F9),
                        height: 1,
                      ),
                      const SizedBox(height: 32),
                      Wrap(
                        spacing: 40,
                        runSpacing: 32,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: _buildCompanyColumn(context, l10n, isDark),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: _buildContactColumn(l10n, isDark),
                          ),
                        ],
                      ),
                    ],
                  ),
                const SizedBox(height: 40),
                Divider(
                  color: isDark ? Colors.white10 : const Color(0xFFF1F5F9),
                  height: 1,
                ),
                const SizedBox(height: 30),
                // Bottom Copyright
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    l10n.tr('copyright_text'),
                    textAlign: isDesktop ? TextAlign.start : TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: isDark
                          ? Colors.white38
                          : const Color(0xFF94A3B8),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandSection(
    BuildContext context,
    LocalizationService l10n,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Brand logo
        Center(
          child: Image.asset(
            'assets/Icons/sky_high_original_logo.png',
            height: 90,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 16),
        // Description
        Text(
          l10n.tr('about_platform_desc'),
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: isDark ? Colors.white60 : const Color(0xFF64748B),
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        // Social icons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSocialIcon(context, Icons.facebook_rounded, 'Facebook', isDark),
            const SizedBox(width: 8),
            _buildSocialIcon(context, Icons.camera_alt_outlined, 'Instagram', isDark), // Instagram
            const SizedBox(width: 8),
            _buildSocialIcon(context, Icons.business_center_rounded, 'LinkedIn', isDark), // LinkedIn
            const SizedBox(width: 8),
            _buildSocialIcon(context, Icons.play_arrow_rounded, 'YouTube', isDark), // YouTube
          ],
        ),
      ],
    );
  }

  Widget _buildSocialIcon(BuildContext context, IconData icon, String name, bool isDark) {
    return GestureDetector(
      onTap: () => DashboardDialogs.showWIPAlert(context, name),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isDark ? Colors.white10 : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: isDark ? Colors.white70 : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyColumn(BuildContext context, LocalizationService l10n, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.tr('footer_company'),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : const Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 16),
        // About Us Link with Indigo Theme
        _buildCompanyLink(
          l10n.tr('about_us'),
          Icons.info_outline_rounded,
          isDark ? const Color(0xFF8B5CF6) : const Color(0xFF101844),
          isDark,
          () => DashboardDialogs.showWIPAlert(context, l10n.tr('about_us')),
        ),
        // Terms & Conditions with Amber Theme
        _buildCompanyLink(
          l10n.tr('terms_conditions'),
          Icons.description_outlined,
          const Color(0xFFF59E0B),
          isDark,
          () => _openWebView(
            context,
            'https://dev.skyhighedujobs.com/terms-and-conditions',
            l10n.tr('terms_conditions'),
          ),
        ),
        // Privacy Policy with Emerald Theme
        _buildCompanyLink(
          l10n.tr('privacy_policy'),
          Icons.security_outlined,
          const Color(0xFF10B981),
          isDark,
          () => _openWebView(
            context,
            'https://dev.skyhighedujobs.com/privacy-policy',
            l10n.tr('privacy_policy'),
          ),
        ),
        // Refund Policy with Pink Theme
        _buildCompanyLink(
          l10n.tr('refund_policy'),
          Icons.currency_exchange_rounded,
          const Color(0xFFEC4899),
          isDark,
          () => _openWebView(
            context,
            'https://dev.skyhighedujobs.com/refund-policy',
            l10n.tr('refund_policy'),
          ),
        ),
      ],
    );
  }

  Widget _buildCompanyLink(
    String text,
    IconData icon,
    Color color,
    bool isDark,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: isDark ? Colors.white70 : const Color(0xFF475569),
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactColumn(LocalizationService l10n, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.tr('footer_contact'),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : const Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 16),
        _buildContactItem(
          Icons.alternate_email_rounded,
          l10n.tr('email'),
          'support@skyhigh.com',
          isDark,
        ),
        const SizedBox(height: 14),
        _buildContactItem(
          Icons.phone_rounded,
          l10n.tr('call'),
          '+91 98765 43210',
          isDark,
        ),
        const SizedBox(height: 14),
        _buildContactItem(
          Icons.location_on_rounded,
          l10n.tr('address'),
          l10n.tr('delhi_india'),
          isDark,
        ),
      ],
    );
  }

  Widget _buildContactItem(
    IconData icon,
    String label,
    String value,
    bool isDark,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF3B82F6).withOpacity(isDark ? 0.15 : 0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 14, color: const Color(0xFF3B82F6)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white38 : const Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : const Color(0xFF475569),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

}
