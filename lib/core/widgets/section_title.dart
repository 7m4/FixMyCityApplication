// عنصر عرض قابل لإعادة الاستخدام ضمن التطبيق؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  const SectionTitle({super.key, required this.title, this.subtitle});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: AppFontSizes.titleLarge,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: AppSpacing.gap6),
        Text(
          subtitle!,
          style: const TextStyle(
            fontSize: AppFontSizes.hint,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    ],
  );
}
