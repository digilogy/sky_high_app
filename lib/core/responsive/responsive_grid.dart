import 'package:flutter/material.dart';
import 'responsive_breakpoints.dart';
import 'responsive_extension.dart';

/// A simple grid widget that automatically adjusts column counts based on screen breakpoints.
///
/// Example:
/// ```dart
/// ResponsiveGrid(
///   mobileCrossAxisCount: 1,
///   tabletCrossAxisCount: 2,
///   desktopCrossAxisCount: 4,
///   children: [...],
/// )
/// ```
class ResponsiveGrid extends StatelessWidget {
  /// The children widgets.
  final List<Widget> children;

  /// Number of columns for mobile.
  final int mobileCrossAxisCount;

  /// Number of columns for tablet (falls back to [mobileCrossAxisCount] if null).
  final int? tabletCrossAxisCount;

  /// Number of columns for desktop (falls back to [tabletCrossAxisCount] then [mobileCrossAxisCount] if null).
  final int? desktopCrossAxisCount;

  /// Spacing between columns.
  final double crossAxisSpacing;

  /// Spacing between rows.
  final double mainAxisSpacing;

  /// Ratio of width to height for each child.
  final double childAspectRatio;

  /// Whether to use shrinkWrap.
  final bool shrinkWrap;

  /// The scroll physics.
  final ScrollPhysics? physics;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.mobileCrossAxisCount = 1,
    this.tabletCrossAxisCount,
    this.desktopCrossAxisCount,
    this.crossAxisSpacing = 16.0,
    this.mainAxisSpacing = 16.0,
    this.childAspectRatio = 1.0,
    this.shrinkWrap = true,
    this.physics = const NeverScrollableScrollPhysics(),
  });

  @override
  Widget build(BuildContext context) {
    final columns = context.responsiveValue<int>(
      mobile: mobileCrossAxisCount,
      tablet: tabletCrossAxisCount ?? mobileCrossAxisCount,
      desktop: desktopCrossAxisCount ?? tabletCrossAxisCount ?? mobileCrossAxisCount,
    );

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: crossAxisSpacing,
        mainAxisSpacing: mainAxisSpacing,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: children.length,
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemBuilder: (context, index) => children[index],
    );
  }
}

/// A column configuration for the Bootstrap-style responsive layout.
/// The grid width is divided into 12 virtual columns.
class ResponsiveGridCol {
  /// The widget content inside the column.
  final Widget child;

  /// Span (1-12) on mobile screens (< 600px). Defaults to 12 (full-width).
  final int xs;

  /// Span (1-12) on small tablet screens (600px - 900px).
  final int? sm;

  /// Span (1-12) on medium tablet screens (900px - 1200px).
  final int? md;

  /// Span (1-12) on desktop screens (1200px - 1600px).
  final int? lg;

  /// Span (1-12) on large desktop screens (>= 1600px).
  final int? xl;

  const ResponsiveGridCol({
    required this.child,
    this.xs = 12,
    this.sm,
    this.md,
    this.lg,
    this.xl,
  });

  /// Resolves the column's span count (1 to 12) based on the screen width.
  int getSpan(double width) {
    if (width < 600) {
      return xs;
    } else if (width < 900) {
      return sm ?? xs;
    } else if (width < 1200) {
      return md ?? sm ?? xs;
    } else if (width < 1600) {
      return lg ?? md ?? sm ?? xs;
    } else {
      return xl ?? lg ?? md ?? sm ?? xs;
    }
  }
}

/// A row widget for a Bootstrap-style 12-column responsive layout.
/// It wraps a collection of [ResponsiveGridCol] widgets and arranges them on a wrap layout.
///
/// Spacing is handled cleanly using gutters (padding) inside columns to avoid wrapping issues.
///
/// Example:
/// ```dart
/// ResponsiveGridRow(
///   gutter: 16.0,
///   children: [
///     ResponsiveGridCol(
///       xs: 12,
///       md: 8,
///       child: MainContentCard(),
///     ),
///     ResponsiveGridCol(
///       xs: 12,
///       md: 4,
///       child: SidebarCard(),
///     ),
///   ],
/// )
/// ```
class ResponsiveGridRow extends StatelessWidget {
  /// The collection of responsive columns.
  final List<ResponsiveGridCol> children;

  /// Spacing between adjacent columns (horizontal gutter).
  final double gutter;

  /// Vertical spacing between wrapped rows.
  final double runSpacing;

  const ResponsiveGridRow({
    super.key,
    required this.children,
    this.gutter = 16.0,
    this.runSpacing = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;

        return Wrap(
          spacing: 0,
          runSpacing: runSpacing,
          children: children.map((col) {
            final span = col.getSpan(totalWidth).clamp(1, 12);
            // Compute percentage-based width
            final itemWidth = (span / 12) * totalWidth;

            return SizedBox(
              width: itemWidth,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter / 2),
                child: col.child,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
