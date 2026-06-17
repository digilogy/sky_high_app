import 'package:flutter/material.dart';
import '../../core/responsive/responsive_typography.dart';
import '../../core/responsive/responsive_padding.dart';

/// A descriptive state view displayed when an operation fails.
class ErrorStateView extends StatelessWidget {
  /// The heading title of the error state (defaults to 'Something went wrong').
  final String title;

  /// Detailed description explaining the error.
  final String message;

  /// Optional icon displayed above the text (defaults to Icons.error_outline).
  final IconData icon;

  /// Optional callback executed when the user taps the retry button.
  final VoidCallback? onRetry;

  /// Text displayed inside the retry button (defaults to 'Try Again').
  final String retryText;

  const ErrorStateView({
    super.key,
    this.title = 'Something went wrong',
    required this.message,
    this.icon = Icons.error_outline_rounded,
    this.onRetry,
    this.retryText = 'Try Again',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ResponsivePadding(
          preset: ResponsivePaddingPreset.card,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: theme.colorScheme.error.withOpacity(0.1),
                child: Icon(icon, size: 40, color: theme.colorScheme.error),
              ),
              AppGap.lg(),
              Text(
                title,
                style: ResponsiveTypography.h2(
                  context,
                  color: theme.colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
              AppGap.sm(),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  message,
                  style: ResponsiveTypography.bodyMedium(
                    context,
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.65),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (onRetry != null) ...[
                AppGap.xl(),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: onRetry,
                  icon: const Icon(Icons.replay_rounded, size: 18),
                  label: Text(
                    retryText,
                    style: ResponsiveTypography.actionLabel(
                      context,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
