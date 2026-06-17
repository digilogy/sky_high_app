import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'responsive_extension.dart';

/// A systemized typography class that dynamically adjusts font sizes based on screen breakpoints.
/// It uses Outfit for headlines/displays and Inter for body text to maintain high-end aesthetics.
class ResponsiveTypography {
  ResponsiveTypography._();

  /// Massive hero text for dashboard banners or onboarding displays.
  static TextStyle display(
    BuildContext context, {
    Color? color,
    FontWeight fontWeight = FontWeight.w900,
    double height = 1.1,
    double letterSpacing = -1.0,
  }) {
    return GoogleFonts.outfit(
      fontSize: 36.sp(context),
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Primary page titles or screen headings.
  static TextStyle h1(
    BuildContext context, {
    Color? color,
    FontWeight fontWeight = FontWeight.w800,
    double height = 1.2,
    double letterSpacing = -0.5,
  }) {
    return GoogleFonts.outfit(
      fontSize: 28.sp(context),
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Section headers or large cards titles.
  static TextStyle h2(
    BuildContext context, {
    Color? color,
    FontWeight fontWeight = FontWeight.w700,
    double height = 1.25,
    double letterSpacing = -0.2,
  }) {
    return GoogleFonts.outfit(
      fontSize: 22.sp(context),
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Subsections, medium cards, or dialog titles.
  static TextStyle h3(
    BuildContext context, {
    Color? color,
    FontWeight fontWeight = FontWeight.w600,
    double height = 1.3,
  }) {
    return GoogleFonts.outfit(
      fontSize: 18.sp(context),
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  /// Large body text, standard titles, input text.
  static TextStyle bodyLarge(
    BuildContext context, {
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
    double height = 1.5,
  }) {
    return GoogleFonts.inter(
      fontSize: 16.sp(context),
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  /// Standard readable paragraph text or descriptions.
  static TextStyle bodyMedium(
    BuildContext context, {
    Color? color,
    FontWeight fontWeight = FontWeight.w400,
    double height = 1.5,
  }) {
    return GoogleFonts.inter(
      fontSize: 14.sp(context),
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  /// Small body text, caption, secondary elements.
  static TextStyle bodySmall(
    BuildContext context, {
    Color? color,
    FontWeight fontWeight = FontWeight.w400,
    double height = 1.4,
  }) {
    return GoogleFonts.inter(
      fontSize: 12.sp(context),
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  /// Extra small text for labels, badges, or helper lines.
  static TextStyle caption(
    BuildContext context, {
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
    double height = 1.3,
    double letterSpacing = 0.5,
  }) {
    return GoogleFonts.inter(
      fontSize: 10.sp(context),
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Semi-bold action labels, buttons, or navigation tabs.
  static TextStyle actionLabel(
    BuildContext context, {
    Color? color,
    FontWeight fontWeight = FontWeight.w700,
    double letterSpacing = 0.5,
  }) {
    return GoogleFonts.inter(
      fontSize: 14.sp(context),
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }
}
