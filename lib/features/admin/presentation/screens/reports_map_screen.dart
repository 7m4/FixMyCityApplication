import 'package:fix_my_city_application/core/widgets/portal_header.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/admin_map_canvas.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/admin_widgets.dart';

class ReportsMapScreen extends StatefulWidget {
  final List<CityReport> reports;
  final List<Department> departments;
  final ValueChanged<CityReport>? onReportTap;
  final bool available;
  final bool departmentMode;

  final ValueChanged<int?> onStatusChanged;
  final ValueChanged<int?>? onOrganizationChanged;
  const ReportsMapScreen({
    super.key,
    required this.reports,
    required this.departments,
    required this.onReportTap,
    this.available = true,
    this.departmentMode = false,
    required this.onStatusChanged,
    this.onOrganizationChanged,
  });

  @override
  State<ReportsMapScreen> createState() => _ReportsMapScreenState();
}

class _ReportsMapScreenState extends State<ReportsMapScreen> {
  int? _department;
  int? _status;

  String? _selectedReportId;

  List<CityReport> _selectedCluster = [];

  // نرسل المعرف الرقمي إلى الخادم، ونستخدم الاسم للعرض فقط.
  static const _statuses = <int, String>{
    0: 'بانتظار الموافقة',
    1: 'جديد',
    3: 'قيد التنفيذ',
    4: 'تم الحل',
    5: 'مرفوض',
  };

  Map<int, String> get _departmentOptions {
    final options = <int, String>{
      for (final department in widget.departments)
        department.id: department.name,
    };

    // الحفاظ على الاختيار إذا لم تكن المؤسسة ضمن الصفحة المحملة حاليًا.
    final selected = _department;
    if (selected != null) {
      options.putIfAbsent(selected, () => 'القسم $selected');
    }

    return options;
  }

  @override
  void didUpdateWidget(covariant ReportsMapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.departmentMode != widget.departmentMode) {
      _department = null;
      _status = null;
      _selectedReportId = null;
      _selectedCluster = [];
    }

    if (!widget.available) {
      _selectedReportId = null;
      _selectedCluster = [];
      return;
    }

    // عدم الاحتفاظ ببلاغ محدد لم يعد ضمن النتائج الجديدة.
    final ids = widget.reports
        .where((report) => report.hasLocation)
        .map((report) => report.id)
        .toSet();

    if (!ids.contains(_selectedReportId)) {
      _selectedReportId = null;
    }

