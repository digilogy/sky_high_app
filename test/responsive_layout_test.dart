import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_high/core/responsive/responsive_breakpoints.dart';
import 'package:sky_high/core/responsive/responsive_value.dart';
import 'package:sky_high/core/responsive/responsive_extension.dart';
import 'package:sky_high/core/responsive/responsive_layout.dart';
import 'package:sky_high/core/responsive/responsive_padding.dart';
import 'package:sky_high/core/responsive/responsive_container.dart';
import 'package:sky_high/core/responsive/responsive_grid.dart';

void main() {
  group('ResponsiveBreakpoints Tests', () {
    test('resolves device type correctly', () {
      expect(
        ResponsiveBreakpoints.getDeviceType(320),
        ResponsiveDeviceType.mobile,
      );
      expect(
        ResponsiveBreakpoints.getDeviceType(599),
        ResponsiveDeviceType.mobile,
      );
      expect(
        ResponsiveBreakpoints.getDeviceType(600),
        ResponsiveDeviceType.tablet,
      );
      expect(
        ResponsiveBreakpoints.getDeviceType(1023),
        ResponsiveDeviceType.tablet,
      );
      expect(
        ResponsiveBreakpoints.getDeviceType(1024),
        ResponsiveDeviceType.desktop,
      );
      expect(
        ResponsiveBreakpoints.getDeviceType(1920),
        ResponsiveDeviceType.desktop,
      );
    });

    test('helpers return correct booleans', () {
      expect(ResponsiveBreakpoints.isMobile(400), isTrue);
      expect(ResponsiveBreakpoints.isMobile(700), isFalse);

      expect(ResponsiveBreakpoints.isTablet(700), isTrue);
      expect(ResponsiveBreakpoints.isTablet(400), isFalse);

      expect(ResponsiveBreakpoints.isDesktop(1200), isTrue);
      expect(ResponsiveBreakpoints.isDesktop(700), isFalse);
    });
  });

  group('ResponsiveValue Tests', () {
    testWidgets('resolves values correctly based on constraints', (
      WidgetTester tester,
    ) async {
      late String resolved;

      final responsiveValue = const ResponsiveValue<String>(
        mobile: 'mobile_val',
        tablet: 'tablet_val',
        desktop: 'desktop_val',
      );

      // 1. Mobile viewport
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              resolved = responsiveValue.resolve(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(resolved, 'mobile_val');

      // 2. Tablet viewport
      tester.view.physicalSize = const Size(750, 1000);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              resolved = responsiveValue.resolve(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(resolved, 'tablet_val');

      // 3. Desktop viewport
      tester.view.physicalSize = const Size(1200, 900);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              resolved = responsiveValue.resolve(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(resolved, 'desktop_val');
    });
  });

  group('ResponsiveLayout Widget Tests', () {
    testWidgets('renders mobile child on mobile size', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResponsiveLayout(
              mobile: (context) => const Text('MobileView'),
              tablet: (context) => const Text('TabletView'),
              desktop: (context) => const Text('DesktopView'),
            ),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('MobileView'), findsOneWidget);
      expect(find.text('TabletView'), findsNothing);
      expect(find.text('DesktopView'), findsNothing);
    });

    testWidgets('renders tablet child on tablet size', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResponsiveLayout(
              mobile: (context) => const Text('MobileView'),
              tablet: (context) => const Text('TabletView'),
              desktop: (context) => const Text('DesktopView'),
            ),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('TabletView'), findsOneWidget);
      expect(find.text('MobileView'), findsNothing);
      expect(find.text('DesktopView'), findsNothing);
    });

    testWidgets('renders desktop child on desktop size', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResponsiveLayout(
              mobile: (context) => const Text('MobileView'),
              tablet: (context) => const Text('TabletView'),
              desktop: (context) => const Text('DesktopView'),
            ),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('DesktopView'), findsOneWidget);
      expect(find.text('TabletView'), findsNothing);
      expect(find.text('MobileView'), findsNothing);
    });
  });

  group('ResponsiveVisibility Widget Tests', () {
    testWidgets('shows child only when flag matches breakpoint', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: const Scaffold(
            body: ResponsiveVisibility(
              mobile: false,
              tablet: true,
              desktop: true,
              child: Text('VisibleElement'),
            ),
          ),
        ),
      );

      // Hidden on mobile size
      expect(find.text('VisibleElement'), findsNothing);

      // Now set size to tablet
      tester.view.physicalSize = const Size(800, 1000);
      await tester.pumpWidget(
        MaterialApp(
          home: const Scaffold(
            body: ResponsiveVisibility(
              mobile: false,
              tablet: true,
              desktop: true,
              child: Text('VisibleElement'),
            ),
          ),
        ),
      );

      // Found on tablet size
      expect(find.text('VisibleElement'), findsOneWidget);
    });
  });

  group('ResponsiveGridRow Bootstrap Tests', () {
    testWidgets('calculates fractional column widths correctly', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 1200,
              child: ResponsiveGridRow(
                gutter: 0,
                runSpacing: 0,
                children: [
                  ResponsiveGridCol(
                    xs: 12,
                    sm: 6,
                    lg: 4,
                    child: const SizedBox(height: 50, child: Text('Col1')),
                  ),
                  ResponsiveGridCol(
                    xs: 12,
                    sm: 6,
                    lg: 8,
                    child: const SizedBox(height: 50, child: Text('Col2')),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pump();

      final col1Size = tester.getSize(find.text('Col1'));
      final col2Size = tester.getSize(find.text('Col2'));

      // Total width = 1200. With width = 1200:
      // In getSpan: width < 1200 is md. Width < 1600 (i.e. 1200) is lg.
      // So width is 1200, resolves to lg.
      // Col1 lg = 4 (4/12 * 1200 = 400).
      // Col2 lg = 8 (8/12 * 1200 = 800).
      expect(col1Size.width, 400.0);
      expect(col2Size.width, 800.0);
    });
  });
}
