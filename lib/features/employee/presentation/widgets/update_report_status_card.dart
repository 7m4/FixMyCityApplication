import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/employee_reports_data.dart';

class StatusReportCard extends StatelessWidget {
  const StatusReportCard({super.key, required this.report});
  final SampleReport report;
  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            report.title,
            textAlign: TextAlign.start,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            report.trackingNumber ?? report.id,
            textDirection: TextDirection.ltr,
            style: const TextStyle(color: AppColors.hint, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text(
                'الحالة الحالية: ',
                style: TextStyle(color: AppColors.text, fontSize: 12),
              ),
              StatusChip(status: report.status),
            ],
          ),
        ],
      ),
    );
  }

}
