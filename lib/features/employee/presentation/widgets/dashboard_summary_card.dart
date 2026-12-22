// عنصر عرض قابل لإعادة الاستخدام ضمن مسؤول المؤسسة؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/features/employee/data/employee_reports_data.dart';
import 'package:fix_my_city_application/features/employee/logic/employee_report_queries.dart';

class DashboardSummaryCard extends StatelessWidget {
  const DashboardSummaryCard({super.key, required this.reports});
  final List<SampleReport> reports;
  @override
  Widget build(BuildContext context) {
    final completed = EmployeeReportQueries.count(reports, 'تم الحل');
    final inProgress = EmployeeReportQueries.count(reports, 'قيد العمل');
    final pending = EmployeeReportQueries.count(reports, 'بانتظار الموافقة');
    final rejected = EmployeeReportQueries.count(reports, 'مرفوض');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.radius22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'البلاغات المعروضة',
            style: TextStyle(
              color: AppColors.white,
              fontSize: AppFontSizes.body,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${reports.length}',
            style: TextStyle(
              color: AppColors.white,
              fontSize: AppFontSizes.display,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.between),
          Row(
            children: [
              Expanded(child: _buildSummaryItem(completed, 'منتهية')),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _buildSummaryItem(inProgress, 'قيد العمل')),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _buildSummaryItem(pending, 'بانتظار الموافقة')),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _buildSummaryItem(rejected, 'مرفوض')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(int count, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap10, horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: AppFontSizes.titleLarge,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.white, fontSize: AppFontSizes.tiny),
          ),
        ],
      ),
    );
  }
}
