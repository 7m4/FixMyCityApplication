// عرض مواقع البلاغات الفعلية للمؤسسة مع التصفية حسب الحالة.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';
import 'package:fix_my_city_application/features/employee/data/sample_report.dart';
import 'package:fix_my_city_application/features/employee/presentation/widgets/department_map_canvas.dart';

class DepartmentReportsMapScreen extends StatefulWidget {
  const DepartmentReportsMapScreen({
    super.key,
    required this.reports,
    required this.onReportTap,
    this.hasMore = false,
    this.onLoadMore,
  });

  final List<SampleReport> reports;
  final ValueChanged<SampleReport> onReportTap;
  final bool hasMore;
  final VoidCallback? onLoadMore;

  @override
  State<DepartmentReportsMapScreen> createState() =>
      _DepartmentReportsMapScreenState();
}

class _DepartmentReportsMapScreenState
    extends State<DepartmentReportsMapScreen> {
  String _statusFilter = 'الكل';
  String? _selectedReportId;

  static const _statuses = [
    'الكل',
    'بانتظار الموافقة',
    'جديد',
    'قيد العمل',
    'تم الحل',
    'مرفوض',
  ];

  List<SampleReport> get _visibleReports => widget.reports.where((report) {
    final matchesStatus =
        _statusFilter == 'الكل' || report.status == _statusFilter;
    return matchesStatus &&
        report.latitude != null &&
        report.longitude != null &&
        report.latitude!.isFinite &&
        report.longitude!.isFinite &&
        report.latitude!.abs() <= 90 &&
        report.longitude!.abs() <= 180;
  }).toList();

  SampleReport? get _selectedReport {
    final visible = _visibleReports;
    if (visible.isEmpty) return null;
    for (final report in visible) {
      if (report.id == _selectedReportId) return report;
    }
    return visible.first;
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'تم الحل':
        return AppColors.success;
      case 'بانتظار الموافقة':
        return AppColors.warning;
      case 'مرفوض':
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleReports;
    final selected = _selectedReport;
    final locatedCount = widget.reports
        .where((r) => r.latitude != null && r.longitude != null)
        .length;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const PortalHeader(subtitle: 'بوابة مدير القسم'),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.page,
            AppSpacing.md,
            AppSpacing.gap18,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'خريطة بلاغات القسم',
                textAlign: TextAlign.right,
                style: AppTextStyles.screenTitle,
              ),
              const SizedBox(height: AppSpacing.gap5),
              const Text(
                'تعرض الخريطة مواقع البلاغات التي أرسلها الخادم بإحداثيات فعلية.',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: AppFontSizes.hint,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.gap7,
                runSpacing: AppSpacing.gap7,
                children: [
                  for (final status in _statuses)
                    ChoiceChip(
                      label: Text(status),
                      selected: _statusFilter == status,
                      onSelected: (_) => setState(() {
                        _statusFilter = status;
                        _selectedReportId = null;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.gap14),
              DepartmentMapCanvas(
                visible: visible,
                selectedReportId: selected?.id,
                onSelect: (id) => setState(() => _selectedReportId = id),
              ),
              const SizedBox(height: AppSpacing.between),
              Text(
                'المواقع الظاهرة: ${visible.length} من ${widget.reports.length} بلاغاً محمّلاً',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.hint,
                  fontSize: AppFontSizes.micro,
                ),
              ),
              if (locatedCount < widget.reports.length)
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    'بعض البلاغات لا تحتوي على إحداثيات صالحة، لذلك لم تظهر على الخريطة.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.hint,
                      fontSize: AppFontSizes.micro,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.gap14),
              if (selected == null)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.radius18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Text(
                    'لا توجد بلاغات ذات إحداثيات تطابق عامل التصفية.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.text),
                  ),
                )
              else
                _selectedReportCard(selected),
              if (widget.hasMore && widget.onLoadMore != null) ...[
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: widget.onLoadMore,
                  icon: const Icon(Icons.expand_more),
                  label: const Text('تحميل المزيد من البلاغات'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _selectedReportCard(SampleReport report) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gap15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.radius18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            report.title,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: AppFontSizes.bodyLarge,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.gap7),
          Text(
            '${report.trackingNumber ?? report.id} · ${report.latitude}, ${report.longitude}',
            textAlign: TextAlign.right,
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: AppFontSizes.micro,
            ),
          ),
          const SizedBox(height: AppSpacing.gap10),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.between,
                vertical: AppSpacing.gap6,
              ),
              decoration: BoxDecoration(
                color: _statusColor(report.status).withValues(alpha: .10),
                borderRadius: BorderRadius.circular(AppRadius.radius9),
              ),
              child: Text(
                report.status,
                style: TextStyle(
                  color: _statusColor(report.status),
                  fontSize: AppFontSizes.micro,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.gap10),
          FilledButton(
            onPressed: () => widget.onReportTap(report),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            child: const Text('عرض تفاصيل البلاغ'),
          ),
        ],
      ),
    );
  }
}
