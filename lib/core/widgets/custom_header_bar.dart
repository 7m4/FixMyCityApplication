// عنصر عرض قابل لإعادة الاستخدام ضمن التطبيق؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class CustomAuthHeader extends StatelessWidget {
  final VoidCallback? onBackPressed;
  final bool showBackButton;

  const CustomAuthHeader({
    super.key,
    this.onBackPressed,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // اسم التطبيق على اليمين (في وضع RTL)
        const Text(
          'FixMyCity',
          style: TextStyle(
            fontSize: AppFontSizes.titleLarge,
            fontWeight: FontWeight.bold,
            color: AppColors.legacyHeaderAccent,
          ),
        ),

        // زر الرجوع على اليسار
        if (showBackButton)
          TextButton(
            onPressed: onBackPressed ?? () => Navigator.maybePop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'رجوع',
              style: TextStyle(
                color: AppColors.legacyHeaderText,
                fontSize: AppFontSizes.body,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        else
          const SizedBox.shrink(),
      ],
    );
  }
}
