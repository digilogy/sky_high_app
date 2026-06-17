import 'package:flutter/material.dart';
import 'responsive_breakpoints.dart';

/// A utility class to declare values that adapt based on the active screen breakpoint.
///
/// Example:
/// ```dart
/// final crossAxisCount = ResponsiveValue<int>(
///   mobile: 2,
///   tablet: 4,
///   desktop: 6,
/// ).resolve(context);
/// ```
class ResponsiveValue<T> {
  /// The value used on mobile screens.
  final T mobile;

  /// The value used on tablet screens (falls back to [mobile] if null).
  final T? tablet;

  /// The value used on desktop screens (falls back to [tablet], then [mobile] if null).
  final T? desktop;

  /// Creates a responsive value container.
  const ResponsiveValue({required this.mobile, this.tablet, this.desktop});

  /// Resolves the correct value for the current screen size using the provided [BuildContext].
  T resolve(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final deviceType = ResponsiveBreakpoints.getDeviceType(width);

    switch (deviceType) {
      case ResponsiveDeviceType.mobile:
        return mobile;
      case ResponsiveDeviceType.tablet:
        return tablet ?? mobile;
      case ResponsiveDeviceType.desktop:
        return desktop ?? tablet ?? mobile;
    }
  }
}
