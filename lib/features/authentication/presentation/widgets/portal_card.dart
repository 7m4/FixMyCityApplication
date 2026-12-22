// عنصر عرض قابل لإعادة الاستخدام ضمن المصادقة؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class PortalCard extends StatelessWidget {
  const PortalCard({super.key, required this.icon, required this.title,
    required this.subtitle, required this.selected, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: AppSizes.size126),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(children: [
          Container(width: AppSizes.defaultButtonHeight, height: AppSizes.defaultButtonHeight,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.radius15),
              color: AppColors.primaryLight),
            child: Icon(icon, color: AppColors.primary, size: AppSizes.size31)),
          const SizedBox(width: AppSpacing.gap14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(title, style: const TextStyle(color: AppColors.navy,
                fontWeight: FontWeight.bold, fontSize: AppFontSizes.body)),
              const SizedBox(height: AppSpacing.xs),
              Text(subtitle, style: const TextStyle(color: AppColors.text,
                fontSize: AppFontSizes.caption)),
            ])),
          Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: selected ? AppColors.primary : AppColors.hint),
        ]),
      ),
    );
}
