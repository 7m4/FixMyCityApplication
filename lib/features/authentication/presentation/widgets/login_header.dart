// عنصر عرض قابل لإعادة الاستخدام ضمن المصادقة؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Center(child: Container(
        width: AppSizes.size100, height: AppSizes.size100,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: const Icon(Icons.location_city, color: AppColors.white, size: AppSizes.size64),
      )),
      const SizedBox(height: AppSpacing.between),
      const Text('FixMyCity', style: TextStyle(
        color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: AppFontSizes.heading25,
      )),
      const SizedBox(height: AppSpacing.xl),
      Text('مرحباً بعودتك', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: AppSpacing.sm),
      const Text('أدخل بيانات الدخول للوصول إلى حسابك.',
        textAlign: TextAlign.center),
    ]);
  }
}
