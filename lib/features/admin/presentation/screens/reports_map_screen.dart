import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/admin_models.dart';
import '../widgets/admin_widgets.dart';
import '../widgets/admin_map_canvas.dart';
import '../../logic/controllers/admin_controller.dart';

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
        const AdminHeader(),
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
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _department,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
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
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _status,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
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
          const SizedBox(height: 14),
          AdminMapCanvas(
            filtered: filtered,
            onReportTap: (report) => widget.onReportTap?.call(report),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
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
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final r = filtered[i];
                      return Card(
                        color: Colors.white,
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
