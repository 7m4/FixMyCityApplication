// عنصر عرض قابل لإعادة الاستخدام ضمن مسؤول المؤسسة؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/status_chip.dart';
import 'package:fix_my_city_application/features/employee/data/employee_reports_data.dart';

class ManagerReportCard extends StatelessWidget {
  const ManagerReportCard({super.key, required this.report, this.onTap});
  final SampleReport report;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.radius18),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.between),
        padding: const EdgeInsets.all(AppSpacing.gap14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.radius18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    report.title,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: AppFontSizes.bodyCompact,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gap7),
                  Text(
                    (report.trackingNumber ?? report.id),
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(color: AppColors.hint, fontSize: AppFontSizes.caption),
                  ),
                  const SizedBox(height: AppSpacing.gap5),
                  Text(
                    '${report.location} · ${report.date}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(color: AppColors.text, fontSize: AppFontSizes.micro),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.gap10),
            StatusChip(status: report.status),
          ],
        ),
      ),
    );
  }
}
