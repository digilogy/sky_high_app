import 'package:flutter/material.dart';
import 'responsive_extension.dart';

/// A wrapper widget that constrains content to a maximum width on large screens (e.g. desktop/web)
/// and centers it horizontally to maintain an elegant and professional UI.
///
/// Example:
/// ```dart
/// Scaffold(
///   body: ResponsiveContainer(
///     maxWidth: 1100.0,
///     child: HomePageContent(),
///   ),
/// )
/// ```
class ResponsiveContainer extends StatelessWidget {
  /// The main content of the container.
  final Widget child;

  /// The maximum allowed width of the content (defaults to 1200.0).
  final double maxWidth;

  /// The background color of the outer canvas (when screen width > maxWidth).
  final Color? outerBackgroundColor;

  /// The background decoration of the inner content card.
  final Decoration? contentDecoration;

  /// The background color of the inner content card.
  final Color? contentBackgroundColor;

  /// Optional padding to apply to the inner content.
  final EdgeInsets? padding;

  /// Whether to wrap the container in a [SafeArea].
  final bool useSafeArea;

  /// Creates a responsive container widget.
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 1200.0,
    this.outerBackgroundColor,
    this.contentDecoration,
    this.contentBackgroundColor,
    this.padding,
    this.useSafeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      decoration: contentDecoration ??
          (contentBackgroundColor != null ? BoxDecoration(color: contentBackgroundColor) : null),
      padding: padding,
      child: child,
    );

    if (useSafeArea) {
      content = SafeArea(child: content);
    }

    return Container(
      color: outerBackgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
        ),
        child: content,
      ),
    );
  }
}
