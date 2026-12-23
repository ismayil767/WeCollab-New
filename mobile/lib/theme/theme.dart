import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'colors.dart';
import 'spacing.dart';
import 'typography.dart';

const _scheme = ColorScheme(
  brightness: Brightness.light,
  primary: AppColors.accent,
  onPrimary: AppColors.white,
  primaryContainer: AppColors.lavender,
  onPrimaryContainer: AppColors.accent,
  secondary: AppColors.amber,
  onSecondary: AppColors.ink,
  secondaryContainer: AppColors.sand,
  onSecondaryContainer: AppColors.amberInk,
  error: AppColors.rose,
  onError: AppColors.white,
  errorContainer: AppColors.roseSoft,
  onErrorContainer: AppColors.rose,
  surface: AppColors.white,
  onSurface: AppColors.ink,
  surfaceContainerLowest: AppColors.white,
  surfaceContainerLow: AppColors.surfaceAlt,
  surfaceContainer: AppColors.page,
  surfaceContainerHigh: AppColors.lavender,
  onSurfaceVariant: AppColors.body,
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
    textTheme: const TextTheme(
      displayLarge: AppText.title,
      headlineLarge: AppText.h1,
      headlineMedium: AppText.h2,
      titleLarge: AppText.h3,
      titleMedium: AppText.h4,
      titleSmall: AppText.h5,
      bodyLarge: AppText.body,
      bodyMedium: AppText.sub,
      bodySmall: AppText.small,
      labelLarge: AppText.label,
      labelMedium: AppText.pill,
      labelSmall: AppText.micro,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: AppText.h5,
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: Corners.card),
      titleTextStyle: AppText.h3,
      contentTextStyle: AppText.body,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: AppText.sub.copyWith(color: AppColors.white),
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: Corners.button),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      hintStyle: AppText.body.copyWith(color: AppColors.faint),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      border: _border(AppColors.line),
      enabledBorder: _border(AppColors.line),
      focusedBorder: _border(AppColors.accent, width: 1.5),
      errorBorder: _border(AppColors.rose),
      focusedErrorBorder: _border(AppColors.rose, width: 1.5),
      disabledBorder: _border(AppColors.line),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
      linearTrackColor: AppColors.line,
      circularTrackColor: AppColors.line,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(AppColors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.accent
            : AppColors.line2,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
  );
}

OutlineInputBorder _border(Color color, {double width = 1}) =>
    OutlineInputBorder(
      borderRadius: Corners.button,
      borderSide: BorderSide(color: color, width: width),
    );
