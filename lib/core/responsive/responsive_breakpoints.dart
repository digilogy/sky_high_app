import 'package:flutter/material.dart';

/// Defines the device types supported by the responsive layout system.
enum ResponsiveDeviceType {
  /// Mobile screen (width < 600)
  mobile,

  /// Tablet screen (width >= 600 and < 1024)
  tablet,

  /// Desktop / Web screen (width >= 1024)
  desktop,
}

/// Constant breakpoints used to segment screens.
class ResponsiveBreakpoints {
  /// Maximum width for mobile devices. Any width smaller than this is mobile.
  static const double mobileMax = 600.0;

  /// Maximum width for tablet devices. Widths between [mobileMax] and this are tablets.
  static const double tabletMax = 1024.0;

  /// Private constructor to prevent instantiation.
  const ResponsiveBreakpoints._();

  /// Determines the [ResponsiveDeviceType] based on the screen width.
  static ResponsiveDeviceType getDeviceType(double width) {
    if (width < mobileMax) {
      return ResponsiveDeviceType.mobile;
    } else if (width < tabletMax) {
      return ResponsiveDeviceType.tablet;
    } else {
      return ResponsiveDeviceType.desktop;
    }
  }

  /// Helper to check if the width corresponds to mobile.
  static bool isMobile(double width) => width < mobileMax;

  /// Helper to check if the width corresponds to tablet.
  static bool isTablet(double width) => width >= mobileMax && width < tabletMax;

  /// Helper to check if the width corresponds to desktop.
  static bool isDesktop(double width) => width >= tabletMax;
}
