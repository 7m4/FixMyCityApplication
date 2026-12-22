// مصدر مركزي لاسم الخط وأحجامه وأنماط النص المتكررة.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // يجب أن يتطابق اسم الخط مع Font family في pubspec.yaml.
  static const String fontFamily = 'Cairo';

  // عنوان الشاشة بالحجم المستخدم فعلياً (24)، دون تغيير heading القديم (26).
  static const screenTitle = TextStyle(
    fontSize: AppFontSizes.heading,
    fontWeight: FontWeight.bold,
    color: AppColors.navy,
  );

  // أنواع النص في نموذج البلاغ (خط Cairo كما في ملف Figma).
  static const reportHeader = TextStyle(
    fontSize: AppFontSizes.title21, fontWeight: FontWeight.bold,
    color: AppColors.navy,
  );
  static const reportHeading = TextStyle(
    fontSize: AppFontSizes.title, fontWeight: FontWeight.bold,
    color: AppColors.navy,
  );
  static const reportStep = TextStyle(
    fontSize: AppFontSizes.micro, fontWeight: FontWeight.w500,
    color: AppColors.primary,
  );
  static const reportBody = TextStyle(
    fontSize: AppFontSizes.hint, color: AppColors.text,
  );
  static const reportLabel = TextStyle(
    fontSize: AppFontSizes.micro, fontWeight: FontWeight.w500,
    color: AppColors.text,
  );
  static const reportValue = TextStyle(
    fontSize: AppFontSizes.hint, fontWeight: FontWeight.w600,
    color: AppColors.navy,
  );
  static const reportButton = TextStyle(
    fontSize: AppFontSizes.bodyCompact, fontWeight: FontWeight.bold,
  );
  static const TextStyle appBarLogo = TextStyle(
    fontSize: AppFontSizes.titleLarge,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
  );

  static const TextStyle heading = TextStyle(
    fontSize: AppFontSizes.headingLarge,
    fontWeight: FontWeight.bold,
    fontFamily: fontFamily,
    color: AppColors.textPrimary,
  );

  static const TextStyle subheading = TextStyle(
    fontSize: AppFontSizes.bodySmall,
    color: AppColors.textSecondary,
  );

  static const TextStyle stepIndicatorText = TextStyle(
    fontSize: AppFontSizes.hint,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
  );

  static const TextStyle fieldLabel = TextStyle(
    fontSize: AppFontSizes.bodySmall,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle fieldHint = TextStyle(
    fontSize: AppFontSizes.bodySmall,
    color: AppColors.textHint,
  );

  static const TextStyle primaryButton = TextStyle(
    fontSize: AppFontSizes.subtitle,
    fontWeight: FontWeight.bold,
    color: AppColors.white,
  );
}

/// أحجام الخطوط المستخدمة في أنماط النصوص أو الحالات الخاصة.
class AppFontSizes {
  AppFontSizes._();

  static const double tiny = 10;
  static const double micro = 11;
  static const double caption = 12;
  static const double hint = 13;
  static const double bodySmall = 14;
  static const double bodyCompact = 15;
  static const double body = 16;
  static const double bodyLarge = 17;
  static const double subtitle = 18;
  static const double subtitleLarge = 19;
  static const double title = 20;
  static const double title21 = 21;
  static const double titleLarge = 22;
  static const double heading23 = 23;
  static const double heading = 24;
  static const double heading25 = 25;
  static const double headingLarge = 26;
  static const double display = 38;
  static const double displayLarge = 42;
}
