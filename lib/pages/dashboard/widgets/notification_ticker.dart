import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sky_high/core/services/notification_service.dart';
import 'package:sky_high/core/utils/localization_helper.dart';
import 'package:sky_high/pages/dashboard/notification_page.dart';
import 'package:sky_high/data/models/exam_category_model.dart';
import 'package:sky_high/pages/courses/company_details_page.dart';

class NotificationTicker extends StatefulWidget {
  const NotificationTicker({super.key});

  @override
  State<NotificationTicker> createState() => _NotificationTickerState();
}

class _NotificationTickerState extends State<NotificationTicker> {
  final NotificationService _notificationService = NotificationService();

  List<dynamic> _visibleNotifications = [];
  bool _isLoading = true;
  bool _isDismissed = false;
  
  late PageController _pageController;
  Timer? _carouselTimer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _loadTickerData();
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadTickerData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dismissedIds = prefs.getStringList('dismissed_notification_ids') ?? [];
      
      final active = await _notificationService.getActiveNotifications();
      
      // Filter out notifications that have been dismissed
      final notDismissed = active.where((notif) {
        final id = notif['id']?.toString() ?? '';
        return !dismissedIds.contains(id);
      }).toList();

      if (mounted) {
        setState(() {
          _visibleNotifications = notDismissed;
          _isDismissed = notDismissed.isEmpty;
          _isLoading = false;
        });

        if (notDismissed.isNotEmpty) {
          _startCarouselTimer();
        }
      }
    } catch (e) {
      debugPrint('Error loading notification ticker: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _startCarouselTimer() {
    _carouselTimer?.cancel();
    // Determine total slides: if > 3, we show 3 + 1 View All slide = 4 slides total. Otherwise we show visible length.
    final totalSlides = _visibleNotifications.length > 3 ? 4 : _visibleNotifications.length;
    if (totalSlides <= 1) return;

    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_pageController.hasClients) {
        _currentPage = (_currentPage + 1) % totalSlides;
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  Future<void> _dismissTicker() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dismissedIds = prefs.getStringList('dismissed_notification_ids') ?? [];
      
      // Add all currently visible notification IDs to dismissed list
      for (final notif in _visibleNotifications) {
        final id = notif['id']?.toString() ?? '';
        if (id.isNotEmpty && !dismissedIds.contains(id)) {
          dismissedIds.add(id);
        }
      }

      await prefs.setStringList('dismissed_notification_ids', dismissedIds);
      
      setState(() {
        _isDismissed = true;
      });
      _carouselTimer?.cancel();
    } catch (e) {
      debugPrint('Error dismissing notification ticker: $e');
    }
  }

  void _navigateToNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NotificationPage()),
    ).then((_) {
      // Reload on return in case any were read or status changed
      _loadTickerData();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _isDismissed || _visibleNotifications.isEmpty) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Total original active notifications count
    final totalVacancyCount = _visibleNotifications.fold<int>(0, (sum, item) {
      final vacancy = item['total_vacancy'];
      if (vacancy is int) return sum + vacancy;
      if (vacancy is String) return sum + (int.tryParse(vacancy) ?? 0);
      return sum;
    });

    final hasMoreThanThree = _visibleNotifications.length > 3;
    final slideCount = hasMoreThanThree ? 4 : _visibleNotifications.length;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [const Color(0xFF1E3A8A), const Color(0xFF111844)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Megaphone Header
          GestureDetector(
            onTap: _navigateToNotifications,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.campaign_rounded,
                    color: Color(0xFFF59E0B),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'EXAM ALERTS',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFF59E0B),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$totalVacancyCount Jobs',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Divider
          Container(
            height: 26,
            width: 1,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: Colors.white24,
          ),

          // Sliding Carousel
          Expanded(
            child: SizedBox(
              height: 38,
              child: PageView.builder(
                controller: _pageController,
                itemCount: slideCount,
                onPageChanged: (page) {
                  _currentPage = page;
                },
                itemBuilder: (context, index) {
                  // If 4th slide and has more than 3, show View All card
                  if (hasMoreThanThree && index == 3) {
                    return _buildViewAllSlide();
                  }

                  final notif = _visibleNotifications[index];
                  return _buildNotificationSlide(notif);
                },
              ),
            ),
          ),

          // View More / Divider (Only if > 3 notifications)
          if (hasMoreThanThree) ...[
            Container(
              height: 26,
              width: 1,
              margin: const EdgeInsets.only(left: 12, right: 8),
              color: Colors.white24,
            ),
            GestureDetector(
              onTap: _navigateToNotifications,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View More',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFF59E0B),
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFFF59E0B),
                        size: 12,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_visibleNotifications.length} Active Alerts',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Dismiss Button
          IconButton(
            icon: const Icon(
              Icons.close_rounded,
              color: Colors.white38,
              size: 16,
            ),
            padding: const EdgeInsets.only(left: 8),
            constraints: const BoxConstraints(),
            onPressed: _dismissTicker,
            splashRadius: 16,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationSlide(dynamic notif) {
    final title = LocalizationHelper.getLocalized(notif, 'title');
    final vacancy = notif['total_vacancy'] != null ? '${notif['total_vacancy']} Posts' : '';
    final catName = notif['category_name']?.toString() ?? '';
    final dateRange = LocalizationHelper.getLocalized(notif, 'date_range');

    final List<String> parts = [];
    if (vacancy.isNotEmpty) parts.add(vacancy);
    if (catName.isNotEmpty) parts.add(catName);

    final detailsText = parts.join('  •  ');

    return GestureDetector(
      onTap: () {
        final companyId = notif['company_id'];
        final companyName = notif['company_name'] ?? 'Company';
        if (companyId != null) {
          final companyModel = ExamItemModel(
            id: companyId is int ? companyId : (int.tryParse(companyId.toString()) ?? 0),
            name: companyName,
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CompanyDetailsPage(company: companyModel),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7), // Light premium amber background
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.circle,
              color: Color(0xFFD97706),
              size: 6,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: RichText(
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                text: TextSpan(
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF78350F), // Dark brown text
                  ),
                  children: [
                    TextSpan(text: '$title '),
                    if (detailsText.isNotEmpty)
                      TextSpan(
                        text: ' •  $detailsText ',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w600,
                          fontSize: 9,
                          color: const Color(0xFFB45309),
                        ),
                      ),
                    if (dateRange.isNotEmpty) ...[
                      const WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: EdgeInsets.only(left: 4, right: 2),
                          child: Icon(
                            Icons.calendar_month_outlined,
                            size: 10,
                            color: Color(0xFFB45309),
                          ),
                        ),
                      ),
                      TextSpan(
                        text: dateRange,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w600,
                          fontSize: 9,
                          color: const Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewAllSlide() {
    return GestureDetector(
      onTap: _navigateToNotifications,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFD1FAE5), // Light green background
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.arrow_forward_rounded,
              color: Color(0xFF059669),
              size: 12,
            ),
            const SizedBox(width: 6),
            Text(
              'View All active notification alerts',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF065F46),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
