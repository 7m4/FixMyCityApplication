// عنصر عرض قابل لإعادة الاستخدام ضمن التطبيق؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class PortalHeader extends StatelessWidget {
  const PortalHeader({super.key, required this.subtitle, this.icon});
  final String subtitle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.primary,
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.page,
        vertical: AppSpacing.gap18,
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: AppColors.surface, size: AppSizes.size27),
            const SizedBox(width: AppSpacing.gap10),
          ],
          const Text(
            'FixMyCity',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: AppColors.surface,
              fontSize: AppFontSizes.title21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: AppSpacing.between),
          Expanded(
            child: Text(
              subtitle,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppColors.surface,
                fontSize: AppFontSizes.hint,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
