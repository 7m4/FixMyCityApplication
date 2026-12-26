// ملخص إحصائيات البلاغات الحقيقية للمؤسسة.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/features/reports/data/models/report_statistics.dart';

class DashboardSummaryCard extends StatelessWidget {
  const DashboardSummaryCard({super.key, required this.statistics});
  final ReportStatistics statistics;

  @override
  Widget build(BuildContext context) {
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
            'إجمالي بلاغات المؤسسة',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${statistics.totalReports}',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.between),
          Row(
            children: [
              Expanded(child: _item(statistics.underReview, 'قيد المراجعة')),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: _item(statistics.newReports, 'جديد')),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: _item(statistics.inProgress, 'قيد التنفيذ')),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: _item(statistics.resolved, 'تم الحل')),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: _item(statistics.rejected, 'مرفوض')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _item(int count, String label) => Container(
    padding: const EdgeInsets.symmetric(
      vertical: AppSpacing.gap10,
      horizontal: AppSpacing.xs,
    ),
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
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.white, fontSize: 9),
        ),
      ],
    ),
  );
}
