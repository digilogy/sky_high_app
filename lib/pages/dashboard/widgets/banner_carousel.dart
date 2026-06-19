import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sky_high/core/services/storage_service.dart';
import 'package:sky_high/data/models/exam_category_model.dart';
import 'package:sky_high/pages/courses/all_categories_page.dart';

class BannerCarousel extends StatefulWidget {
  final Future<List<ExamCategoryModel>>? categoriesFuture;

  const BannerCarousel({super.key, required this.categoriesFuture});

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  @override
  Widget build(BuildContext context) {
    final storage = GetIt.I<StorageService>();
    final user = storage.getUserData();
    final userName = user?['name'] ?? 'User';

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;

    final welcomeFontSize = (screenWidth * 0.015).clamp(9.5, 11.0);
    final titleFontSize = (screenWidth * 0.024).clamp(14.0, 18.0);
    final cardPadding = (screenWidth * 0.03).clamp(16.0, 22.0);
    final imageHeight = (screenWidth * 0.14).clamp(80.0, 110.0);

    final badgeTextSize = isTablet ? 9.0 : 8.0;
    final badgeIconSize = isTablet ? 12.0 : 10.0;
    final badgePadding = isTablet
        ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
        : const EdgeInsets.symmetric(horizontal: 6, vertical: 3);

    return GestureDetector(
      onTap: () async {
        if (widget.categoriesFuture != null) {
          // Show loading feedback if needed, then navigate
          final categories = await widget.categoriesFuture;
          if (context.mounted && categories != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AllCategoriesPage(categories: categories),
              ),
            );
          }
        }
      },
      child: Container(
        constraints: BoxConstraints(
          minHeight: (screenWidth * 0.18).clamp(100.0, 130.0),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: isDark
                ? [
                    const Color(0xFF1E1B4B), // Deep indigo
                    const Color(0xFF311042), // Deep purple/wine
                  ]
                : [
                    const Color(0xFFE0E7FF), // Soft indigo-100
                    const Color(0xFFF5F3FF), // Soft violet-50
                    const Color(0xFFFCE7F3), // Soft pink-100
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: isDark ? const Color(0xFF3B3B5E) : const Color(0xFFE2E8F0),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Background glowing radial blobs to fill empty space elegantly
              Positioned(
                right: -20,
                bottom: -20,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: isDark
                          ? [
                              const Color(0xFF818CF8).withOpacity(0.22),
                              const Color(0xFF818CF8).withOpacity(0),
                            ]
                          : [
                              const Color(0xFFC7D2FE).withOpacity(0.6),
                              const Color(0xFFC7D2FE).withOpacity(0),
                            ],
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                left: 80,
                top: -30,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: isDark
                          ? [
                              const Color(0xFFEF4444).withOpacity(0.12),
                              const Color(0xFFEF4444).withOpacity(0),
                            ]
                          : [
                              const Color(0xFFFFECEC).withOpacity(0.6),
                              const Color(0xFFFFECEC).withOpacity(0),
                            ],
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: cardPadding,
                  vertical: isTablet ? 10 : 8,
                ),
                child: Row(
                  children: [
                    // Left Text Column
                    Expanded(
                      flex: 11,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Greeting Pill Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFFEF4444).withOpacity(0.12)
                                  : const Color(0xFFEF4444).withOpacity(0.06),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(
                                  0xFFEF4444,
                                ).withOpacity(0.15),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.waving_hand_rounded,
                                  color: const Color(0xFFEF4444),
                                  size: welcomeFontSize,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Welcome, $userName',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: welcomeFontSize,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFFEF4444),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          // Main Banner Heading
                          Text(
                            'Start exploring\nyour courses',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: titleFontSize,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                              height: 1.2,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Subtitle to fill the horizontal layout
                          Text(
                            'Crack your target exams with custom test series.',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: isTablet ? 11.0 : 9.5,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? Colors.white60
                                  : const Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Action Button
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF4444),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFFEF4444,
                                  ).withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Explore Now',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 9,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Right Illustration Image with floating info badges
                    Expanded(
                      flex: 9,
                      child: Center(
                        child: SizedBox(
                          height: imageHeight,
                          width: imageHeight * 1.15,
                          child: Stack(
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            children: [
                              // Main Image
                              Positioned.fill(
                                child: isDark
                                    ? ColorFiltered(
                                        colorFilter:
                                            const ColorFilter.matrix(<double>[
                                              -1.0,
                                              0.0,
                                              0.0,
                                              0.0,
                                              255.0,
                                              0.0,
                                              -1.0,
                                              0.0,
                                              0.0,
                                              255.0,
                                              0.0,
                                              0.0,
                                              -1.0,
                                              0.0,
                                              255.0,
                                              -0.33,
                                              -0.33,
                                              -0.33,
                                              1.0,
                                              0.0,
                                            ]),
                                        child: Image.asset(
                                          'assets/Images/banner_student.png',
                                          fit: BoxFit.contain,
                                        ),
                                      )
                                    : Image.asset(
                                        'assets/Images/banner_student.png',
                                        fit: BoxFit.contain,
                                      ),
                              ),
                              // Floating Badge 1 - Top Left
                              Positioned(
                                left: -12,
                                top: 6,
                                child: Container(
                                  padding: badgePadding,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(
                                            0xFF1E1E38,
                                          ).withOpacity(0.9)
                                        : Colors.white.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isDark
                                          ? const Color(0xFF3B3B5E)
                                          : const Color(0xFFE2E8F0),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.06),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.star_rounded,
                                        color: const Color(0xFFFBBF24),
                                        size: badgeIconSize,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '4.9 Rated',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: badgeTextSize,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? Colors.white
                                              : const Color(0xFF1E293B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              // Floating Badge 2 - Bottom Right
                              Positioned(
                                right: -8,
                                bottom: 6,
                                child: Container(
                                  padding: badgePadding,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(
                                            0xFF1E1E38,
                                          ).withOpacity(0.9)
                                        : Colors.white.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isDark
                                          ? const Color(0xFF3B3B5E)
                                          : const Color(0xFFE2E8F0),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.06),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.auto_stories_rounded,
                                        color: isDark ? Colors.white70 : const Color(0xFF101844),
                                        size: badgeIconSize - 1.0,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '50+ Exams',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: badgeTextSize,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? Colors.white
                                              : const Color(0xFF1E293B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
