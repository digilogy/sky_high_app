import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/responsive/responsive_typography.dart';
import '../../core/responsive/responsive_padding.dart';

/// A friendly template display shown when lists or tables are currently empty.
class EmptyStateView extends StatelessWidget {
  /// The heading title of the empty state (defaults to 'No items found').
  final String title;

  /// Subtext details advising the user on what to do.
  final String message;

  /// Optional icon displayed above text labels (defaults to Icons.folder_open_rounded).
  final IconData icon;

  /// Optional action button callback.
  final VoidCallback? onAction;

  /// Action button label text (defaults to 'Add New').
  final String? actionText;

  const EmptyStateView({
    super.key,
    this.title = 'No items found',
    required this.message,
    this.icon = Icons.folder_open_rounded,
    this.onAction,
    this.actionText,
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
                backgroundColor: theme.primaryColor.withOpacity(0.08),
                child: Icon(
                  icon,
                  size: 40,
                  color: theme.primaryColor.withOpacity(0.8),
                ),
              ),
              AppGap.lg(),
              Text(
                title,
                style: ResponsiveTypography.h2(context, color: theme.textTheme.headlineMedium?.color),
                textAlign: TextAlign.center,
              ),
              AppGap.sm(),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  message,
                  style: ResponsiveTypography.bodyMedium(
                    context,
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (onAction != null && actionText != null) ...[
                AppGap.xl(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButton,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: onAction,
                  child: Text(
                    actionText!,
                    style: ResponsiveTypography.actionLabel(context, color: Colors.white),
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
