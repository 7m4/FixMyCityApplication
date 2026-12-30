import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/repositories/organization_report_repository.dart';
import 'package:fix_my_city_application/features/reports/presentation/screens/report_details_screen.dart'
    as emp;
import 'package:material_ui/material_ui.dart';

class NotificationRow extends StatelessWidget {
  final dynamic item;
  final bool organizationMode;
  final VoidCallback? onMarkRead;
  const NotificationRow({
    super.key,
    this.item,
    required this.organizationMode,
    this.onMarkRead,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Stack(
          alignment: .center,
          children: [
            CircleAvatar(backgroundColor: AppColors.primaryLight),
            Icon(
              item['isRead'] == true ? Icons.check : Icons.notifications,
              color: AppColors.primary,
            ),
          ],
        ),
        title: Text(
          item['title']?.toString() ?? '',
          style: AppTextStyles.reportValue,
        ),
        trailing: item['isRead'] == true
            ? const Icon(Icons.done, color: AppColors.success)
            : IconButton(
                tooltip: 'تمييز كمقروء',
                onPressed: onMarkRead,
                icon: const Icon(Icons.mark_email_read_outlined),
              ),
        onTap: _hasReportId(item)
            ? () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => emp.ReportDetailsScreen(
                    report: {'id': item['reportId']},
                    loadDetails: organizationMode
                        ? const OrganizationReportRepository().details
                        : null,
                    loadHistory: organizationMode
                        ? const OrganizationReportRepository().history
                        : null,
                  ),
                ),
              )
            : null,

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: AppSpacing.gap3),

            Text(
              item['message']?.toString() ?? '',
              style: AppTextStyles.reportBody,
            ),
            SizedBox(height: AppSpacing.gap3),

            Text(
              item['createdAt']?.toString() ?? '',
              style: AppTextStyles.reportLabel,
            ),
            SizedBox(height: AppSpacing.gap7),
          ],
        ),
      ),
    );
  }
}

bool _hasReportId(Map<String, dynamic> item) {
  final id = item['reportId'];
  return id is String && id.isNotEmpty;
}
