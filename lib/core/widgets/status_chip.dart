// عنصر عرض قابل لإعادة الاستخدام ضمن التطبيق؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (color, background) = switch (status.trim()) {
      'تم الحل' => (AppColors.success, AppColors.successLight),
      'مرفوض' => (AppColors.error, AppColors.errorLight),
      'قيد التنفيذ' || 'قيد العمل' => (AppColors.primary, AppColors.primaryLight),
      _ => (AppColors.warning, AppColors.warningLight),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.between, vertical: AppSpacing.gap6),
      decoration: BoxDecoration(color: background,
        borderRadius: BorderRadius.circular(AppRadius.radius9)),
      child: Text(status, style: TextStyle(color: color, fontSize: AppFontSizes.caption,
        fontWeight: FontWeight.bold)),
    );
  }
}
