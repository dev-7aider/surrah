import 'package:flutter/material.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';

class AppButtonStyles {
  static final OutlinedBorder defaultButtonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.radius12),
  );

  static const EdgeInsets defaultButtonPadding = EdgeInsets.symmetric(
    vertical: 11,
    horizontal: 20,
  );

  static const Size defaultMinimumSize = Size(64, 46);
  static const double _outlinedBorderWidth = 1.2;

  // Primary Button Styles
  static ButtonStyle primaryActive(ThemeMode themeMode) =>
      FilledButton.styleFrom(
        backgroundColor: AppColors.primary600,
        foregroundColor: AppColors.light,
        shape: defaultButtonShape,
        padding: defaultButtonPadding,
        minimumSize: defaultMinimumSize,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );

  static ButtonStyle primaryInactive(ThemeMode themeMode) =>
      FilledButton.styleFrom(
        backgroundColor: themeMode == ThemeMode.light
            ? AppColors.primary500
            : AppColors.dark,
        foregroundColor: themeMode == ThemeMode.light
            ? AppColors.primary100
            : AppColors.primary500,
        shape: defaultButtonShape,
        padding: defaultButtonPadding,
        minimumSize: defaultMinimumSize,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );

  static ButtonStyle primaryOutlinedActive(ThemeMode themeMode) =>
      FilledButton.styleFrom(
        backgroundColor: themeMode == ThemeMode.light
            ? AppColors.light
            : Colors.transparent,
        foregroundColor: AppColors.primary,
        shape: defaultButtonShape.copyWith(
          side: const BorderSide(
            color: AppColors.primary,
            width: _outlinedBorderWidth,
          ),
        ),
        padding: defaultButtonPadding,
        minimumSize: defaultMinimumSize,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );

  static ButtonStyle primaryOutlinedInactive(ThemeMode themeMode) =>
      FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: themeMode == ThemeMode.light
            ? AppColors.primary100
            : Colors.transparent,
        shape: defaultButtonShape.copyWith(
          side: BorderSide(
            color: themeMode == ThemeMode.light
                ? AppColors.neutral700
                : AppColors.neutral800,
            width: _outlinedBorderWidth,
          ),
        ),
        padding: defaultButtonPadding,
        minimumSize: defaultMinimumSize,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );

  // Secondary Button Styles
  static ButtonStyle secondaryActive(ThemeMode themeMode) =>
      FilledButton.styleFrom(
        backgroundColor: themeMode == ThemeMode.light
            ? AppColors.secondary600
            : AppColors.dark,
        foregroundColor: themeMode == ThemeMode.light
            ? AppColors.light
            : AppColors.secondary600,
        shape: defaultButtonShape,
        padding: defaultButtonPadding,
        minimumSize: defaultMinimumSize,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );

  static ButtonStyle secondaryInactive(ThemeMode themeMode) =>
      FilledButton.styleFrom(
        backgroundColor: themeMode == ThemeMode.light
            ? AppColors.secondary200
            : AppColors.dark,
        foregroundColor: themeMode == ThemeMode.light
            ? AppColors.secondary500
            : AppColors.secondary200,
        shape: defaultButtonShape,
        padding: defaultButtonPadding,
        minimumSize: defaultMinimumSize,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );

  static ButtonStyle secondaryOutlinedActive(ThemeMode themeMode) =>
      FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: themeMode == ThemeMode.light
            ? AppColors.neutral100
            : Colors.transparent,
        shape: defaultButtonShape.copyWith(
          side: const BorderSide(
            color: AppColors.secondary600,
            width: _outlinedBorderWidth,
          ),
        ),
        padding: defaultButtonPadding,
        minimumSize: defaultMinimumSize,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );

  static ButtonStyle secondaryOutlinedInactive(ThemeMode themeMode) =>
      FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: themeMode == ThemeMode.light
            ? AppColors.secondary200
            : Colors.transparent,
        shape: defaultButtonShape.copyWith(
          side: BorderSide(
            color: themeMode == ThemeMode.light
                ? AppColors.neutral700
                : AppColors.neutral800,
            width: _outlinedBorderWidth,
          ),
        ),
        padding: defaultButtonPadding,
        minimumSize: defaultMinimumSize,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );

  // Tertiary Button Styles
  static ButtonStyle tertiaryActive(ThemeMode themeMode) =>
      FilledButton.styleFrom(
        backgroundColor: themeMode == ThemeMode.light
            ? AppColors.tertiary600
            : AppColors.dark,
        foregroundColor: themeMode == ThemeMode.light
            ? AppColors.light
            : AppColors.tertiary600,
        shape: defaultButtonShape,
        padding: defaultButtonPadding,
        minimumSize: defaultMinimumSize,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );

  static ButtonStyle tertiaryInactive(ThemeMode themeMode) =>
      FilledButton.styleFrom(
        backgroundColor: themeMode == ThemeMode.light
            ? AppColors.tertiary200
            : AppColors.dark,
        foregroundColor: themeMode == ThemeMode.light
            ? AppColors.tertiary500
            : AppColors.tertiary200,
        shape: defaultButtonShape,
        padding: defaultButtonPadding,
        minimumSize: defaultMinimumSize,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );

  static ButtonStyle tertiaryOutlinedActive(ThemeMode themeMode) =>
      FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: themeMode == ThemeMode.light
            ? AppColors.light
            : Colors.transparent,
        shape: defaultButtonShape.copyWith(
          side: const BorderSide(
            color: AppColors.tertiary600,
            width: _outlinedBorderWidth,
          ),
        ),
        padding: defaultButtonPadding,
        minimumSize: defaultMinimumSize,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );

  static ButtonStyle tertiaryOutlinedInactive(ThemeMode themeMode) =>
      FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: themeMode == ThemeMode.light
            ? AppColors.light
            : Colors.transparent,
        shape: defaultButtonShape.copyWith(
          side: BorderSide(
            color: themeMode == ThemeMode.light
                ? AppColors.neutral700
                : AppColors.neutral800,
            width: _outlinedBorderWidth,
          ),
        ),
        padding: defaultButtonPadding,
        minimumSize: defaultMinimumSize,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );
}