    _selectedCluster = _selectedCluster
        .where((report) => ids.contains(report.id))
        .toList();
  }

  void _clearSelection() {
    setState(() {
      _selectedReportId = null;
      _selectedCluster = [];
    });
  }

  void _selectReport(CityReport report) {
    setState(() {
      _selectedReportId = report.id;
      _selectedCluster = [];
    });
  }

  void _selectCluster(List<CityReport> reports) {
    setState(() {
      _selectedReportId = null;
      _selectedCluster = List.of(reports);
    });
  }

  void _changeDepartment(int? value) {
    if (_department == value) return;

    setState(() {
      _department = value;
      _selectedReportId = null;
      _selectedCluster = [];
    });

    widget.onOrganizationChanged?.call(value);
  }

  void _changeStatus(int? value) {
    if (_status == value) return;

    setState(() {
      _status = value;
      _selectedReportId = null;
      _selectedCluster = [];
    });

    widget.onStatusChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    // تأتي النتائج مفلترة من الـ Backend؛ نستبعد فقط البلاغات بلا إحداثيات.
    final locatedReports = widget.reports
        .where((report) => report.hasLocation)
        .toList();

    CityReport? selectedReport;

    for (final report in locatedReports) {
      if (report.id == _selectedReportId) {
        selectedReport = report;
        break;
      }
    }

    final selectedClusterIds = _selectedCluster
        .map((report) => report.id)
        .toSet();

    final visibleCluster = locatedReports
        .where((report) => selectedClusterIds.contains(report.id))
        .toList();

    return Column(
      children: [
        if (widget.departmentMode)
          const PortalHeader(subtitle: 'بوابة مدير القسم')
        else
          const PortalHeader(
            subtitle: 'بوابة المسؤول العام',
            icon: Icons.location_city,
          ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                AdminPageHeader(
                  widget.departmentMode
                      ? 'خريطة بلاغات القسم'
                      : 'خريطة البلاغات العامة',
                  widget.departmentMode
                      ? 'استعرض بلاغات القسم حسب الحالة والموقع'
                      : 'استعرض البلاغات حسب القسم والموقع',
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),

                  child: Row(
                    children: [
                      if (!widget.departmentMode) ...[
                        Expanded(
                          child: _MapFilter(
                            value: _department,
                            values: _departmentOptions,
                            allLabel: 'كل الأقسام',
                            onChanged: widget.onOrganizationChanged == null
                                ? null
                                : _changeDepartment,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Expanded(
                        child: _MapFilter(
                          value: _status,
                          values: _statuses,
                          allLabel: 'جميع الحالات',
                          onChanged: _changeStatus,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.gap14),

                AdminMapCanvas(
                  filtered: widget.available
                      ? locatedReports
                      : const <CityReport>[],

                  selectedReportId: widget.available
                      ? selectedReport?.id
                      : null,

                  onReportTap: _selectReport,
                  onMapTap: _clearSelection,
                  onClusterTap: _selectCluster,
                ),

                const SizedBox(height: AppSpacing.gap14),

                const _MapLegend(),

                Padding(
                  padding: const EdgeInsets.all(AppSpacing.gap14),

                  child: Text(
                    widget.available
                        ? 'عرض ${locatedReports.length} موقعاً'
                        : 'بيانات البلاغات غير متاحة حالياً',

                    style: const TextStyle(color: AppColors.text),
                  ),
                ),

                if (widget.available)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,

                      children: [
                        if (visibleCluster.isNotEmpty) ...[
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'البلاغات في هذه المنطقة (${visibleCluster.length})',

                                  style: const TextStyle(
                                    color: AppColors.navy,
                                    fontSize: AppFontSizes.subtitle,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              IconButton(
                                onPressed: _clearSelection,

                                icon: const Icon(
                                  Icons.close,
                                  color: AppColors.text,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: AppSpacing.sm),

                          for (final report in visibleCluster) ...[
                            _SelectedReportCard(
                              report: report,
                              onTap: widget.onReportTap,
                            ),

                            const SizedBox(height: AppSpacing.between),
                          ],
                        ] else if (selectedReport != null)
                          _SelectedReportCard(
                            report: selectedReport,
                            onTap: widget.onReportTap,
                          )
                        else if (locatedReports.isEmpty)
                          const Center(
                            child: Text(
                              'لا توجد بلاغات تطابق عوامل التصفية',

                              style: TextStyle(color: AppColors.text),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MapFilter extends StatelessWidget {
  // -1 خاص بالواجهة فقط؛ يُحوّل إلى null قبل إرسال الفلتر إلى الخادم.
  static const int _all = -1;

  final int? value;
  final Map<int, String> values;
  final String allLabel;
  final ValueChanged<int?>? onChanged;

  const _MapFilter({
    required this.value,
    required this.values,
    required this.allLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      key: ValueKey(value ?? _all),
      initialValue: value ?? _all,
      isExpanded: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.between,
          vertical: AppSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
      items: [
        DropdownMenuItem<int>(
          value: _all,
          child: Text(allLabel, overflow: TextOverflow.ellipsis),
        ),
        for (final entry in values.entries)
          DropdownMenuItem<int>(
            value: entry.key,
            child: Text(entry.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged == null
          ? null
          : (selected) {
              onChanged?.call(selected == _all ? null : selected);
            },
    );
  }
}

class _MapLegend extends StatelessWidget {
  const _MapLegend();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),

      child: Container(
        padding: const EdgeInsets.all(AppSpacing.between),

        decoration: BoxDecoration(
          color: AppColors.white,

          borderRadius: BorderRadius.circular(AppRadius.radius14),

          border: Border.all(color: AppColors.border),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'دليل الخريطة',

              style: TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: AppSpacing.between),

            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.between,

              children: [
                for (final entry in AdminMapCanvas.statusColors.entries)
                  _LegendItem(label: entry.key, color: entry.value),

                const _LegendItem(label: 'تجمع بلاغات', color: AppColors.navy),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendItem({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        Container(
          width: AppSizes.size15,
          height: AppSizes.size15,

          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),

        const SizedBox(width: AppSpacing.sm),

        Text(
          label,

          style: const TextStyle(
            color: AppColors.text,
            fontSize: AppFontSizes.caption,
          ),
        ),
      ],
    );
  }
}

class _SelectedReportCard extends StatelessWidget {
  final CityReport report;
  final ValueChanged<CityReport>? onTap;

  const _SelectedReportCard({required this.report, required this.onTap});

  Color get _statusBackground {
    switch (report.status) {
      case 'بانتظار الموافقة':
        return AppColors.warningLight;

      case 'قيد التنفيذ':
        return AppColors.primaryLight;

      case 'تم الحل':
        return AppColors.successLight;

      default:
        return AppColors.background;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = AdminMapCanvas.reportColor(report.status);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),

      decoration: BoxDecoration(
        color: AppColors.white,

        borderRadius: BorderRadius.circular(AppRadius.radius20),

        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                width: AppSizes.size44,
                height: AppSizes.size44,

                decoration: BoxDecoration(
                  color: _statusBackground,

                  borderRadius: BorderRadius.circular(AppRadius.radius14),
                ),

                child: Icon(Icons.location_on_outlined, color: statusColor),
              ),

              const SizedBox(width: AppSpacing.between),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      report.title,

                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: AppFontSizes.subtitle,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xs),

                    Text(
                      report.id,

                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: AppFontSizes.caption,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),

                decoration: BoxDecoration(
                  color: _statusBackground,

                  borderRadius: BorderRadius.circular(AppRadius.radius14),
                ),

                child: Text(
                  report.status,

                  style: TextStyle(
                    color: statusColor,
                    fontSize: AppFontSizes.caption,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          const Divider(color: AppColors.border),

          const SizedBox(height: AppSpacing.sm),

          _ReportInfoRow(
            icon: Icons.business_outlined,
            value: report.department,
          ),

          const SizedBox(height: AppSpacing.sm),

          _ReportInfoRow(
            icon: Icons.location_on_outlined,
            value: report.location,
          ),

          const SizedBox(height: AppSpacing.sm),

          _ReportInfoRow(
            icon: Icons.calendar_today_outlined,
            value: report.date,
          ),

          const SizedBox(height: AppSpacing.sm),

          Align(
            alignment: AlignmentDirectional.centerEnd,

            child: TextButton(
              onPressed: onTap == null ? null : () => onTap!(report),

              child: const Text(
                'عرض تفاصيل البلاغ',

                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportInfoRow extends StatelessWidget {
  final IconData icon;
  final String value;

  const _ReportInfoRow({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.text, size: AppSizes.size18),

        const SizedBox(width: AppSpacing.sm),

        Expanded(
          child: Text(
            value,

            style: const TextStyle(
              color: AppColors.text,
              fontSize: AppFontSizes.caption,
            ),
          ),
        ),
      ],
    );
  }
}
