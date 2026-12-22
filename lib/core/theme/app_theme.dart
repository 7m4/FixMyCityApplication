// الثيم العام: يحدد المظهر الافتراضي للأزرار والحقول والكروت وشريط التنقل.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    const radius = BorderRadius.all(Radius.circular(AppRadius.md));
    const textColor = AppColors.navy;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.surface,
      error: AppColors.error,
    );

    return ThemeData(
      useMaterial3: true,
      primaryColor: AppColors.primary,
      fontFamily: AppTextStyles.fontFamily,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: scheme,
      appBarTheme: const AppBarThemeData(
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        surfaceTintColor: AppColors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          fontFamily: AppTextStyles.fontFamily, fontSize: AppFontSizes.title,
          fontWeight: FontWeight.bold, color: AppColors.white,
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          fontSize: AppFontSizes.heading, fontWeight: FontWeight.bold, color: textColor,
        ),
        titleLarge: TextStyle(
          fontSize: AppFontSizes.title, fontWeight: FontWeight.bold, color: textColor,
        ),
        titleMedium: TextStyle(
          fontSize: AppFontSizes.body, fontWeight: FontWeight.bold, color: textColor,
        ),
        bodyMedium: TextStyle(fontSize: AppFontSizes.bodySmall, color: AppColors.text),
      ),
      inputDecorationTheme: const InputDecorationThemeData(
        hintStyle: TextStyle(color: AppColors.hint, fontSize: AppFontSizes.hint),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.gap14),
        border: OutlineInputBorder(borderRadius: radius,
          borderSide: BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: radius,
          borderSide: BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: radius,
          borderSide: BorderSide(color: AppColors.primary, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: radius,
          borderSide: BorderSide(color: AppColors.error)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: radius,
          borderSide: BorderSide(color: AppColors.error, width: 1.5)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          minimumSize: const Size(AppSizes.size0, AppSizes.buttonHeight),
          elevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontFamily: AppTextStyles.fontFamily,
            fontWeight: FontWeight.bold),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(AppSizes.size0, AppSizes.buttonHeight),
          shape: const RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontFamily: AppTextStyles.fontFamily,
            fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(AppSizes.size0, AppSizes.buttonHeight),
          side: const BorderSide(color: AppColors.primary),
          shape: const RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontFamily: AppTextStyles.fontFamily,
            fontWeight: FontWeight.bold),
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.radius14)),
          side: BorderSide(color: AppColors.border),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        height: AppSizes.navigationHeight,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryLight,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
    );
  }
}
