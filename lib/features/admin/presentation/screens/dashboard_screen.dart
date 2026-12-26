import 'package:fix_my_city_application/core/widgets/portal_header.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/admin_dashboard_summary.dart';

class DashboardScreen extends StatelessWidget {
  final int? total;
  final int? solved;
  final int? inProgress;
  final int? underReview;
  final int? newReports;
  final int? rejected;

  final List<Department> departments;

  final Map<int, int> departmentReports;
  final Map<int, int> departmentSolved;

  final VoidCallback? onAddDepartment;
  final VoidCallback? onAddType;
  final VoidCallback onOpenMap;
  final VoidCallback onOpenTypes;
  final VoidCallback onOpenDepartments;

  const DashboardScreen({
    super.key,
    required this.total,
    required this.solved,
    required this.departments,
    required this.onAddDepartment,
    required this.onAddType,
    required this.onOpenMap,
    required this.onOpenTypes,
    required this.onOpenDepartments,
    this.inProgress,
    this.underReview,
    this.newReports,
    this.rejected,
    this.departmentReports = const {},
    this.departmentSolved = const {},
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Column(
        children: [
          const PortalHeader(
            subtitle: 'بوابة المسؤول العام',
            icon: Icons.location_city,
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                const Text(
                  'لوحة المسؤول العام',
                  style: AppTextStyles.screenTitle,
                ),

                const Text(
                  'نظرة شاملة على البلاغات والأقسام',
                  style: AppTextStyles.subheading,
                ),

                const SizedBox(height: AppSpacing.md),

                AdminDashboardSummary(total: total, solved: solved),

                const SizedBox(height: AppSpacing.between),

                _buildActions(),

                const SizedBox(height: AppSpacing.md),

                _buildReportStatus(),

                const SizedBox(height: AppSpacing.md),

                _buildDepartments(),

                const SizedBox(height: AppSpacing.md),

                SizedBox(
                  height: AppSizes.size44,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primaryLight,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    onPressed: onOpenMap,
                    icon: const Icon(Icons.arrow_back, size: AppSizes.size16),
                    label: const Text(
                      'استعراض خريطة جميع البلاغات',
                      style: TextStyle(
                        fontSize: AppFontSizes.bodySmall,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                TextButton(
                  onPressed: onOpenTypes,
                  child: const Text('إدارة أنواع البلاغات'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: AppSizes.size44,
            child: FilledButton.icon(
              onPressed: onAddDepartment,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              icon: const Icon(Icons.add, size: AppSizes.size16),
              label: const Text(
                'إضافة قسم جديد',
                style: TextStyle(
                  fontSize: AppFontSizes.bodySmall,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: AppSpacing.gap10),

        Expanded(
          child: SizedBox(
            height: AppSizes.size44,
            child: OutlinedButton.icon(
              onPressed: onAddType,
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              icon: const Icon(Icons.add, size: AppSizes.size16),
              label: const Text(
                'إضافة نوع بلاغ',
                style: TextStyle(
                  fontSize: AppFontSizes.bodySmall,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportStatus() {
    return _DashboardCard(
      title: 'البلاغات حسب الحالة',
      subtitle: total == null ? 'جميع الأقسام' : '$total بلاغاً · جميع الأقسام',
      child: Column(
        children: [
          _ReportStatusRow(
            title: 'تم الحل',
            count: solved,
            total: total,
            color: AppColors.success,
          ),

          const SizedBox(height: AppSpacing.between),

          _ReportStatusRow(
            title: 'قيد التنفيذ',
            count: inProgress,
            total: total,
            color: AppColors.primary,
          ),

          const SizedBox(height: AppSpacing.between),

          _ReportStatusRow(
            title: 'قيد المراجعة',
            count: underReview,
            total: total,
            color: AppColors.warning,
          ),

          const SizedBox(height: AppSpacing.between),

          _ReportStatusRow(
            title: 'جديد',
            count: newReports,
            total: total,
            color: AppColors.reportInfo,
          ),

          const SizedBox(height: AppSpacing.between),

          _ReportStatusRow(
            title: 'مرفوض',
            count: rejected,
            total: total,
            color: AppColors.error,
          ),
        ],
      ),
    );
  }

  Widget _buildDepartments() {
    return _DashboardCard(
      title: 'الأقسام والمؤسسات',
      subtitle: '${departments.length} جهة معروضة',
      child: departments.isEmpty
          ? const Center(child: Text('لا توجد أقسام لعرضها'))
          : Column(
              children: [
                const _DepartmentRow(
                  name: 'القسم',
                  reports: 'البلاغات',
                  solved: 'تم الحل',
                  isHeader: true,
                ),

                for (final department in departments) ...[
                  const Divider(color: AppColors.border, height: AppSpacing.xs),

                  _DepartmentRow(
                    name: department.name,
                    reports:
                        departmentReports[department.id]?.toString() ?? '—',
                    solved: departmentSolved[department.id]?.toString() ?? '—',
                  ),
                ],

                TextButton(
                  onPressed: onOpenDepartments,
                  child: const Text('عرض جميع الأقسام'),
                ),
              ],
            ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _DashboardCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: AppFontSizes.subtitle,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),

          Text(
            subtitle,
            style: const TextStyle(
              fontSize: AppFontSizes.caption,
              color: AppColors.text,
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          child,
        ],
      ),
    );
  }
}

class _ReportStatusRow extends StatelessWidget {
  final String title;
  final int? count;
  final int? total;
  final Color color;

  const _ReportStatusRow({
    required this.title,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total == null || total! <= 0 || count == null
        ? 0.0
        : (count! / total!).clamp(0.0, 1.0).toDouble();

    return Row(
      children: [
        SizedBox(
          width: AppSizes.size100,
          child: Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: AppFontSizes.caption,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: AppSizes.size5,
              backgroundColor: AppColors.background,
              color: color,
            ),
          ),
        ),

        const SizedBox(width: AppSpacing.between),

        SizedBox(
          width: AppSizes.size28,
          child: Text(
            count?.toString() ?? '—',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: AppFontSizes.caption,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    );
  }
}

class _DepartmentRow extends StatelessWidget {
  final String name;
  final String reports;
  final String solved;
  final bool isHeader;

  const _DepartmentRow({
    required this.name,
    required this.reports,
    required this.solved,
    this.isHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: isHeader ? AppFontSizes.micro : AppFontSizes.caption,
      color: isHeader ? AppColors.text : AppColors.navy,
      fontWeight: isHeader ? FontWeight.normal : FontWeight.w600,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(name, style: style)),

          Expanded(
            child: Text(reports, textAlign: TextAlign.center, style: style),
          ),

          Expanded(
            child: Text(
              solved,
              textAlign: TextAlign.center,
              style: style.copyWith(
                color: isHeader ? AppColors.text : AppColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
