import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/portal_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/employee_reports_data.dart';
import '../widgets/department_map_canvas.dart';
import '../../logic/employee_report_queries.dart';

class DepartmentReportsMapScreen extends StatefulWidget {
  const DepartmentReportsMapScreen({
    super.key,
    required this.reports,
    required this.onReportTap,
  });

  final List<SampleReport> reports;
  final ValueChanged<SampleReport> onReportTap;

  @override
  State<DepartmentReportsMapScreen> createState() =>
      _DepartmentReportsMapScreenState();
}

class _DepartmentReportsMapScreenState
    extends State<DepartmentReportsMapScreen> {
  String _statusFilter = 'جميع الحالات';
  String _areaFilter = 'كل المناطق';
  String? _selectedReportId;
  double _zoom = 1;

  List<SampleReport> get _visibleReports =>
      EmployeeReportQueries.mapFilter(widget.reports, _statusFilter, _areaFilter);

  SampleReport get _selectedReport =>
      EmployeeReportQueries.primary(_visibleReports, _selectedReportId ?? '');

  @override
  void initState() {
    super.initState();
    if (widget.reports.isNotEmpty) {
      _selectedReportId = widget.reports.first.id;
    }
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
    final completed = widget.reports.where((r) => r.status == 'تم الحل').length;
    final inProgress = widget.reports.where((r) => r.status == 'قيد العمل').length;
    final pending = widget.reports.where((r) => r.status == 'بانتظار الموافقة').length;
    final rejected = widget.reports.where((r) => r.status == 'مرفوض').length;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildHeader(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'خريطة بلاغات القسم',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'استعرض مواقع البلاغات حسب الحالة',
                textAlign: TextAlign.right,
                style: TextStyle(color: AppColors.text, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _filterDropdown(
                      value: _statusFilter,
                      options: const [
                        'جميع الحالات',
                        'بانتظار الموافقة',
                        'قيد العمل',
                        'تم الحل',
                        'مرفوض',
                      ],
                      onChanged: (value) => setState(() {
                        _statusFilter = value!;
                        if (!_visibleReports.any((r) => r.id == _selectedReportId)) {
                          _selectedReportId = _visibleReports.isEmpty
                              ? null
                              : _visibleReports.first.id;
                        }
                      }),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: _filterDropdown(
                      value: _areaFilter,
                      options: const [
                        'كل المناطق',
                        'شارع الملك عبدالله',
                        'منطقة الوسط',
                        'شارع الجيش',
                        'حي الزهور',
                      ],
                      onChanged: (value) => setState(() {
                        _areaFilter = value!;
                        if (!_visibleReports.any((r) => r.id == _selectedReportId)) {
                          _selectedReportId = _visibleReports.isEmpty
                              ? null
                              : _visibleReports.first.id;
                        }
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DepartmentMapCanvas(visible: visible, selectedReportId: _selectedReportId,
                zoom: _zoom, onSelect: (id) => setState(() => _selectedReportId = id),
                onZoom: (zoom) => setState(() => _zoom = zoom)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _summaryPill(completed, 'منتهية', AppColors.success)),
                  const SizedBox(width: 6),
                  Expanded(child: _summaryPill(inProgress, 'قيد العمل', AppColors.primary)),
                  const SizedBox(width: 6),
                  Expanded(child: _summaryPill(pending, 'بانتظار الموافقة', AppColors.warning)),
                  const SizedBox(width: 6),
                  Expanded(child: _summaryPill(rejected, 'مرفوض', AppColors.error)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'خريطة توضيحية · الزرقاء · ${visible.length} بلاغاً',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.hint, fontSize: 11),
              ),
              const SizedBox(height: 14),
              visible.isEmpty ? _emptyFilteredState() : _buildSelectedReport(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() => const PortalHeader(subtitle: 'بوابة مدير القسم');

  Widget _filterDropdown({
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 19),
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          items: options
              .map((option) => DropdownMenuItem(
                    value: option,
                    child: Text(option, overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _summaryPill(int count, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count $label',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _emptyFilteredState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: const Text(
        'لا توجد بلاغات تطابق عوامل التصفية المحددة.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.text, fontSize: 13),
      ),
    );
  }

  Widget _buildSelectedReport() {
    final report = _selectedReport;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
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
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '${report.location} · ${report.id}',
            textAlign: TextAlign.right,
            style: const TextStyle(color: AppColors.text, fontSize: 11),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _statusColor(report.status).withValues(alpha: .10),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                report.status,
                style: TextStyle(
                  color: _statusColor(report.status),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () => widget.onReportTap(report),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'عرض تفاصيل البلاغ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

