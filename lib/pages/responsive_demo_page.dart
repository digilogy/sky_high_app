import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/responsive/responsive_breakpoints.dart';
import '../core/responsive/responsive_extension.dart';
import '../core/responsive/responsive_value.dart';
import '../core/responsive/responsive_typography.dart';
import '../core/responsive/responsive_layout.dart';
import '../core/responsive/responsive_padding.dart';
import '../core/responsive/responsive_container.dart';
import '../core/responsive/responsive_grid.dart';
import '../core/theme/app_colors.dart';

/// A rich and visually stunning interactive demo page illustrating
/// the capabilities of the responsive layout system.
class ResponsiveDemoPage extends StatefulWidget {
  const ResponsiveDemoPage({super.key});

  @override
  State<ResponsiveDemoPage> createState() => _ResponsiveDemoPageState();
}

class _ResponsiveDemoPageState extends State<ResponsiveDemoPage> {
  bool _isMetricFahrenheit = false;

  @override
  Widget build(BuildContext context) {
    // Utilize context responsive value solvers
    final outerPadding = context.responsiveValue<double>(
      mobile: AppSpacing.md,
      tablet: AppSpacing.lg,
      desktop: AppSpacing.xl,
    );

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: AppBar(
        title: Text(
          'Responsive Workspace',
          style: ResponsiveTypography.h3(context, color: AppColors.white),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => setState(() {}),
            tooltip: 'Force Layout Rebuild',
          ),
        ],
      ),
      body: ResponsiveContainer(
        outerBackgroundColor: AppColors.lightGrey,
        contentBackgroundColor: AppColors.white,
        useSafeArea: true,
        child: SingleChildScrollView(
          child: ResponsivePadding(
            preset: ResponsivePaddingPreset.page,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSystemMetricsBanner(context),
                AppGap.xl(),
                _buildTypographyShowcase(context),
                AppGap.xl(),
                _buildGridShowcase(context),
                AppGap.xl(),
                _buildLayoutBuilderShowcase(context),
                AppGap.xxxl(), // Bottom margin spacer
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 1. Top status banner reflecting active sizes, metrics, and breakpoints dynamically.
  Widget _buildSystemMetricsBanner(BuildContext context) {
    final deviceTypeStr = context.deviceType.name.toUpperCase();
    final widthStr = context.screenWidth.toStringAsFixed(1);
    final heightStr = context.screenHeight.toStringAsFixed(1);

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16.w(context)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background subtle design circles
          Positioned(
            right: -20,
            top: -20,
            child: CircleAvatar(
              radius: 80,
              backgroundColor: AppColors.skyBlue.withOpacity(0.15),
            ),
          ),
          ResponsivePadding(
            preset: ResponsivePaddingPreset.card,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w(context),
                        vertical: 6.h(context),
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentGold,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        deviceTypeStr,
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w900,
                          fontSize: 12.sp(context),
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Icon(
                          context.isMobile
                              ? Icons.phone_android
                              : context.isTablet
                                  ? Icons.tablet_mac
                                  : Icons.computer,
                          color: Colors.white,
                          size: 20.sp(context),
                        ),
                        AppGap.sm(horizontal: true),
                        Text(
                          '${widthStr}px x ${heightStr}px',
                          style: ResponsiveTypography.caption(
                            context,
                            color: Colors.white.withOpacity(0.9),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                AppGap.md(),
                Text(
                  'Adaptable UI Workspace',
                  style: ResponsiveTypography.display(context, color: Colors.white),
                ),
                AppGap.xs(),
                Text(
                  'This layout system adapts fluidly to all device frames. Rotate the device or resize the browser window to see breakpoints change.',
                  style: ResponsiveTypography.bodyMedium(
                    context,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Typography adaptation catalog.
  Widget _buildTypographyShowcase(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '1. Responsive Typography',
          style: ResponsiveTypography.h2(context, color: AppColors.black),
        ),
        const Divider(height: 16),
        AppGap.sm(),
        Card(
          color: AppColors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Display (OutFit Bold 36.sp)',
                  style: ResponsiveTypography.display(context, color: AppColors.primaryBlue),
                ),
                AppGap.xs(),
                Text(
                  'Heading 1 (OutFit Bold 28.sp)',
                  style: ResponsiveTypography.h1(context, color: AppColors.black),
                ),
                AppGap.xs(),
                Text(
                  'Heading 2 (OutFit Bold 22.sp)',
                  style: ResponsiveTypography.h2(context, color: AppColors.grey),
                ),
                AppGap.xs(),
                Text(
                  'Heading 3 (OutFit Semi-Bold 18.sp)',
                  style: ResponsiveTypography.h3(context, color: AppColors.secondaryBlue),
                ),
                AppGap.md(),
                Text(
                  'Body Large (Inter Medium 16.sp): This body style is perfect for lead paragraphs or text fields.',
                  style: ResponsiveTypography.bodyLarge(context, color: AppColors.black),
                ),
                AppGap.sm(),
                Text(
                  'Body Medium (Inter Regular 14.sp): Used for regular body content, instructions, and standard descriptions throughout pages.',
                  style: ResponsiveTypography.bodyMedium(context, color: AppColors.grey),
                ),
                AppGap.sm(),
                Text(
                  'Body Small (Inter Regular 12.sp): Fits captions, card metadata, and timestamps.',
                  style: ResponsiveTypography.bodySmall(context, color: AppColors.grey),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 3. Bootstrap-style responsive wrapping grids.
  Widget _buildGridShowcase(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '2. 12-Column Bootstrap Grid',
          style: ResponsiveTypography.h2(context, color: AppColors.black),
        ),
        AppGap.xs(),
        Text(
          'Adapts column span based on width. Below: spans 12 columns on Mobile, 6 on Tablet (sm/md), and 3 on Desktop (lg).',
          style: ResponsiveTypography.bodyMedium(context, color: AppColors.grey),
        ),
        const Divider(height: 16),
        AppGap.sm(),
        ResponsiveGridRow(
          gutter: 16.0,
          runSpacing: 16.0,
          children: [
            ResponsiveGridCol(
              xs: 12,
              sm: 6,
              lg: 3,
              child: _buildGridItem(
                context,
                title: 'Quality Courses',
                subtitle: 'Adaptive Grid Cards',
                icon: Icons.school,
                color: AppColors.primaryButton,
              ),
            ),
            ResponsiveGridCol(
              xs: 12,
              sm: 6,
              lg: 3,
              child: _buildGridItem(
                context,
                title: 'Analytics Monitor',
                subtitle: 'Adapts column wrap',
                icon: Icons.insights,
                color: const Color(0xFF03A9F4),
              ),
            ),
            ResponsiveGridCol(
              xs: 12,
              sm: 6,
              lg: 3,
              child: _buildGridItem(
                context,
                title: 'Push Alerts',
                subtitle: 'OneSignal messaging',
                icon: Icons.notifications_active,
                color: const Color(0xFFFFA000),
              ),
            ),
            ResponsiveGridCol(
              xs: 12,
              sm: 6,
              lg: 3,
              child: _buildGridItem(
                context,
                title: 'Secure Database',
                subtitle: 'Firebase sync services',
                icon: Icons.storage,
                color: const Color(0xFF00B0FF),
              ),
            ),
          ],
        ),
        AppGap.md(),
        Text(
          'Complex Column Layout (8 vs 4 Span)',
          style: ResponsiveTypography.h3(context, color: AppColors.black),
        ),
        AppGap.sm(),
        ResponsiveGridRow(
          gutter: 16.0,
          children: [
            ResponsiveGridCol(
              xs: 12,
              md: 8,
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.lightGrey, width: 2),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Main Work Area (Span 8)', style: ResponsiveTypography.h3(context)),
                    AppGap.sm(),
                    Text(
                      'On wide devices, this panel occupies 8/12 of the horizontal screen. On mobile, it automatically collapses and takes the full 12/12 width.',
                      style: ResponsiveTypography.bodyMedium(context, color: AppColors.grey),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {},
                      child: Text('Open Editor', style: ResponsiveTypography.actionLabel(context)),
                    ),
                  ],
                ),
              ),
            ),
            ResponsiveGridCol(
              xs: 12,
              md: 4,
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF283593), Color(0xFF1A237E)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sidebar Controls (Span 4)', style: ResponsiveTypography.h3(context, color: Colors.white)),
                    AppGap.sm(),
                    Text(
                      'Houses auxiliary filters and quick tags. Beautiful side layouts.',
                      style: ResponsiveTypography.bodySmall(context, color: Colors.white.withOpacity(0.8)),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tag Active', style: ResponsiveTypography.caption(context, color: AppColors.accentGold)),
                        Switch.adaptive(
                          value: _isMetricFahrenheit,
                          activeColor: AppColors.accentGold,
                          onChanged: (val) => setState(() => _isMetricFahrenheit = val),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGridItem(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.lightGrey, width: 1.5),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            radius: 24,
            child: Icon(icon, color: color, size: 24),
          ),
          AppGap.md(),
          Text(
            title,
            style: ResponsiveTypography.h3(context, color: AppColors.black),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          AppGap.xs(),
          Text(
            subtitle,
            style: ResponsiveTypography.bodySmall(context, color: AppColors.grey),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// 4. Layout builder and responsive visibility.
  Widget _buildLayoutBuilderShowcase(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '3. Dynamic Layout Builder & Visibility',
          style: ResponsiveTypography.h2(context, color: AppColors.black),
        ),
        AppGap.xs(),
        Text(
          'Builds custom widgets based on screen size, and hides/shows widgets dynamically.',
          style: ResponsiveTypography.bodyMedium(context, color: AppColors.grey),
        ),
        const Divider(height: 16),
        AppGap.sm(),
        ResponsiveLayout(
          mobile: (context) => _buildDemoCard(
            context,
            title: 'Mobile View Built',
            description: 'This specific component resolved for mobile viewport. Compact & vertically stacked.',
            icon: Icons.phone_iphone,
            color: Colors.teal,
          ),
          tablet: (context) => _buildDemoCard(
            context,
            title: 'Tablet View Built',
            description: 'This component resolved for tablet width. Expanded spacing with optimized side-by-side elements.',
            icon: Icons.tablet,
            color: Colors.indigo,
          ),
          desktop: (context) => _buildDemoCard(
            context,
            title: 'Desktop/Web View Built',
            description: 'This is a dedicated web and desktop layout. Shows extensive details, side actions, and custom formatting.',
            icon: Icons.desktop_windows,
            color: Colors.purple,
          ),
        ),
        AppGap.md(),
        ResponsiveVisibility(
          mobile: false, // Hidden on mobile
          tablet: true,  // Shown on tablet
          desktop: true, // Shown on desktop
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.accentGold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.accentGold.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.accentOrange),
                AppGap.sm(horizontal: true),
                Expanded(
                  child: Text(
                    'Desktop & Tablet Privilege: This warning bar is only displayed on tablets and desktop monitors. It is dynamically hidden on mobile.',
                    style: ResponsiveTypography.bodySmall(context, color: AppColors.black),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDemoCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Icon(icon, size: 48, color: color),
          AppGap.md(horizontal: true),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: ResponsiveTypography.h3(context, color: color),
                ),
                AppGap.xs(),
                Text(
                  description,
                  style: ResponsiveTypography.bodyMedium(context, color: AppColors.black),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
