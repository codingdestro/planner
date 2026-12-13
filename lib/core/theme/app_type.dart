import 'package:flutter/material.dart';

import 'app_palette.dart';

abstract final class AppType {
  static const displayFamily = 'SplineSans';
  static const bodyFamily = 'Montserrat';

  static FontWeight _weight(double value) =>
      FontWeight.values[((value / 100).round() - 1).clamp(0, 8)];

  static TextStyle display({
    required double size,
    required double weight,
    required double height,
    required Color color,
    double tracking = 0,
  }) {
    return TextStyle(
      fontFamily: displayFamily,
      fontSize: size,
      height: height,
      letterSpacing: tracking,
      color: color,
      fontWeight: _weight(weight),
      fontVariations: [FontVariation('wght', weight)],
    );
  }

  static TextStyle text({
    required double size,
    required double weight,
    required double height,
    required Color color,
    double tracking = 0,
  }) {
    return TextStyle(
      fontFamily: bodyFamily,
      fontSize: size,
      height: height,
      letterSpacing: tracking,
      color: color,
      fontWeight: _weight(weight),
      fontVariations: [FontVariation('wght', weight)],
    );
  }

  static TextStyle screenTitle(Color color) =>
      display(size: 24, weight: 500, height: 1.25, color: color);

  static TextStyle screenSubtitle(Color color) =>
      text(size: 14, weight: 400, height: 1.43, color: color, tracking: -0.14);

  static TextStyle sectionHeader(Color color) =>
      display(size: 20, weight: 500, height: 1.28, color: color);

  static TextStyle cardTitle(Color color) =>
      display(size: 18, weight: 500, height: 1.25, color: color);

  static TextStyle statValue(Color color) =>
      display(size: 32, weight: 500, height: 1.16, color: color);

  static TextStyle taskTitle(Color color) =>
      text(size: 16, weight: 700, height: 1.5, color: color, tracking: -0.16);

  static TextStyle body(Color color) =>
      text(size: 16, weight: 400, height: 1.5, color: color, tracking: -0.16);

  static TextStyle bodySmall(Color color) =>
      text(size: 14, weight: 400, height: 1.43, color: color, tracking: -0.14);

  static TextStyle buttonLabel(Color color) =>
      text(size: 14, weight: 700, height: 1.43, color: color, tracking: -0.14);

  static TextStyle caption(Color color) =>
      text(size: 12, weight: 400, height: 1.33, color: color);

  static TextStyle captionBold(Color color) =>
      text(size: 12, weight: 700, height: 1.33, color: color);

  static TextTheme textTheme(AppPalette palette) => TextTheme(
    displayLarge: statValue(palette.inkDeep),
    displayMedium: statValue(palette.inkDeep),
    displaySmall: screenTitle(palette.inkDeep),
    headlineLarge: screenTitle(palette.inkDeep),
    headlineMedium: screenTitle(palette.inkDeep),
    headlineSmall: screenTitle(palette.inkDeep),
    titleLarge: screenTitle(palette.inkDeep),
    titleMedium: cardTitle(palette.inkDeep),
    titleSmall: sectionHeader(palette.inkDeep),
    bodyLarge: body(palette.ink),
    bodyMedium: body(palette.ink),
    bodySmall: bodySmall(palette.steel),
    labelLarge: buttonLabel(palette.inkDeep),
    labelMedium: captionBold(palette.steel),
    labelSmall: caption(palette.steel),
  );
}
