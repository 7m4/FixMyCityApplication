import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/portal_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/employee_reports_data.dart';
import '../../logic/employee_report_queries.dart';
import '../widgets/dashboard_summary_card.dart';
import '../widgets/manager_report_card.dart';

class DashboardSampleData {
  DashboardSampleData._();

  static const employeeName = 'أحمد';
  static const departmentName = 'مديرية الأشغال العامة';
}

class ManagerDashboardScreen extends StatefulWidget {
  const ManagerDashboardScreen({
    super.key,
    required this.reports,
    this.onReportTap,
  });

  final List<SampleReport> reports;
  final ValueChanged<SampleReport>? onReportTap;

  @override
  State<ManagerDashboardScreen> createState() =>
      _ManagerDashboardScreenState();
}

class _ManagerDashboardScreenState extends State<ManagerDashboardScreen> {
  String _selectedFilter = 'الكل';

  static const _filters = [
    'الكل',
    'بانتظار الموافقة',
    'قيد العمل',
    'المنتهية',
    'مرفوض',
  ];

  List<SampleReport> get _filteredReports =>
      EmployeeReportQueries.filter(widget.reports, _selectedFilter);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildHeader(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcome(),
              const SizedBox(height: 18),
              DashboardSummaryCard(reports: widget.reports),
              const SizedBox(height: 22),
              _buildReportsTitle(),
              const SizedBox(height: 12),
              _buildFilters(),
              const SizedBox(height: 14),
              _buildReportsCount(),
              const SizedBox(height: 12),
              ..._filteredReports.map((report) => ManagerReportCard(report: report,
                onTap: () => widget.onReportTap?.call(report))),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'نموذج تجريبي · بيانات افتراضية',
                  style: TextStyle(
                    color: AppColors.hint,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() => const PortalHeader(subtitle: 'بوابة مدير القسم');

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'مرحباً، ${DashboardSampleData.employeeName}',
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${DashboardSampleData.departmentName} · ملخص بلاغات القسم',
          style: const TextStyle(color: AppColors.text, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildReportsTitle() {
    return const Align(
      alignment: Alignment.centerRight,
      child: Text(
        'قائمة البلاغات',
        style: TextStyle(
          color: AppColors.navy,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((filter) {
          final selected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 7),
            child: ChoiceChip(
              label: Text(filter),
              selected: selected,
              onSelected: (_) => setState(() => _selectedFilter = filter),
              selectedColor: AppColors.primary,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: selected ? Colors.white : AppColors.text,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              shape: StadiumBorder(
                side: BorderSide(
                  color: selected ? AppColors.primary : AppColors.border,
                ),
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildReportsCount() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '${_filteredReports.length} بلاغاً',
          style: const TextStyle(color: AppColors.hint, fontSize: 12),
        ),
        const Text(
          'الأحدث أولاً',
          style: TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

}
