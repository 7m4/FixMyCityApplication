import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/status_chip.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/employee_reports_data.dart';

class ManagerReportCard extends StatelessWidget {
  const ManagerReportCard({super.key, required this.report, this.onTap});
  final SampleReport report;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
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
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    (report.trackingNumber ?? report.id),
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(color: AppColors.hint, fontSize: 12),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${report.location} · ${report.date}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(color: AppColors.text, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            StatusChip(status: report.status),
          ],
        ),
      ),
    );
  }
}
