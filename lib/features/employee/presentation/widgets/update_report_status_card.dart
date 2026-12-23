// عنصر عرض قابل لإعادة الاستخدام ضمن مسؤول المؤسسة؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';
import 'package:fix_my_city_application/core/widgets/status_chip.dart';
import 'package:fix_my_city_application/features/employee/data/employee_reports_data.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';

class StatusReportCard extends StatelessWidget {
  const StatusReportCard({super.key, required this.report});
  final SampleReport report;
  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadius.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            report.title,
            textAlign: TextAlign.start,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: AppFontSizes.body,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.gap6),
          Text(
            report.trackingNumber ?? report.id,
            textDirection: TextDirection.ltr,
            style: const TextStyle(color: AppColors.hint, fontSize: AppFontSizes.caption),
          ),
          const SizedBox(height: AppSpacing.between),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text(
                'الحالة الحالية: ',
                style: TextStyle(color: AppColors.text, fontSize: AppFontSizes.caption),
              ),
              StatusChip(status: report.status),
            ],
          ),
        ],
      ),
    );
  }

}
