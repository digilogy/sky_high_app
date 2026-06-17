import 'package:flutter/material.dart';
import '../../core/responsive/responsive_typography.dart';
import '../../core/responsive/responsive_padding.dart';

/// A standard, themed loading screen overlay shown when pages fetch backend services.
class LoadingStateView extends StatelessWidget {
  /// Custom message displayed below the progress indicator (defaults to null).
  final String? message;

  /// Custom color for the progress spinner (defaults to Theme primary color).
  final Color? spinnerColor;

  const LoadingStateView({super.key, this.message, this.spinnerColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final indicatorColor = spinnerColor ?? theme.primaryColor;

    return Center(
      child: ResponsivePadding(
        preset: ResponsivePaddingPreset.card,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircularProgressIndicator.adaptive(
              valueColor: AlwaysStoppedAnimation<Color>(indicatorColor),
            ),
            if (message != null) ...[
              AppGap.md(),
              Text(
                message!,
                style: ResponsiveTypography.bodyMedium(
                  context,
                  color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
