import 'package:flutter/material.dart';
import 'responsive_breakpoints.dart';
import 'responsive_extension.dart';

/// Predefined spacing tokens for margins and paddings in the app.
class AppSpacing {
  AppSpacing._();

  /// Extra small spacing: 4.0
  static const double xs = 4.0;

  /// Small spacing: 8.0
  static const double sm = 8.0;

  /// Medium spacing: 16.0
  static const double md = 16.0;

  /// Large spacing: 24.0
  static const double lg = 24.0;

  /// Extra large spacing: 32.0
  static const double xl = 32.0;

  /// Double extra large spacing: 48.0
  static const double xxl = 48.0;

  /// Triple extra large spacing: 64.0
  static const double xxxl = 80.0;
}

/// A responsive gap widget to add spacing inside lists, columns, or rows.
///
/// Example:
/// ```dart
/// Column(
///   children: [
///     Text('Title'),
///     AppGap.md(), // Adapts or uses standard medium spacer
///     Text('Description'),
///   ],
/// )
/// ```
class AppGap extends StatelessWidget {
  /// The horizontal spacing dimension.
  final double? width;

  /// The vertical spacing dimension.
  final double? height;

  /// Creates a raw gap widget.
  const AppGap({
    super.key,
    this.width,
    this.height,
  });

  /// 4px spacing (vertical by default, horizontal if [horizontal] is true).
  factory AppGap.xs({bool horizontal = false}) =>
      horizontal ? const AppGap(width: AppSpacing.xs) : const AppGap(height: AppSpacing.xs);

  /// 8px spacing (vertical by default, horizontal if [horizontal] is true).
  factory AppGap.sm({bool horizontal = false}) =>
      horizontal ? const AppGap(width: AppSpacing.sm) : const AppGap(height: AppSpacing.sm);

  /// 16px spacing (vertical by default, horizontal if [horizontal] is true).
  factory AppGap.md({bool horizontal = false}) =>
      horizontal ? const AppGap(width: AppSpacing.md) : const AppGap(height: AppSpacing.md);

  /// 24px spacing (vertical by default, horizontal if [horizontal] is true).
  factory AppGap.lg({bool horizontal = false}) =>
      horizontal ? const AppGap(width: AppSpacing.lg) : const AppGap(height: AppSpacing.lg);

  /// 32px spacing (vertical by default, horizontal if [horizontal] is true).
  factory AppGap.xl({bool horizontal = false}) =>
      horizontal ? const AppGap(width: AppSpacing.xl) : const AppGap(height: AppSpacing.xl);

  /// 48px spacing (vertical by default, horizontal if [horizontal] is true).
  factory AppGap.xxl({bool horizontal = false}) =>
      horizontal ? const AppGap(width: AppSpacing.xxl) : const AppGap(height: AppSpacing.xxl);

  /// 80px spacing (vertical by default, horizontal if [horizontal] is true).
  factory AppGap.xxxl({bool horizontal = false}) =>
      horizontal ? const AppGap(width: AppSpacing.xxxl) : const AppGap(height: AppSpacing.xxxl);

  /// A responsive gap that resolves its height or width dynamically based on breakpoints.
  factory AppGap.responsive(
    BuildContext context, {
    double mobile = AppSpacing.md,
    double? tablet,
    double? desktop,
    bool horizontal = false,
  }) {
    final resolved = context.responsiveValue(
      mobile: mobile,
      tablet: tablet ?? mobile,
      desktop: desktop ?? tablet ?? mobile,
    );
    return horizontal ? AppGap(width: resolved) : AppGap(height: resolved);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
    );
  }
}

/// The layout padding presets.
enum ResponsivePaddingPreset {
  /// Margins around the entire page/screen (mobile: 16, tablet: 24, desktop: 32).
  page,

  /// Margins inside a card or container (mobile: 12, tablet: 16, desktop: 20).
  card,

  /// Spacing between major vertical content blocks (mobile: 16, tablet: 20, desktop: 24).
  content,
}

/// A padding wrapper widget that dynamically changes its padding based on screen size.
///
/// Example:
/// ```dart
/// ResponsivePadding(
///   preset: ResponsivePaddingPreset.page,
///   child: ListView(...),
/// )
/// ```
class ResponsivePadding extends StatelessWidget {
  /// The child widget to wrap with padding.
  final Widget child;

  /// The preset padding configuration.
  final ResponsivePaddingPreset? preset;

