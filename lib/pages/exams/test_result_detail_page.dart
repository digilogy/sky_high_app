import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sky_high/core/services/exam_service.dart';
import 'package:sky_high/core/services/localization_service.dart';

class TestResultDetailPage extends StatefulWidget {
  final int resultId;

  const TestResultDetailPage({super.key, required this.resultId});

  @override
  State<TestResultDetailPage> createState() => _TestResultDetailPageState();
}

class _TestResultDetailPageState extends State<TestResultDetailPage> {
  final ExamService _examService = ExamService();
  final LocalizationService _l10n = LocalizationService();

  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _detailData;
  List<dynamic> _questions = [];

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detail = await _examService.getMockTestResultDetail(widget.resultId);
      if (detail != null) {
        Map<String, dynamic> actualData = detail;
        if (detail.containsKey('data') && detail['data'] is Map<String, dynamic>) {
          actualData = detail['data'] as Map<String, dynamic>;
        } else if (detail.containsKey('success') && detail['success'] == true && detail['data'] is Map<String, dynamic>) {
          actualData = detail['data'] as Map<String, dynamic>;
        }

        List<dynamic> parsedQuestions = [];
        if (actualData['answers_data'] != null) {
          final dynamic rawAnswers = actualData['answers_data'];
          if (rawAnswers is String) {
            parsedQuestions = jsonDecode(rawAnswers);
          } else if (rawAnswers is List) {
            parsedQuestions = rawAnswers;
          }
        }
        if (mounted) {
          setState(() {
            _detailData = actualData;
            _questions = parsedQuestions;
            _isLoading = false;
          });
        }
      } else {
        throw Exception('Failed to load test details.');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  String? _getExplanation(Map<String, dynamic> q, String lang) {
    if (lang == 'Tamil') {
      return q['explanation_answer_ta'] ?? q['explanation_answer'] ?? q['explanation'];
    } else if (lang == 'Telugu') {
      return q['explanation_answer_te'] ?? q['explanation_answer'] ?? q['explanation'];
    } else if (lang == 'Malayalam') {
      return q['explanation_answer_ml'] ?? q['explanation_answer'] ?? q['explanation'];
    } else if (lang == 'Kannada') {
      return q['explanation_answer_kn'] ?? q['explanation_answer'] ?? q['explanation'];
    } else {
      return q['explanation_answer'] ?? q['explanation'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final String setName = _detailData?['set_name'] ?? 'Test-mock';
    final score = _detailData?['score'] ?? 0;
    final totalQuestions = _detailData?['total_questions'] ?? 0;
    final accuracy = totalQuestions > 0 ? (score / totalQuestions) * 100 : 0.0;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF090F1C) : const Color(0xFF0C1330),
      body: SafeArea(
        bottom: false,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : _errorMessage != null
                ? _buildErrorState(isDark)
                : Column(
                    children: [
                      // Dark custom header
                      _buildHeader(setName, isDark),
                      
                      // Content overlapping section
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0F172A) : Colors.white,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(32),
                            ),
                          ),
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Stats Cards Row
                                _buildStatsRow(score, totalQuestions, accuracy, isDark),
                                const SizedBox(height: 28),

                                // Answer Review Header
                                Text(
                                  'Answer Review',
                                  style: GoogleFonts.outfit(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : const Color(0xFF0C1330),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Questions List
                                _questions.isEmpty
                                    ? Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 40),
                                        child: Center(
                                          child: Text(
                                            'No questions available for this test result.',
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              color: isDark ? Colors.white60 : const Color(0xFF64748B),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      )
                                    : ListView.builder(
                                        shrinkWrap: true,
                                        physics: const NeverScrollableScrollPhysics(),
                                        itemCount: _questions.length,
                                        itemBuilder: (context, index) {
                                          final q = _questions[index] as Map<String, dynamic>;
                                          return _buildQuestionCard(q, index + 1, isDark);
                                        },
                                      ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _buildHeader(String setName, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back Button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                const SizedBox(width: 6),
                Text(
                  'Back',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Title Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3B82F6).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      setName,
                      style: GoogleFonts.outfit(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Detailed performance review',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.white60,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildStatsRow(dynamic score, dynamic totalQuestions, double accuracy, bool isDark) {
    Color scoreColor;
    if (accuracy >= 75) {
      scoreColor = const Color(0xFF10B981);
    } else if (accuracy >= 40) {
      scoreColor = const Color(0xFFF59E0B);
    } else {
      scoreColor = const Color(0xFFEF4444);
    }

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Questions',
            '$totalQuestions',
            isDark,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Correct Answers',
            '$score',
            isDark,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Overall Score',
            '${accuracy.toStringAsFixed(0)}%',
            isDark,
            valueColor: scoreColor,
            borderColor: scoreColor.withOpacity(0.5),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, curve: Curves.easeOut);
  }

  Widget _buildStatCard(
    String label,
    String value,
    bool isDark, {
    Color? valueColor,
    Color? borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor ?? (isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
          width: borderColor != null ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white60 : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: valueColor ?? (isDark ? Colors.white : const Color(0xFF0C1330)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(Map<String, dynamic> q, int number, bool isDark) {
    final questionText = q['question_text'] ?? '';
    final String? selected = q['selected']?.toString().toUpperCase();
    final String correct = (q['correct'] ?? '').toString().toUpperCase();
    final lang = _l10n.getSelectedLanguage();
    final explanation = _getExplanation(q, lang);
    final bool isUserCorrect = selected == correct;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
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
          Text(
            'QUESTION $number',
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF94A3B8),
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            questionText,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF0C1330),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),

          // Side-by-side Options Layout
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    _buildOptionItem('A', q['option_a'], selected, correct, isDark),
                    const SizedBox(height: 12),
                    _buildOptionItem('C', q['option_c'], selected, correct, isDark),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: [
                    _buildOptionItem('B', q['option_b'], selected, correct, isDark),
                    const SizedBox(height: 12),
                    _buildOptionItem('D', q['option_d'], selected, correct, isDark),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // User / Correct Answer Status Row
          Row(
            children: [
              Text(
                'YOUR ANSWER: ',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white54 : const Color(0xFF64748B),
                ),
              ),
              Text(
                selected != null ? 'Option $selected' : 'Not Answered',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: isUserCorrect ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                ),
              ),
              const SizedBox(width: 20),
              Text(
                'CORRECT ANSWER: ',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white54 : const Color(0xFF64748B),
                ),
              ),
              Text(
                'Option $correct',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF10B981),
                ),
              ),
            ],
          ),

          if (explanation != null && explanation.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0F172A)
                    : const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? Colors.white10 : const Color(0xFFDCFCE7),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF16A34A)),
                      const SizedBox(width: 6),
                      Text(
                        'Explanation',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    explanation,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : const Color(0xFF374151),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOptionItem(
    String key,
    String? text,
    String? selected,
    String correct,
    bool isDark,
  ) {
    if (text == null || text.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    final bool isSelected = selected == key;
    final bool isCorrectOption = correct == key;

    Color borderColor = isDark ? Colors.white10 : const Color(0xFFE2E8F0);
    Color backgroundColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    Color badgeColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    Color badgeTextColor = isDark ? Colors.white70 : const Color(0xFF64748B);

    if (isCorrectOption) {
      borderColor = const Color(0xFF10B981);
      backgroundColor = isDark ? const Color(0xFF064E3B).withOpacity(0.2) : const Color(0xFFECFDF5);
      badgeColor = const Color(0xFF10B981);
      badgeTextColor = Colors.white;
    } else if (isSelected) {
      borderColor = const Color(0xFFEF4444);
      backgroundColor = isDark ? const Color(0xFF7F1D1D).withOpacity(0.2) : const Color(0xFFFEF2F2);
      badgeColor = const Color(0xFFEF4444);
      badgeTextColor = Colors.white;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
          width: isSelected || isCorrectOption ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Text(
              key,
              style: GoogleFonts.inter(
                color: badgeTextColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: isDark ? Colors.white70 : const Color(0xFF334155),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.red, size: 60),
            const SizedBox(height: 16),
            Text(
              'Failed to load details',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: Colors.white70),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _fetchDetail,
              child: const Text('Retry'),
            )
          ],
        ),
      ),
    );
  }
}
