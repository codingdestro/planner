import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_palette.dart';
import 'app_type.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(
    brightness: Brightness.light,
    palette: AppPalette.light,
  );

  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    palette: AppPalette.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required AppPalette palette,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: brightness,
    ).copyWith(
      primary: palette.primary,
      onPrimary: brightness == Brightness.light
          ? AppColors.canvas
          : AppColors.inkDeep,
      secondary: palette.primary,
      onSecondary: brightness == Brightness.light
          ? AppColors.canvas
          : AppColors.inkDeep,
      surface: palette.canvas,
      onSurface: palette.inkDeep,
      surfaceContainerHighest: palette.surfaceSoft,
      outline: palette.hairline,
      outlineVariant: palette.hairlineSoft,
      error: palette.critical,
      onError: AppColors.canvas,
    );

    final textTheme = AppType.textTheme(palette);
    final pill = StadiumBorder(
      side: BorderSide(color: Colors.transparent, width: 0),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.canvas,
      canvasColor: palette.canvas,
      dividerColor: palette.hairlineSoft,
      fontFamily: AppType.bodyFamily,
      textTheme: textTheme,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.canvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: palette.inkDeep,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppType.screenTitle(palette.inkDeep),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.canvas,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.primarySoft,
        elevation: 0,
        height: 72,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => AppType.captionBold(
            states.contains(WidgetState.selected) ? palette.primary : palette.steel,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? palette.primary
                : palette.steel,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.pressed)
                ? palette.primaryDeep
                : palette.primary,
          ),
          foregroundColor: WidgetStatePropertyAll(colorScheme.onPrimary),
          textStyle: WidgetStatePropertyAll(AppType.buttonLabel(colorScheme.onPrimary)),
          minimumSize: const WidgetStatePropertyAll(
            Size(AppDimens.minTapTarget, AppDimens.buttonHeight),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          ),
          shape: WidgetStatePropertyAll(pill),
          elevation: const WidgetStatePropertyAll(0),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.pressed)
                ? palette.surfaceSoft
                : Colors.transparent,
          ),
          foregroundColor: WidgetStatePropertyAll(palette.inkDeep),
          side: WidgetStatePropertyAll(
            BorderSide(color: palette.hairline, width: 1),
          ),
          textStyle: WidgetStatePropertyAll(AppType.buttonLabel(palette.inkDeep)),
          minimumSize: const WidgetStatePropertyAll(
            Size(AppDimens.minTapTarget, AppDimens.buttonHeight),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          shape: WidgetStatePropertyAll(pill),
          elevation: const WidgetStatePropertyAll(0),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(palette.primary),
          textStyle: WidgetStatePropertyAll(AppType.buttonLabel(palette.primary)),
          minimumSize: const WidgetStatePropertyAll(Size(0, AppDimens.minTapTarget)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          shape: WidgetStatePropertyAll(pill),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(palette.inkDeep),
          minimumSize: const WidgetStatePropertyAll(Size(40, 40)),
          shape: const WidgetStatePropertyAll(CircleBorder()),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceSoft,
        hintStyle: AppType.bodySmall(palette.steel),
        labelStyle: AppType.bodySmall(palette.steel),
        floatingLabelStyle: AppType.captionBold(palette.primary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.base,
          vertical: AppDimens.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.rLg),
          borderSide: BorderSide(color: palette.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.rLg),
          borderSide: BorderSide(color: palette.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.rLg),
          borderSide: BorderSide(color: palette.fbBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.rLg),
          borderSide: BorderSide(color: palette.criticalStrong),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.rLg),
          borderSide: BorderSide(color: palette.criticalStrong, width: 2),
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.rXl),
          side: BorderSide(color: palette.hairlineSoft),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.hairlineSoft,
        thickness: 1,
        space: 1,
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.rXs),
        ),
        side: BorderSide(color: palette.hairline, width: 1.5),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.fbBlue
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(AppColors.canvas),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.canvas,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: palette.canvas,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimens.rXxl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.rXl),
        ),
        titleTextStyle: AppType.cardTitle(palette.inkDeep),
        contentTextStyle: AppType.body(palette.ink),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.rXl),
          side: BorderSide(color: palette.hairlineSoft),
        ),
        textStyle: AppType.bodySmall(palette.ink),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.inkButton,
        contentTextStyle: AppType.bodySmall(palette.onInkButton),
        actionTextColor: palette.warning,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.rXl),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.primary,
        linearTrackColor: palette.surfaceSoft,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: palette.steel,
        textColor: palette.inkDeep,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.base,
          vertical: AppDimens.xxs,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.surfaceSoft,
        selectedColor: palette.primarySoft,
        side: BorderSide(color: palette.hairlineSoft),
        shape: const StadiumBorder(),
        labelStyle: AppType.captionBold(palette.ink),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.sm,
          vertical: AppDimens.xxs,
        ),
      ),
    );
  }
}
