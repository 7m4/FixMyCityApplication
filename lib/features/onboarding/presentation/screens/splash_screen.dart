// شاشة البداية أثناء استعادة الجلسة وتهيئة الاتصال بالخادم.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: AppSizes.departmentCardHeight,
                  height: AppSizes.departmentCardHeight,
                  decoration: BoxDecoration(
                    color: AppColors.legacyHeaderAccent,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: const Icon(
                    Icons.location_city_outlined,
                    color: AppColors.white,
                    size: AppSizes.size42,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'FixMyCity',
                  style: TextStyle(
                    fontSize: AppFontSizes.display,
                    color: AppColors.white,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const Text(
                  'معًا لحي أفضل',
                  style: TextStyle(
                    fontSize: AppFontSizes.bodySmall,
                    color: AppColors.white70,
                  ),
                ),
                const SizedBox(height: AppSpacing.gap28),
                const Text(
                  'صوتك خطوة نحو مدينة أفضل',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSizes.subtitle,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.gap28),
                const _CityIllustration(),
                const Spacer(),
                const CircularProgressIndicator(
                  color: AppColors.white,
                  strokeWidth: 2,
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'جارٍ تهيئة التطبيق...',
                  style: TextStyle(
                    color: AppColors.white70,
                    fontSize: AppFontSizes.bodySmall,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CityIllustration extends StatelessWidget {
  const _CityIllustration();

  @override
  Widget build(BuildContext context) {
    return const Row(
      textDirection: TextDirection.ltr,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _Building(height: AppSizes.size58),
        SizedBox(width: AppSpacing.sm),
        _Building(height: AppSizes.departmentCardHeight),
        SizedBox(width: AppSpacing.sm),
        _Building(height: AppSizes.size64),
        SizedBox(width: AppSpacing.sm),
        _Building(height: AppSizes.size100),
        SizedBox(width: AppSpacing.sm),
        _Building(height: AppSizes.size76),
        SizedBox(width: AppSpacing.sm),
        _Building(height: AppSizes.size48),
      ],
    );
  }
}

class _Building extends StatelessWidget {
  const _Building({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.size31,
      height: height,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColors.legacyHeaderAccent,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sm),
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Window(),
          SizedBox(height: AppSpacing.gap9),
          _Window(),
        ],
      ),
    );
  }
}

class _Window extends StatelessWidget {
  const _Window();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: AppSpacing.sm,
      height: AppSpacing.sm,
      child: ColoredBox(color: AppColors.progressAccent),
    );
  }
}
