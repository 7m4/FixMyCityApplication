import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';

Widget reportSectionCard({required Widget child}) {
  return AppCard(
    radius: AppRadius.radius18,
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

Widget reportSectionTitle(String title) {
  return Align(
    alignment: Alignment.centerRight,
    child: Text(
      title,
      textAlign: TextAlign.right,
      style: const TextStyle(
        color: AppColors.navy,
        fontSize: AppFontSizes.bodyLarge,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

Widget reportDetailRow(String label, String value) {
  return Row(
    textDirection: TextDirection.rtl,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        textAlign: TextAlign.right,
        style: const TextStyle(color: AppColors.hint),
      ),

      const SizedBox(width: AppSpacing.between),

      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.left,
          style: const TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}
