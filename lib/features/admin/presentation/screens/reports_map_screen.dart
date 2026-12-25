// شاشة ضمن مدير النظام؛ تعرض البيانات وتستقبل أحداث المستخدم.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_application/features/admin/logic/controllers/admin_controller.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/admin_map_canvas.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';

class ReportsMapScreen extends StatefulWidget {
  final List<CityReport> reports;
  final List<Department> departments;
  final ValueChanged<CityReport>? onReportTap;
  final bool available;
  const ReportsMapScreen({
    super.key,
    required this.reports,
    required this.departments,
    required this.onReportTap,
    this.available = true,
  });
  @override
  State<ReportsMapScreen> createState() => _ReportsMapScreenState();
}

class _ReportsMapScreenState extends State<ReportsMapScreen> {
  String _department = 'كل الأقسام';
  String _status = 'جميع الحالات';

  @override
  Widget build(BuildContext context) {
    final filtered = AdminController.filterReports(
      widget.reports,
      _department,
      _status,
    );

    return Column(
      children: [
        const PortalHeader(subtitle: 'بوابة المسؤول العام', icon: Icons.location_city),
        const AdminPageHeader(
          'خريطة البلاغات العامة',
          'استعرض البلاغات حسب القسم والموقع',
        ),
        if (!widget.available)
          const Expanded(
            child: Center(
              child: Text('خريطة البلاغات العامة غير متاحة حاليًا.'),
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _department,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: AppColors.white,
                    ),
                    items:
                        ['كل الأقسام', ...widget.departments.map((d) => d.name)]
                            .map(
                              (v) => DropdownMenuItem(
                                value: v,
                                child: Text(v, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                    onChanged: (v) =>
                        setState(() => _department = v ?? 'كل الأقسام'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _status,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: AppColors.white,
                    ),
                    items:
                        [
                              'جميع الحالات',
                              'بانتظار الموافقة',
                              'قيد التنفيذ',
                              'تم الحل',
                            ]
                            .map(
                              (v) => DropdownMenuItem(value: v, child: Text(v)),
                            )
                            .toList(),
                    onChanged: (v) =>
                        setState(() => _status = v ?? 'جميع الحالات'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.gap14),
          AdminMapCanvas(
            filtered: filtered,
            onReportTap: (report) => widget.onReportTap?.call(report),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.gap14),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'عرض ${filtered.length} موقعاً',
                style: const TextStyle(color: AppColors.text),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text('لا توجد بلاغات تطابق عوامل التصفية'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.none, AppSpacing.md, AppSpacing.gap18),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final r = filtered[i];
                      return Card(
                        color: AppColors.white,
                        elevation: 0,
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.primaryLight,
                            child: Icon(
                              Icons.report_problem,
                              color: AppColors.primary,
                            ),
                          ),
                          title: Text(
                            r.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${r.id}\n${r.department} · ${r.location}\n${r.date}',
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_left),
                          onTap: widget.onReportTap == null
                              ? null
                              : () => widget.onReportTap!(r),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ],
    );
  }
}
