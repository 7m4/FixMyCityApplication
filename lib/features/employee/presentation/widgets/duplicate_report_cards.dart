// عنصر عرض قابل لإعادة الاستخدام ضمن مسؤول المؤسسة؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/status_chip.dart';
import 'package:fix_my_city_application/features/employee/data/employee_reports_data.dart';
class PrimaryDuplicateReportCard extends StatelessWidget {
  const PrimaryDuplicateReportCard({super.key, required this.primaryReport});
  final SampleReport primaryReport;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gap15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.radius17),
        border: Border.all(color: AppColors.primary, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusChip(status: primaryReport.status),
              const Text(
                'البلاغ الحالي',
                style: TextStyle(color: AppColors.hint, fontSize: AppFontSizes.micro),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.between),
          Text(
            primaryReport.title,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: AppFontSizes.body,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.gap7),
          Text(
            primaryReport.trackingNumber ?? primaryReport.id,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: AppFontSizes.caption,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.gap7),
          _infoRow(Icons.location_on_outlined, primaryReport.location),
          const SizedBox(height: AppSpacing.gap5),
          _infoRow(Icons.calendar_today_outlined, primaryReport.date),
        ],
      ),
    );
  }

}
class CandidateDuplicateReportCard extends StatelessWidget {
  const CandidateDuplicateReportCard({super.key, required this.report, required this.onReviewReport});
  final SampleReport report;
  final ValueChanged<SampleReport> onReviewReport;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.between),
      padding: const EdgeInsets.all(AppSpacing.gap15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.radius17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gap9, vertical: AppSpacing.gap5),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadius.radius9),
                ),
                child: Text(
                  report.duplicateDistance.isEmpty ? 'مرشح للتكرار' : 'يبعد ${report.duplicateDistance}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: AppFontSizes.tiny,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              StatusChip(status: report.status),
            ],
          ),
          const SizedBox(height: AppSpacing.between),
          Text(
            report.title,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: AppFontSizes.bodyCompact,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.gap6),
          Text(
            report.trackingNumber ?? report.id,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.right,
            style: const TextStyle(color: AppColors.hint, fontSize: AppFontSizes.micro),
          ),
          const SizedBox(height: AppSpacing.gap7),
          _infoRow(Icons.location_on_outlined, report.location),
          const SizedBox(height: AppSpacing.gap7),
          Text(
            report.duplicateSimilarity,
            textAlign: TextAlign.right,
            style: const TextStyle(color: AppColors.text, fontSize: AppFontSizes.micro),
          ),
          const SizedBox(height: AppSpacing.gap13),
          OutlinedButton.icon(
            onPressed: () => onReviewReport(report),
            icon: const Icon(Icons.arrow_back, size: AppSizes.size17),
            label: const Text('مراجعة البلاغ المحتمل تكراره'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.between),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.radius11),
              ),
            ),
          ),
        ],
      ),
    );
  }

}
  Widget _infoRow(IconData icon, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.right,
            style: const TextStyle(color: AppColors.text, fontSize: AppFontSizes.micro),
          ),
        ),
        const SizedBox(width: AppSpacing.gap6),
        Icon(icon, color: AppColors.hint, size: AppSizes.size15),
      ],
    );
  }

