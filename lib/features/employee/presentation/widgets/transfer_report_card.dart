import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_card.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/employee_reports_data.dart';

class TransferReportCard extends StatelessWidget {
  const TransferReportCard({super.key, required this.report});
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
          const Divider(height: 20),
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
              const SizedBox(width: 10),
              const Text(
                'القسم الحالي',
                style: TextStyle(color: AppColors.hint, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
