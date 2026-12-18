import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'colors.dart';
import 'spacing.dart';
import 'typography.dart';

const _scheme = ColorScheme(
  brightness: Brightness.light,
  primary: AppColors.accent,
  onPrimary: AppColors.white,
  primaryContainer: AppColors.accentSoft,
  onPrimaryContainer: AppColors.accent,
  secondary: AppColors.primary,
  onSecondary: AppColors.ink,
  secondaryContainer: AppColors.primarySoft,
  onSecondaryContainer: AppColors.primaryInk,
  error: AppColors.danger,
  onError: AppColors.white,
  errorContainer: AppColors.dangerSoft,
  onErrorContainer: AppColors.danger,
  surface: AppColors.white,
  onSurface: AppColors.ink,
  surfaceContainerLowest: AppColors.white,
  surfaceContainerLow: AppColors.soft,
  surfaceContainer: AppColors.page,
  surfaceContainerHigh: AppColors.tint,
  onSurfaceVariant: AppColors.muted,
  outline: AppColors.line2,
  outlineVariant: AppColors.line,
);

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: _scheme,
    fontFamily: kFontFamily,
    scaffoldBackgroundColor: AppColors.white,
    splashFactory: InkSparkle.splashFactory,
    visualDensity: VisualDensity.standard,
    textTheme: const TextTheme(
      displayLarge: AppText.display,
      headlineLarge: AppText.h1,
      headlineMedium: AppText.h2,
      titleLarge: AppText.h3,
      titleMedium: AppText.label,
      bodyLarge: AppText.bodyLg,
      bodyMedium: AppText.bodyMd,
      bodySmall: AppText.bodySm,
      labelLarge: AppText.button,
      labelMedium: AppText.caption,
      labelSmall: AppText.micro,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppText.h3,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: AppColors.line2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Corners.xl),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: Corners.rLg),
      titleTextStyle: AppText.h3,
      contentTextStyle: AppText.bodyMd,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: TextStyle(
        fontFamily: kFontFamily,
        fontSize: 14,
        color: AppColors.white,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: Corners.rMd),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      hintStyle: const TextStyle(
        fontFamily: kFontFamily,
        fontSize: 14,
        color: AppColors.faint,
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: _border(AppColors.line),
      enabledBorder: _border(AppColors.line),
      focusedBorder: _border(AppColors.accent, width: 1.5),
      errorBorder: _border(AppColors.danger),
      focusedErrorBorder: _border(AppColors.danger, width: 1.5),
      disabledBorder: _border(AppColors.line),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: AppColors.tint,
      side: BorderSide.none,
      labelStyle: AppText.caption,
      shape: StadiumBorder(),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
      linearTrackColor: AppColors.tint,
      circularTrackColor: AppColors.tint,
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.accent,
      inactiveTrackColor: AppColors.tint,
      thumbColor: AppColors.accent,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.white
            : AppColors.white,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.accent
            : AppColors.tint,
      ),
      trackOutlineColor:
          const WidgetStatePropertyAll(Colors.transparent),
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: AppColors.ink,
      unselectedLabelColor: AppColors.muted,
      labelStyle: TextStyle(
        fontFamily: kFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      unselectedLabelStyle:
          TextStyle(fontFamily: kFontFamily, fontSize: 14),
      indicatorColor: AppColors.ink,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: AppColors.line,
    ),
  );
}

OutlineInputBorder _border(Color color, {double width = 1}) =>
    OutlineInputBorder(
      borderRadius: Corners.rMd,
      borderSide: BorderSide(color: color, width: width),
    );
