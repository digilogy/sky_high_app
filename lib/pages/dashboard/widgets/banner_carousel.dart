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
        constraints: const BoxConstraints(minHeight: 180),
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          color: isDark ? Theme.of(context).colorScheme.surface : Colors.white,
          border: Border.all(
            color: isDark
                ? Theme.of(context).colorScheme.outlineVariant
                : const Color(0xFFE2E8F0),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: IntrinsicHeight(
            child: Stack(
              children: [
                // Background pattern circles
                Positioned(
                  right: -20,
                  bottom: -20,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF6C63FF).withOpacity(0.15)
                          : const Color(0xFFECE9FF).withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Left Text Column
                      Expanded(
                        flex: 11,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? Colors.white70
                                      : const Color(0xFF64748B),
                                ),
                                children: [
                                  const TextSpan(text: 'Welcome! '),
                                  TextSpan(
                                    text: userName,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: const Color(0xFFEF4444),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Start exploring\nyour courses',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF1E293B),
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFFEF4444,
                                    ).withOpacity(0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Explore Now',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 10,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Right Illustration Image
                      Expanded(
                        flex: 9,
                        child: isDark
                            ? ColorFiltered(
                                colorFilter: const ColorFilter.matrix(<double>[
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
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
