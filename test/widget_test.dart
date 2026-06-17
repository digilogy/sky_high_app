import 'package:flutter_test/flutter_test.dart';
import 'package:sky_high/core/responsive/responsive_breakpoints.dart';

void main() {
  test('Responsive system basic compilation and logic smoke test', () {
    const double testMobileWidth = 375.0;
    const double testTabletWidth = 768.0;
    const double testDesktopWidth = 1440.0;

    expect(ResponsiveBreakpoints.isMobile(testMobileWidth), isTrue);
    expect(ResponsiveBreakpoints.isTablet(testTabletWidth), isTrue);
    expect(ResponsiveBreakpoints.isDesktop(testDesktopWidth), isTrue);
  });
}
