import 'package:flutter/material.dart';
import 'responsive_breakpoints.dart';
import 'responsive_extension.dart';

/// A widget builder callback for responsive layouts.
typedef ResponsiveWidgetBuilder = Widget Function(BuildContext context);

/// A layout widget that displays a different child based on the screen's breakpoint.
///
/// Example:
/// ```dart
/// ResponsiveLayout(
///   mobile: (context) => MobileView(),
///   tablet: (context) => TabletView(),
///   desktop: (context) => DesktopView(),
/// )
/// ```
class ResponsiveLayout extends StatelessWidget {
  /// Builder for mobile screens (width < 600).
  final ResponsiveWidgetBuilder mobile;

  /// Builder for tablet screens (600 <= width < 1024). Falls back to [mobile] if null.
  final ResponsiveWidgetBuilder? tablet;

  /// Builder for desktop screens (width >= 1024). Falls back to [tablet] or [mobile] if null.
  final ResponsiveWidgetBuilder? desktop;

  /// Creates a responsive layout widget.
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final deviceType = ResponsiveBreakpoints.getDeviceType(constraints.maxWidth);

        switch (deviceType) {
          case ResponsiveDeviceType.mobile:
            return mobile(context);
          case ResponsiveDeviceType.tablet:
            if (tablet != null) return tablet!(context);
            return mobile(context);
          case ResponsiveDeviceType.desktop:
            if (desktop != null) return desktop!(context);
            if (tablet != null) return tablet!(context);
            return mobile(context);
        }
      },
    );
  }
}

/// A widget that controls visibility of its [child] depending on the screen size.
///
/// Example:
/// ```dart
/// ResponsiveVisibility(
///   desktop: true,
///   tablet: false,
///   mobile: false,
///   child: FloatingSidebar(),
/// )
/// ```
class ResponsiveVisibility extends StatelessWidget {
  /// The widget to show/hide.
  final Widget child;

  /// Whether the child is visible on mobile.
  final bool mobile;

  /// Whether the child is visible on tablet.
  final bool tablet;

  /// Whether the child is visible on desktop.
  final bool desktop;

  /// Whether to maintain the child state when hidden.
  final bool maintainState;

  /// Whether to maintain the child animation when hidden.
  final bool maintainAnimation;

  /// Whether to maintain the child size when hidden.
  final bool maintainSize;

  /// Creates a responsive visibility controller.
  const ResponsiveVisibility({
    super.key,
    required this.child,
    this.mobile = true,
    this.tablet = true,
    this.desktop = true,
    this.maintainState = false,
    this.maintainAnimation = false,
    this.maintainSize = false,
  });

  @override
  Widget build(BuildContext context) {
    final deviceType = context.deviceType;
    final isVisible = switch (deviceType) {
      ResponsiveDeviceType.mobile => mobile,
      ResponsiveDeviceType.tablet => tablet,
      ResponsiveDeviceType.desktop => desktop,
    };

    return Visibility(
      visible: isVisible,
      maintainState: maintainState,
      maintainAnimation: maintainAnimation,
      maintainSize: maintainSize,
      child: child,
    );
  }
}
