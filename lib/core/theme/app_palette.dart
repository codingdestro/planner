import 'package:flutter/material.dart';

import 'app_colors.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.canvas,
    required this.surfaceSoft,
    required this.hairline,
    required this.hairlineSoft,
    required this.primary,
    required this.primaryDeep,
    required this.primarySoft,
    required this.fbBlue,
    required this.inkDeep,
    required this.ink,
    required this.slate,
    required this.steel,
    required this.stone,
    required this.disabled,
    required this.success,
    required this.attention,
    required this.warning,
    required this.critical,
    required this.criticalStrong,
    required this.inkButton,
    required this.onInkButton,
  });

  final Color canvas;
  final Color surfaceSoft;
  final Color hairline;
  final Color hairlineSoft;
  final Color primary;
  final Color primaryDeep;
  final Color primarySoft;
  final Color fbBlue;
  final Color inkDeep;
  final Color ink;
  final Color slate;
  final Color steel;
  final Color stone;
  final Color disabled;
  final Color success;
  final Color attention;
  final Color warning;
  final Color critical;
  final Color criticalStrong;
  final Color inkButton;
  final Color onInkButton;

  Color get tagChipBackground => primarySoft;
  Color get tagChipLabel => primaryDeep;
  Color get streakActive => warning;
  Color get chartBar => primary;
  Color get chartTrack => surfaceSoft;
  Color get overdue => critical;

  static const light = AppPalette(
    canvas: AppColors.canvas,
    surfaceSoft: AppColors.surfaceSoft,
    hairline: AppColors.hairline,
    hairlineSoft: AppColors.hairlineSoft,
    primary: AppColors.primary,
    primaryDeep: AppColors.primaryDeep,
    primarySoft: AppColors.primarySoft,
    fbBlue: AppColors.fbBlue,
    inkDeep: AppColors.inkDeep,
    ink: AppColors.ink,
    slate: AppColors.slate,
    steel: AppColors.steel,
    stone: AppColors.stone,
    disabled: AppColors.disabledText,
    success: AppColors.success,
    attention: AppColors.attention,
    warning: AppColors.warning,
    critical: AppColors.critical,
    criticalStrong: AppColors.criticalStrong,
    inkButton: AppColors.inkButton,
    onInkButton: AppColors.onInkButton,
  );

  static const dark = AppPalette(
    canvas: AppColors.canvasDark,
    surfaceSoft: AppColors.surfaceSoftDark,
    hairline: AppColors.hairlineDark,
    hairlineSoft: AppColors.hairlineSoftDark,
    primary: AppColors.primaryDark,
    primaryDeep: AppColors.primaryDeepDark,
    primarySoft: AppColors.primarySoftDark,
    fbBlue: AppColors.primaryDark,
    inkDeep: AppColors.inkDeepDark,
    ink: AppColors.inkDark,
    slate: AppColors.slateDark,
    steel: AppColors.steelDark,
    stone: AppColors.steelDark,
    disabled: AppColors.steel,
    success: AppColors.successDark,
    attention: AppColors.attentionDark,
    warning: AppColors.warning,
    critical: AppColors.criticalDark,
    criticalStrong: AppColors.criticalDark,
    inkButton: AppColors.inkDeepDark,
    onInkButton: AppColors.inkDeep,
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? light;

  @override
  AppPalette copyWith({
    Color? canvas,
    Color? surfaceSoft,
    Color? hairline,
    Color? hairlineSoft,
    Color? primary,
    Color? primaryDeep,
    Color? primarySoft,
    Color? fbBlue,
    Color? inkDeep,
    Color? ink,
    Color? slate,
    Color? steel,
    Color? stone,
    Color? disabled,
    Color? success,
    Color? attention,
    Color? warning,
    Color? critical,
    Color? criticalStrong,
    Color? inkButton,
    Color? onInkButton,
  }) {
    return AppPalette(
      canvas: canvas ?? this.canvas,
      surfaceSoft: surfaceSoft ?? this.surfaceSoft,
      hairline: hairline ?? this.hairline,
      hairlineSoft: hairlineSoft ?? this.hairlineSoft,
      primary: primary ?? this.primary,
      primaryDeep: primaryDeep ?? this.primaryDeep,
      primarySoft: primarySoft ?? this.primarySoft,
      fbBlue: fbBlue ?? this.fbBlue,
      inkDeep: inkDeep ?? this.inkDeep,
      ink: ink ?? this.ink,
      slate: slate ?? this.slate,
      steel: steel ?? this.steel,
      stone: stone ?? this.stone,
      disabled: disabled ?? this.disabled,
      success: success ?? this.success,
      attention: attention ?? this.attention,
      warning: warning ?? this.warning,
      critical: critical ?? this.critical,
      criticalStrong: criticalStrong ?? this.criticalStrong,
      inkButton: inkButton ?? this.inkButton,
      onInkButton: onInkButton ?? this.onInkButton,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) {
      return this;
    }
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      canvas: mix(canvas, other.canvas),
      surfaceSoft: mix(surfaceSoft, other.surfaceSoft),
      hairline: mix(hairline, other.hairline),
      hairlineSoft: mix(hairlineSoft, other.hairlineSoft),
      primary: mix(primary, other.primary),
      primaryDeep: mix(primaryDeep, other.primaryDeep),
      primarySoft: mix(primarySoft, other.primarySoft),
      fbBlue: mix(fbBlue, other.fbBlue),
      inkDeep: mix(inkDeep, other.inkDeep),
      ink: mix(ink, other.ink),
      slate: mix(slate, other.slate),
      steel: mix(steel, other.steel),
      stone: mix(stone, other.stone),
      disabled: mix(disabled, other.disabled),
      success: mix(success, other.success),
      attention: mix(attention, other.attention),
      warning: mix(warning, other.warning),
      critical: mix(critical, other.critical),
      criticalStrong: mix(criticalStrong, other.criticalStrong),
      inkButton: mix(inkButton, other.inkButton),
      onInkButton: mix(onInkButton, other.onInkButton),
    );
  }
}
