import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/employee_reports_data.dart';
class PrimaryDuplicateReportCard extends StatelessWidget {
  const PrimaryDuplicateReportCard({super.key, required this.primaryReport});
  final SampleReport primaryReport;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(17),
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
                style: TextStyle(color: AppColors.hint, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            primaryReport.title,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            primaryReport.trackingNumber ?? primaryReport.id,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          _infoRow(Icons.location_on_outlined, primaryReport.location),
          const SizedBox(height: 5),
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
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  report.duplicateDistance.isEmpty ? 'مرشح للتكرار' : 'يبعد ${report.duplicateDistance}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              StatusChip(status: report.status),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            report.title,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            report.trackingNumber ?? report.id,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.right,
            style: const TextStyle(color: AppColors.hint, fontSize: 11),
          ),
          const SizedBox(height: 7),
          _infoRow(Icons.location_on_outlined, report.location),
          const SizedBox(height: 7),
          Text(
            report.duplicateSimilarity,
            textAlign: TextAlign.right,
            style: const TextStyle(color: AppColors.text, fontSize: 11),
          ),
          const SizedBox(height: 13),
          OutlinedButton.icon(
            onPressed: () => onReviewReport(report),
            icon: const Icon(Icons.arrow_back, size: 17),
            label: const Text('مراجعة البلاغ المحتمل تكراره'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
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
            style: const TextStyle(color: AppColors.text, fontSize: 11),
          ),
        ),
        const SizedBox(width: 6),
        Icon(icon, color: AppColors.hint, size: 15),
      ],
    );
  }

