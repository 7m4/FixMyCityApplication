import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/employee_reports_data.dart';
import '../../logic/employee_report_queries.dart';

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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'البلاغات المسندة للقسم',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${reports.length}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  completed,
                  'منتهية',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryItem(
                  inProgress,
                  'قيد العمل',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryItem(
                  pending,
                  'بانتظار الموافقة',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryItem(rejected, 'مرفوض'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(int count, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
        ],
      ),
    );
  }

}
