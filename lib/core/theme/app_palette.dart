import 'package:flutter/material.dart';

import 'app_colors.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.overdue,
    required this.today,
    required this.upcoming,
    required this.chartPrimary,
    required this.chartSecondary,
    required this.streakActive,
    required this.success,
  });

  final Color overdue;
  final Color today;
  final Color upcoming;
  final Color chartPrimary;
  final Color chartSecondary;
  final Color streakActive;
  final Color success;

  static const light = AppPalette(
    overdue: AppColors.overdue,
    today: AppColors.today,
    upcoming: AppColors.upcoming,
    chartPrimary: AppColors.chartPrimary,
    chartSecondary: AppColors.chartSecondary,
    streakActive: AppColors.streakActive,
    success: AppColors.success,
  );

  static const dark = AppPalette(
    overdue: AppColors.overdueDark,
    today: AppColors.todayDark,
    upcoming: AppColors.upcomingDark,
    chartPrimary: AppColors.chartPrimaryDark,
    chartSecondary: AppColors.chartSecondaryDark,
    streakActive: AppColors.streakActiveDark,
    success: AppColors.successDark,
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? light;

  @override
  AppPalette copyWith({
    Color? overdue,
    Color? today,
    Color? upcoming,
    Color? chartPrimary,
    Color? chartSecondary,
    Color? streakActive,
    Color? success,
  }) {
    return AppPalette(
      overdue: overdue ?? this.overdue,
      today: today ?? this.today,
      upcoming: upcoming ?? this.upcoming,
      chartPrimary: chartPrimary ?? this.chartPrimary,
      chartSecondary: chartSecondary ?? this.chartSecondary,
      streakActive: streakActive ?? this.streakActive,
      success: success ?? this.success,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) {
      return this;
    }
    return AppPalette(
      overdue: Color.lerp(overdue, other.overdue, t)!,
      today: Color.lerp(today, other.today, t)!,
      upcoming: Color.lerp(upcoming, other.upcoming, t)!,
      chartPrimary: Color.lerp(chartPrimary, other.chartPrimary, t)!,
      chartSecondary: Color.lerp(chartSecondary, other.chartSecondary, t)!,
      streakActive: Color.lerp(streakActive, other.streakActive, t)!,
      success: Color.lerp(success, other.success, t)!,
    );
  }
}
