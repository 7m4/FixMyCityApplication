import 'package:flutter/material.dart';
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
                    report.id,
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
            _buildStatusChip(report.status),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    final Color background;
    final Color foreground;

    switch (status) {
      case 'بانتظار الموافقة':
        background = const Color(0xFFF8F0E2);
        foreground = AppColors.warning;
        break;
      case 'قيد العمل':
        background = AppColors.primaryLight;
        foreground = AppColors.primary;
        break;
      case 'مرفوض':
        background = const Color(0xFFFCEDEC);
        foreground = AppColors.error;
        break;
      case 'تم الحل':
        background = const Color(0xFFEAF3EE);
        foreground = AppColors.success;
        break;
      default:
        background = AppColors.primaryLight;
        foreground = AppColors.primary;
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: 115),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