  /// Custom horizontal padding for mobile, tablet, desktop.
  final double? mobileHorizontal;
  final double? tabletHorizontal;
  final double? desktopHorizontal;

  /// Custom vertical padding for mobile, tablet, desktop.
  final double? mobileVertical;
  final double? tabletVertical;
  final double? desktopVertical;

  /// Explicit padding overrides. If provided, they take precedence over presets.
  final EdgeInsets? mobilePadding;
  final EdgeInsets? tabletPadding;
  final EdgeInsets? desktopPadding;

  const ResponsivePadding({
    super.key,
    required this.child,
    this.preset = ResponsivePaddingPreset.page,
    this.mobileHorizontal,
    this.tabletHorizontal,
    this.desktopHorizontal,
    this.mobileVertical,
    this.tabletVertical,
    this.desktopVertical,
    this.mobilePadding,
    this.tabletPadding,
    this.desktopPadding,
  });

  @override
  Widget build(BuildContext context) {
    final padding = context.responsiveValue<EdgeInsets>(
      mobile: _getMobilePadding(),
      tablet: _getTabletPadding(),
      desktop: _getDesktopPadding(),
    );

    return Padding(
      padding: padding,
      child: child,
    );
  }

  EdgeInsets _getMobilePadding() {
    if (mobilePadding != null) return mobilePadding!;
    final h = mobileHorizontal ?? _getPresetHorizontal(ResponsiveDeviceType.mobile);
    final v = mobileVertical ?? _getPresetVertical(ResponsiveDeviceType.mobile);
    return EdgeInsets.symmetric(horizontal: h, vertical: v);
  }

  EdgeInsets _getTabletPadding() {
    if (tabletPadding != null) return tabletPadding!;
    final h = tabletHorizontal ?? _getPresetHorizontal(ResponsiveDeviceType.tablet);
    final v = tabletVertical ?? _getPresetVertical(ResponsiveDeviceType.tablet);
    return EdgeInsets.symmetric(horizontal: h, vertical: v);
  }

  EdgeInsets _getDesktopPadding() {
    if (desktopPadding != null) return desktopPadding!;
    final h = desktopHorizontal ?? _getPresetHorizontal(ResponsiveDeviceType.desktop);
    final v = desktopVertical ?? _getPresetVertical(ResponsiveDeviceType.desktop);
    return EdgeInsets.symmetric(horizontal: h, vertical: v);
  }

  double _getPresetHorizontal(ResponsiveDeviceType type) {
    if (preset == null) return 0.0;
    switch (preset!) {
      case ResponsivePaddingPreset.page:
        return switch (type) {
          ResponsiveDeviceType.mobile => AppSpacing.md,
          ResponsiveDeviceType.tablet => AppSpacing.lg,
          ResponsiveDeviceType.desktop => AppSpacing.xl,
        };
      case ResponsivePaddingPreset.card:
        return switch (type) {
          ResponsiveDeviceType.mobile => AppSpacing.sm * 1.5, // 12
          ResponsiveDeviceType.tablet => AppSpacing.md, // 16
          ResponsiveDeviceType.desktop => 20.0,
        };
      case ResponsivePaddingPreset.content:
        return switch (type) {
          ResponsiveDeviceType.mobile => AppSpacing.md,
          ResponsiveDeviceType.tablet => 20.0,
          ResponsiveDeviceType.desktop => AppSpacing.lg,
        };
    }
  }

  double _getPresetVertical(ResponsiveDeviceType type) {
    if (preset == null) return 0.0;
    switch (preset!) {
      case ResponsivePaddingPreset.page:
        return switch (type) {
          ResponsiveDeviceType.mobile => AppSpacing.md,
          ResponsiveDeviceType.tablet => AppSpacing.lg,
          ResponsiveDeviceType.desktop => AppSpacing.xl,
        };
      case ResponsivePaddingPreset.card:
        return switch (type) {
          ResponsiveDeviceType.mobile => AppSpacing.sm * 1.5,
          ResponsiveDeviceType.tablet => AppSpacing.md,
          ResponsiveDeviceType.desktop => 20.0,
        };
      case ResponsivePaddingPreset.content:
        return switch (type) {
          ResponsiveDeviceType.mobile => AppSpacing.md,
          ResponsiveDeviceType.tablet => 20.0,
          ResponsiveDeviceType.desktop => AppSpacing.lg,
        };
    }
  }
}
