// قائمة الجهات الإدارية والتنقل إلى تفاصيلها أو نماذجها.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';

class DepartmentsScreen extends StatefulWidget {
  const DepartmentsScreen({super.key, required this.departments, required this.onAdd,
    required this.onOpen, required this.onRefresh, required this.loading, this.error, this.onLoadMore});
  final List<Department> departments;
  final VoidCallback? onAdd;
  final ValueChanged<Department>? onOpen;
  final VoidCallback? onRefresh;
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
      const PortalHeader(subtitle: 'بوابة المسؤول العام', icon: Icons.location_city),
      const AdminPageHeader('إدارة الأقسام', 'تابع الأقسام والمؤسسات المسؤولة'),
      Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gap18), child: Row(children: [
        Expanded(child: TextField(onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(hintText: 'البحث في الأقسام المعروضة', prefixIcon: Icon(Icons.search)))),
        const SizedBox(width: AppSpacing.sm),
        IconButton(onPressed: widget.onRefresh, icon: const Icon(Icons.refresh), tooltip: 'تحديث الأقسام'),
        FilledButton(onPressed: widget.onAdd, child: const Icon(Icons.add)),
      ])),
      const SizedBox(height: AppSpacing.between),
      if (widget.loading) const LinearProgressIndicator(),
      if (widget.error != null) ListTile(title: Text(widget.error!), trailing: TextButton(onPressed: widget.onRefresh, child: const Text('إعادة المحاولة'))),
      Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(AppSpacing.gap18, AppSpacing.none, AppSpacing.gap18, AppSpacing.page), children: [
        if (!widget.loading && widget.error == null && filtered.isEmpty) const Center(child: Text('لا توجد أقسام مطابقة')),
        for (final d in filtered) Card(
          color: AppColors.white, elevation: 0, margin: const EdgeInsets.only(bottom: AppSpacing.between),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.radius18), side: const BorderSide(color: AppColors.border)),
          child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(d.name, style: const TextStyle(fontSize: AppFontSizes.subtitleLarge, fontWeight: FontWeight.bold, color: AppColors.navy))),
              Chip(label: Text(d.active ? 'نشط' : 'غير نشط'), backgroundColor: AppColors.primaryLight, side: BorderSide.none),
            ]),
            Text(d.manager.isEmpty ? 'لم يُعيّن مسؤول' : d.manager, style: const TextStyle(color: AppColors.text)),
            if (d.description.isNotEmpty) Text(d.description, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: AppSpacing.sm),
            Text('${d.supportedIssuesCount} أنواع بلاغات'),
            const Divider(height: AppSizes.size22),
            SizedBox(width: double.infinity, child: FilledButton.tonalIcon(
              onPressed: widget.onOpen == null ? null : () => widget.onOpen!(d),
              icon: const Icon(Icons.info_outline), label: const Text('تفاصيل وإدارة القسم'))),
          ]))),
        if (widget.onLoadMore != null) TextButton(onPressed: widget.onLoadMore, child: const Text('عرض المزيد')),
      ])),
    ]);
  }
}
