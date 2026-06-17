import 'package:flutter/material.dart';
import 'responsive_breakpoints.dart';
import 'responsive_value.dart';

/// Extension methods on [BuildContext] to simplify responsive design queries and scaling.
extension ResponsiveExtension on BuildContext {
  /// Returns the current screen width.
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Returns the current screen height.
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Returns the shortest side of the screen.
  double get shortestSide => MediaQuery.sizeOf(this).shortestSide;

  /// Returns the current [Orientation].
  Orientation get orientation => MediaQuery.orientationOf(this);

  /// Returns the device type based on current screen width.
  ResponsiveDeviceType get deviceType => ResponsiveBreakpoints.getDeviceType(screenWidth);

  /// Returns true if the device is mobile.
  bool get isMobile => deviceType == ResponsiveDeviceType.mobile;

  /// Returns true if the device is tablet.
  bool get isTablet => deviceType == ResponsiveDeviceType.tablet;

  /// Returns true if the device is desktop.
  bool get isDesktop => deviceType == ResponsiveDeviceType.desktop;

  /// Returns true if orientation is landscape.
  bool get isLandscape => orientation == Orientation.landscape;

  /// Returns true if orientation is portrait.
  bool get isPortrait => orientation == Orientation.portrait;

  /// Dynamically resolves a value depending on the current active breakpoint.
  ///
  /// Example:
  /// ```dart
  /// double padding = context.responsiveValue(mobile: 16.0, tablet: 24.0, desktop: 32.0);
  /// ```
  T responsiveValue<T>({
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    return ResponsiveValue<T>(
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    ).resolve(this);
  }

  /// Scales [value] horizontally relative to a baseline mobile design width (375px).
  /// Capped to prevent overly large layouts on desktop or tablet.
  double scaleWidth(double value) {
    final factor = screenWidth / 375.0;
    // Cap the scale factor to prevent elements from blowing up on large desktop screens
    final maxAllowedFactor = isDesktop ? 1.6 : (isTablet ? 1.3 : 1.15);
    final minAllowedFactor = 0.85;
    final cappedFactor = factor.clamp(minAllowedFactor, maxAllowedFactor);
    return value * cappedFactor;
  }

  /// Scales [value] vertically relative to a baseline mobile design height (812px).
  /// Capped to prevent overly tall layouts.
  double scaleHeight(double value) {
    final factor = screenHeight / 812.0;
    final maxAllowedFactor = isDesktop ? 1.6 : (isTablet ? 1.3 : 1.15);
    final minAllowedFactor = 0.85;
    final cappedFactor = factor.clamp(minAllowedFactor, maxAllowedFactor);
    return value * cappedFactor;
  }

  /// Scales [value] for font size. Font sizes are scaled more conservatively
  /// than layouts to keep typography readable and elegant.
  double scaleFont(double value) {
    final factor = screenWidth / 375.0;
    // Keep font scaling compact: maximum 35% growth on desktop, 15% on tablet
    final maxAllowedFactor = isDesktop ? 1.35 : (isTablet ? 1.15 : 1.1);
    final minAllowedFactor = 0.9;
    final cappedFactor = factor.clamp(minAllowedFactor, maxAllowedFactor);
    return value * cappedFactor;
  }
}

/// Extension on [num] to allow quick responsive values when BuildContext is available.
///
/// Example:
/// ```dart
/// Container(
///   width: 100.w(context),
///   height: 200.h(context),
/// )
/// ```
extension ResponsiveNumExtension on num {
  /// Scales this value horizontally using [BuildContext.scaleWidth].
  double w(BuildContext context) => context.scaleWidth(toDouble());

  /// Scales this value vertically using [BuildContext.scaleHeight].
  double h(BuildContext context) => context.scaleHeight(toDouble());

  /// Scales this value as a font size using [BuildContext.scaleFont].
  double sp(BuildContext context) => context.scaleFont(toDouble());
}
