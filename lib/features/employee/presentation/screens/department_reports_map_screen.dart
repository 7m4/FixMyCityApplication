// خريطة البلاغات الفعلية للمؤسسة؛ لا تستخدم مواقع أو بيانات تجريبية.
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/models/employee_report.dart';
import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';
import 'package:fix_my_city_application/core/widgets/app_choice_chip.dart';
import 'package:fix_my_city_application/features/employee/logic/employee_report_queries.dart';

class DepartmentReportsMapScreen extends StatefulWidget {
  const DepartmentReportsMapScreen({
    super.key,
    required this.reports,
    required this.onReportTap,
  });

  final List<EmployeeReport> reports;
  final ValueChanged<EmployeeReport> onReportTap;

  @override
  State<DepartmentReportsMapScreen> createState() =>
      _DepartmentReportsMapScreenState();
}

class _DepartmentReportsMapScreenState extends State<DepartmentReportsMapScreen> {
  String _statusFilter = 'الكل';
  String? _selectedReportId;

  List<EmployeeReport> get _locatedReports =>
      widget.reports.where(_hasValidLocation).toList();

  List<EmployeeReport> get _visibleReports => _locatedReports.where((report) {
    return _statusFilter == 'الكل' || report.status == _statusFilter;
  }).toList();

  EmployeeReport? get _selectedReport {
    for (final report in _visibleReports) {
      if (report.id == _selectedReportId) return report;
    }
    return _visibleReports.isEmpty ? null : _visibleReports.first;
  }

  @override
  void initState() {
    super.initState();
    _selectFirstReport();
  }

  @override
  void didUpdateWidget(covariant DepartmentReportsMapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.reports.any((report) => report.id == _selectedReportId)) {
      _selectFirstReport();
    }
  }

  void _selectFirstReport() {
    _selectedReportId = _locatedReports.isEmpty ? null : _locatedReports.first.id;
  }

  bool _hasValidLocation(EmployeeReport report) {
    final latitude = report.latitude;
    final longitude = report.longitude;
    return latitude != null &&
        longitude != null &&
        latitude.isFinite &&
        longitude.isFinite &&
        latitude.abs() <= 90 &&
        longitude.abs() <= 180;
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

    return Column(
      children: [
        const PortalHeader(subtitle: 'بوابة مدير القسم'),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.page,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('خريطة بلاغات المؤسسة', style: AppTextStyles.screenTitle),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'المواقع المعروضة: ${_locatedReports.length} من ${widget.reports.length}',
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: AppFontSizes.hint,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _buildStatusFilters(),
              const SizedBox(height: AppSpacing.md),
              _buildSummary(),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.none,
              AppSpacing.md,
              AppSpacing.page,
            ),
            children: [
              if (_locatedReports.isEmpty)
                _emptyState('لا توجد إحداثيات فعلية لعرضها على الخريطة.')
              else if (visible.isEmpty)
                _emptyState('لا توجد بلاغات بهذه الحالة.')
              else ...[
                _buildMap(visible, selected),
                const SizedBox(height: AppSpacing.md),
                if (selected != null) _buildSelectedReport(selected),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'البلاغات على الخريطة',
                  style: AppTextStyles.reportHeading,
                ),
                const SizedBox(height: AppSpacing.sm),
                if (visible.isEmpty)
                  _emptyState('لا توجد بلاغات بهذه الحالة.')
                else
                  for (final report in visible) _buildReportRow(report),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusFilters() {
    const statuses = [
      'الكل',
      'بانتظار الموافقة',
      'جديد',
      'قيد العمل',
      'تم الحل',
      'مرفوض',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final status in statuses)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.gap7),
              child: AppChoiceChip(
                label: Text(status),
                selected: _statusFilter == status,
                onSelected: (_) => setState(() {
                  _statusFilter = status;
                  _selectedReportId = _visibleReports.isEmpty
                      ? null
                      : _visibleReports.first.id;
                }),
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.white,
                showCheckmark: false,
                labelStyle: TextStyle(
                  color: _statusFilter == status
                      ? AppColors.white
                      : AppColors.text,
                  fontSize: AppFontSizes.micro,
                  fontWeight: FontWeight.w600,
                ),
                shape: StadiumBorder(
                  side: BorderSide(
                    color: _statusFilter == status
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final counts = [
      ('منتهية', EmployeeReportQueries.count(widget.reports, 'تم الحل'), AppColors.success),
      ('قيد العمل', EmployeeReportQueries.count(widget.reports, 'قيد العمل'), AppColors.primary),
      ('بانتظار الموافقة', EmployeeReportQueries.count(widget.reports, 'بانتظار الموافقة'), AppColors.warning),
      ('مرفوض', EmployeeReportQueries.count(widget.reports, 'مرفوض'), AppColors.error),
    ];

    return Row(
      children: [
        for (var i = 0; i < counts.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.gap6),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.gap9,
                horizontal: AppSpacing.gap3,
              ),
              decoration: BoxDecoration(
                color: counts[i].$3.withValues(alpha: .09),
                borderRadius: BorderRadius.circular(AppRadius.radius10),
              ),
              child: Text(
                '${counts[i].$2} ${counts[i].$1}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: counts[i].$3,
                  fontSize: AppFontSizes.tiny,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMap(List<EmployeeReport> reports, EmployeeReport? selected) {
    final centerReport = selected ?? reports.first;
    final center = LatLng(centerReport.latitude!, centerReport.longitude!);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.radius18),
      child: SizedBox(
        height: AppSizes.size310,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: center,
            initialZoom: 13,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.fix_my_city_application',
            ),
            MarkerLayer(
              markers: [
                for (final report in reports)
                  Marker(
                    point: LatLng(report.latitude!, report.longitude!),
                    width: AppSizes.size44,
                    height: AppSizes.size48,
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _selectedReportId = report.id),
                      child: Icon(
                        Icons.location_on,
                        size: AppSizes.size42,
                        color: report.id == selected?.id
                            ? AppColors.navy
                            : _statusColor(report.status),
                      ),
                    ),
                  ),
              ],
            ),
            const SimpleAttributionWidget(
              source: Text('OpenStreetMap contributors'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedReport(EmployeeReport report) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.radius18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(report.title, style: AppTextStyles.reportHeading),
          const SizedBox(height: AppSpacing.xs),
          Text(
            report.location,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: AppFontSizes.hint,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: Chip(
              label: Text(report.status),
              backgroundColor: _statusColor(report.status).withValues(alpha: .10),
              labelStyle: TextStyle(
                color: _statusColor(report.status),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: () => widget.onReportTap(report),
            icon: const Icon(Icons.open_in_new),
            label: const Text('عرض تفاصيل البلاغ'),
          ),
        ],
      ),
    );
  }

  Widget _buildReportRow(EmployeeReport report) {
    return Card(
      color: AppColors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        title: Text(report.title),
        subtitle: Text('${report.location} · ${report.date}'),
        trailing: Icon(Icons.circle, color: _statusColor(report.status), size: AppSizes.size9),
        onTap: () => setState(() => _selectedReportId = report.id),
      ),
    );
  }

  Widget _emptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.radius18),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.text,
          fontSize: AppFontSizes.hint,
        ),
      ),
    );
  }
}
