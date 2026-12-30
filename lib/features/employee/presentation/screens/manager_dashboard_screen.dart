// ملخص عمل المؤسسة وإحصاءات البلاغات.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';
import 'package:fix_my_city_application/core/widgets/app_choice_chip.dart';
import 'package:fix_my_city_application/core/repositories/auth_repository.dart';
import 'package:fix_my_city_application/core/models/employee_report.dart';
import 'package:fix_my_city_application/features/employee/presentation/widgets/dashboard_summary_card.dart';
import 'package:fix_my_city_application/features/employee/presentation/widgets/manager_report_card.dart';

class ManagerDashboardScreen extends StatefulWidget {
  const ManagerDashboardScreen({
    super.key,
    required this.reports,
    this.onReportTap,
    required this.selectedStatus,
    required this.onStatusSelected,
    this.issueTypes = const {},
    this.selectedIssue,
    this.onIssueSelected,
    this.onRefresh,
  });

  final List<EmployeeReport> reports;
  final ValueChanged<EmployeeReport>? onReportTap;
  final int? selectedStatus;
  final ValueChanged<int?> onStatusSelected;
  final Map<int, String> issueTypes;
  final int? selectedIssue;
  final ValueChanged<int?>? onIssueSelected;
  final VoidCallback? onRefresh;

  @override
  State<ManagerDashboardScreen> createState() => _ManagerDashboardScreenState();
}

class _ManagerDashboardScreenState extends State<ManagerDashboardScreen> {
  static const _filters = <(int?, String)>[
    (null, 'الكل'),
    (0, 'بانتظار الموافقة'),
    (1, 'جديد'),
    (3, 'قيد العمل'),
    (4, 'المنتهية'),
    (5, 'مرفوض'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildHeader(),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.page, AppSpacing.md, AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcome(),
              const SizedBox(height: AppSpacing.gap18),
              DashboardSummaryCard(reports: widget.reports),
              const SizedBox(height: AppSpacing.gap22),
              _buildReportsTitle(),
              const SizedBox(height: AppSpacing.between),
              const Text('نوع المشكلة', style: TextStyle(color: AppColors.text, fontSize: AppFontSizes.caption)),
              const SizedBox(height: AppSpacing.sm),
              _buildIssueFilters(),
              const SizedBox(height: AppSpacing.between),
              const Text('حالة البلاغ', style: TextStyle(color: AppColors.text, fontSize: AppFontSizes.caption)),
              const SizedBox(height: AppSpacing.sm),
              _buildFilters(),
              const SizedBox(height: AppSpacing.gap14),
              _buildReportsCount(),
              const SizedBox(height: AppSpacing.between),
              if (widget.reports.isEmpty) const Center(child: Text('لا توجد بلاغات مطابقة')),
              ...widget.reports.map(
                (report) => ManagerReportCard(
                  report: report,
                  onTap: () => widget.onReportTap?.call(report),
                ),
              ),
              const SizedBox(height: AppSpacing.between),
              const SizedBox(height: AppSpacing.md),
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
          'مرحباً، ${AuthSession.instance.firstName}',
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: AppFontSizes.heading23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'ملخص البلاغات المعروضة',
          style: const TextStyle(color: AppColors.text, fontSize: AppFontSizes.hint),
        ),
      ],
    );
  }

  Widget _buildReportsTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'قائمة البلاغات',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: AppFontSizes.title,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          onPressed: widget.onRefresh,
          icon: const Icon(Icons.refresh, color: AppColors.navy),
          tooltip: 'تحديث البلاغات',
        ),
      ],
    );
  }

  Widget _buildIssueFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _issueChip('جميع الأنواع', widget.selectedIssue == null, () => widget.onIssueSelected?.call(null)),
          for (final issue in widget.issueTypes.entries)
            _issueChip(issue.value, widget.selectedIssue == issue.key,
                () => widget.onIssueSelected?.call(issue.key)),
        ],
      ),
    );
  }

  Widget _issueChip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.gap7),
      child: AppChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.white,
        showCheckmark: false,
        labelStyle: TextStyle(
          color: selected ? AppColors.white : AppColors.text,
          fontSize: AppFontSizes.micro,
          fontWeight: FontWeight.w600,
        ),
        shape: StadiumBorder(
          side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((filter) {
          final selected = widget.selectedStatus == filter.$1;
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 7),
            child: AppChoiceChip(
              label: Text(filter.$2),
              selected: selected,
              onSelected: (_) {
                if (!selected) widget.onStatusSelected(filter.$1);
              },
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.white,
              labelStyle: TextStyle(
                color: selected ? AppColors.white : AppColors.text,
                fontSize: AppFontSizes.micro,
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
          '${widget.reports.length} بلاغاً',
          style: const TextStyle(color: AppColors.hint, fontSize: AppFontSizes.caption),
        ),
        const Text(
          'الأحدث أولاً',
          style: TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.bold,
            fontSize: AppFontSizes.hint,
          ),
        ),
      ],
    );
  }
}
