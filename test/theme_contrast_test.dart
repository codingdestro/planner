import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planner/core/theme/app_palette.dart';

double _channel(double value) => value <= 0.03928
    ? value / 12.92
    : math.pow((value + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color color) =>
    0.2126 * _channel(color.r) +
    0.7152 * _channel(color.g) +
    0.0722 * _channel(color.b);

double contrastRatio(Color foreground, Color background) {
  final a = _luminance(foreground);
  final b = _luminance(background);
  final lighter = math.max(a, b);
  final darker = math.min(a, b);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  const minimum = 4.5;

  final cases = <String, List<(Color, Color)>>{
    'light': [
      (AppPalette.light.inkDeep, AppPalette.light.canvas),
      (AppPalette.light.ink, AppPalette.light.canvas),
      (AppPalette.light.steel, AppPalette.light.canvas),
      (AppPalette.light.slate, AppPalette.light.canvas),
      (AppPalette.light.primary, AppPalette.light.canvas),
      (AppPalette.light.primaryDeep, AppPalette.light.primarySoft),
      (AppPalette.light.critical, AppPalette.light.canvas),
      (AppPalette.light.success, AppPalette.light.canvas),
      (AppPalette.light.steel, AppPalette.light.surfaceSoft),
      (AppPalette.light.onInkButton, AppPalette.light.inkButton),
    ],
    'dark': [
      (AppPalette.dark.inkDeep, AppPalette.dark.canvas),
      (AppPalette.dark.ink, AppPalette.dark.canvas),
      (AppPalette.dark.steel, AppPalette.dark.canvas),
      (AppPalette.dark.slate, AppPalette.dark.canvas),
      (AppPalette.dark.primary, AppPalette.dark.canvas),
      (AppPalette.dark.primaryDeep, AppPalette.dark.primarySoft),
      (AppPalette.dark.critical, AppPalette.dark.canvas),
      (AppPalette.dark.success, AppPalette.dark.canvas),
      (AppPalette.dark.steel, AppPalette.dark.surfaceSoft),
      (AppPalette.dark.onInkButton, AppPalette.dark.inkButton),
    ],
  };

  for (final entry in cases.entries) {
    test('${entry.key} theme text pairs meet AA', () {
      for (final (foreground, background) in entry.value) {
        final ratio = contrastRatio(foreground, background);
        expect(
          ratio,
          greaterThanOrEqualTo(minimum),
          reason:
              '${entry.key} pair failed at '
              '${ratio.toStringAsFixed(2)}:1',
        );
      }
    });
  }

  test('disabled foreground is decorative only and stays out of text roles', () {
    expect(
      contrastRatio(AppPalette.light.disabled, AppPalette.light.canvas),
      lessThan(minimum),
    );
  });
}
