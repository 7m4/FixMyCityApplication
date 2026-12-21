import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/admin_models.dart';
import '../widgets/admin_widgets.dart';

class DepartmentsScreen extends StatefulWidget {
  const DepartmentsScreen({super.key, required this.departments, required this.onAdd,
    required this.onOpen, required this.onRefresh, required this.onRegionChanged,
    required this.selectedRegion, required this.loading, this.error, this.onLoadMore});
  final List<Department> departments;
  final VoidCallback? onAdd;
  final ValueChanged<Department>? onOpen;
  final VoidCallback? onRefresh;
  final ValueChanged<int?>? onRegionChanged;
  final int? selectedRegion;
  final bool loading;
  final String? error;
  final VoidCallback? onLoadMore;

  @override
  State<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends State<DepartmentsScreen> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final filtered = widget.departments.where((d) =>
      d.name.contains(_query) || d.manager.contains(_query)).toList();
    return Column(children: [
      const AdminHeader(),
      const AdminPageHeader('إدارة الأقسام', 'تابع الأقسام والمؤسسات المسؤولة'),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Row(children: [
        Expanded(child: TextField(onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(hintText: 'البحث في الأقسام المعروضة', prefixIcon: Icon(Icons.search)))),
        const SizedBox(width: 8),
        IconButton(onPressed: widget.onRefresh, icon: const Icon(Icons.refresh), tooltip: 'تحديث الأقسام'),
        FilledButton(onPressed: widget.onAdd, child: const Icon(Icons.add)),
      ])),
      Padding(padding: const EdgeInsets.all(18), child: DropdownButtonFormField<int>(
        initialValue: widget.selectedRegion ?? 0, isExpanded: true,
        decoration: const InputDecoration(labelText: 'المحافظة'),
        items: [const DropdownMenuItem<int>(value: 0, child: Text('جميع المحافظات')),
          for (final entry in regionNames.entries) DropdownMenuItem(value: entry.key, child: Text(entry.value))],
        onChanged: widget.onRegionChanged == null ? null : (value) => widget.onRegionChanged!(value == 0 ? null : value),
      )),
      if (widget.loading) const LinearProgressIndicator(),
      if (widget.error != null) ListTile(title: Text(widget.error!), trailing: TextButton(onPressed: widget.onRefresh, child: const Text('إعادة المحاولة'))),
      Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 20), children: [
        if (!widget.loading && widget.error == null && filtered.isEmpty) const Center(child: Text('لا توجد أقسام مطابقة')),
        for (final d in filtered) Card(
          color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: AppColors.border)),
          child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(d.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: AppColors.navy))),
              Chip(label: Text(d.active ? 'نشط' : 'غير نشط'), backgroundColor: AppColors.primaryLight, side: BorderSide.none),
            ]),
            Text(d.manager.isEmpty ? 'لم يُعيّن مسؤول' : d.manager, style: const TextStyle(color: AppColors.text)),
            if (d.description.isNotEmpty) Text(d.description, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Text('${d.supportedIssuesCount} أنواع بلاغات'),
            const Divider(height: 22),
            SizedBox(width: double.infinity, child: FilledButton.tonalIcon(
              onPressed: widget.onOpen == null ? null : () => widget.onOpen!(d),
              icon: const Icon(Icons.info_outline), label: const Text('تفاصيل وإدارة القسم'))),
          ]))),
        if (widget.onLoadMore != null) TextButton(onPressed: widget.onLoadMore, child: const Text('عرض المزيد')),
      ])),
    ]);
  }
}
