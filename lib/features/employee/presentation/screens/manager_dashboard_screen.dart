// ملخص عمل المؤسسة وإحصاءات البلاغات.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';
import 'package:fix_my_city_application/repositories/auth_repository.dart';
import 'package:fix_my_city_application/features/employee/data/sample_report.dart';
import 'package:fix_my_city_application/features/reports/data/models/report_statistics.dart';
import 'package:fix_my_city_application/features/employee/presentation/widgets/dashboard_summary_card.dart';
import 'package:fix_my_city_application/features/employee/presentation/widgets/manager_report_card.dart';

class ManagerDashboardScreen extends StatelessWidget {
  const ManagerDashboardScreen({
    super.key,
    required this.reports,
    this.onReportTap,
    required this.selectedStatus,
    required this.onStatusSelected,
    required this.issueTypes,
    required this.selectedIssues,
    required this.onIssuesSelected,
    this.onRefresh,
    required this.statistics,
  });

  final List<SampleReport> reports;
  final ValueChanged<SampleReport>? onReportTap;

  final int? selectedStatus;
  final ValueChanged<int?> onStatusSelected;

  final Map<int, String> issueTypes;
  final Set<int> selectedIssues;
  final ValueChanged<Set<int>> onIssuesSelected;

  final VoidCallback? onRefresh;
  final Future<ReportStatistics> statistics;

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
    return CustomScrollView(
      slivers: [
        // ترويسة الشاشة
        SliverToBoxAdapter(child: _buildHeader()),

        // الترحيب والإحصائيات والفلاتر
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.page,
            AppSpacing.md,
            AppSpacing.none,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcome(),

                const SizedBox(height: AppSpacing.gap18),

                FutureBuilder<ReportStatistics>(
                  future: statistics,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            children: [
                              const Text('تعذر تحميل إحصائيات المؤسسة.'),
                              TextButton(
                                onPressed: onRefresh,
                                child: const Text('إعادة المحاولة'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return DashboardSummaryCard(statistics: snapshot.data!);
                  },
                ),

                const SizedBox(height: AppSpacing.gap22),

                _buildReportsTitle(),

                const SizedBox(height: AppSpacing.between),

                const Text(
                  'نوع المشكلة',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: AppFontSizes.caption,
                  ),
                ),

                const SizedBox(height: AppSpacing.sm),

                _buildIssueFilters(),

                const SizedBox(height: AppSpacing.between),

                const Text(
                  'حالة البلاغ',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: AppFontSizes.caption,
                  ),
                ),

                const SizedBox(height: AppSpacing.sm),

                _buildStatusFilters(),

                const SizedBox(height: AppSpacing.gap14),

                _buildReportsCount(),

                const SizedBox(height: AppSpacing.between),
              ],
            ),
          ),
        ),

        // عدم وجود بلاغات
        if (reports.isEmpty)
          const SliverToBoxAdapter(
            child: Center(child: Text('لا توجد بلاغات مطابقة')),
          ),

        // إنشاء بطاقات البلاغات حسب الحاجة
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final report = reports[index];

              return ManagerReportCard(
                key: ValueKey(report.id),
                report: report,
                onTap: () => onReportTap?.call(report),
              );
            }, childCount: reports.length),
          ),
        ),

        const SliverToBoxAdapter(
          child: SizedBox(height: AppSpacing.md + AppSpacing.md),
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
        const Text(
          'ملخص البلاغات المعروضة',
          style: TextStyle(color: AppColors.text, fontSize: AppFontSizes.hint),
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
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh, color: AppColors.navy),
          tooltip: 'تحديث البلاغات',
        ),
      ],
    );
  }

  // اختيار أكثر من نوع مشكلة في الوقت نفسه.
  // المجموعة الفارغة تعني جلب جميع الأنواع.
  Widget _buildIssueFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _issueChip(
            label: 'جميع الأنواع',
            selected: selectedIssues.isEmpty,
            onSelected: (_) {
              if (selectedIssues.isNotEmpty) {
                onIssuesSelected(<int>{});
              }
            },
          ),
          for (final issue in issueTypes.entries)
            _issueChip(
              label: issue.value,
              selected: selectedIssues.contains(issue.key),
              onSelected: (selected) {
                final updated = {...selectedIssues};

                if (selected) {
                  updated.add(issue.key);
                } else {
                  updated.remove(issue.key);
                }

                onIssuesSelected(updated);
              },
            ),
        ],
      ),
    );
  }

  Widget _issueChip({
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.gap7),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: onSelected,
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.white,
        showCheckmark: false,
        labelStyle: _filterLabelStyle(selected),
        shape: _filterShape(selected),
      ),
    );
  }

  // اختيار حالة واحدة فقط.
  Widget _buildStatusFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((filter) {
          final selected = selectedStatus == filter.$1;

          return Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.gap7),
            child: ChoiceChip(
              label: Text(filter.$2),
              selected: selected,
              onSelected: (_) {
                if (!selected) {
                  onStatusSelected(filter.$1);
                }
              },
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.white,
              showCheckmark: false,
              labelStyle: _filterLabelStyle(selected),
              shape: _filterShape(selected),
            ),
          );
        }).toList(),
      ),
    );
  }

  // مظهر موحد لفلتر الأنواع وفلتر الحالات.
  TextStyle _filterLabelStyle(bool selected) {
    return TextStyle(
      color: selected ? AppColors.white : AppColors.text,
      fontSize: AppFontSizes.micro,
      fontWeight: FontWeight.w600,
    );
  }

  StadiumBorder _filterShape(bool selected) {
    return StadiumBorder(
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
    );
  }

  Widget _buildReportsCount() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '${reports.length} بلاغاً',
          style: const TextStyle(
            color: AppColors.hint,
            fontSize: AppFontSizes.caption,
          ),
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
