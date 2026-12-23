// عنصر عرض قابل لإعادة الاستخدام ضمن مسؤول المؤسسة؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';
import 'package:fix_my_city_application/features/employee/data/employee_reports_data.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';

class TransferReportCard extends StatelessWidget {
  const TransferReportCard({super.key, required this.report});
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
          const Divider(height: AppSizes.size20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  report.department,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gap10),
              const Text(
                'القسم الحالي',
                style: TextStyle(color: AppColors.hint, fontSize: AppFontSizes.caption),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
