// عرض تفاصيل الجهة وإدارة ارتباط المسؤولين بها.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_application/features/admin/data/repositories/admin_repository.dart';
import 'package:fix_my_city_application/features/admin/logic/admin_form_rules.dart';
import 'package:fix_my_city_application/features/admin/presentation/screens/department_form_screen.dart';
import 'package:fix_my_city_application/features/admin/presentation/screens/department_managers_screen.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/admin_widgets.dart';

class DepartmentDetailsScreen extends StatefulWidget {
  const DepartmentDetailsScreen({super.key, required this.row,
    this.repository = const AdminRepository()});
  final Department row;
  final AdminRepository repository;
  @override
  State<DepartmentDetailsScreen> createState() => _DepartmentDetailsScreenState();
}

class _DepartmentDetailsScreenState extends State<DepartmentDetailsScreen> {
  late Department _row;
  late Future<(Department, OrganizationManager?)> _details;
  bool _busy = false;
  String? _actionError;

  @override
  void initState() { super.initState(); _row = widget.row; _reload(); }
  void _reload() => _details = _fetch();

  Future<(Department, OrganizationManager?)> _fetch() async {
    final department = await widget.repository.getOrganization(_row);
    // A null manager is a valid successful response for an unassigned organization.
    final manager = await widget.repository.getManager(_row.id);
    return (department, manager);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() { _busy = true; _actionError = null; });
    try {
      await action();
      if (mounted) setState(_reload);
    } catch (error) {
      if (mounted) setState(() => _actionError = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(Department department) async {
    final saved = await Navigator.push<bool>(context, MaterialPageRoute(
      builder: (_) => DepartmentFormScreen(existing: department, repository: widget.repository),
    ));
    if (mounted && saved == true) setState(_reload);
  }

  Future<bool> _confirm(String title, String message) async =>
    await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(title), content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تأكيد')),
      ],
    )) == true;

  Future<void> _toggleStatus() async {
    if (!await _confirm(_row.active ? 'تعطيل القسم' : 'تفعيل القسم',
      'هل تريد تغيير حالة القسم؟')) {
      return;
    }
    if (!mounted) return;
    await _run(() async {
      await widget.repository.setOrganizationStatus(_row.id, !_row.active);
      _row = _row.withActive(!_row.active);
    });
  }

  Future<void> _addManager() async {
    String id = '';
    final managerId = await showDialog<String>(context: context, builder: (ctx) =>
      StatefulBuilder(builder: (ctx, update) => AlertDialog(
        title: const Text('تعيين مسؤول المؤسسة'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('أدخل معرّف المستخدم الفعلي. البحث بالرقم الوطني غير متاح حاليًا.'),
          TextField(textDirection: TextDirection.ltr, onChanged: (value) => update(() => id = value.trim()),
            decoration: const InputDecoration(labelText: 'User ID (GUID)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(onPressed: AdminFormRules.isGuid(id) ? () => Navigator.pop(ctx, id) : null,
            child: const Text('تعيين')),
        ],
      )),
    );
    if (mounted && managerId != null) await _run(() => widget.repository.addManager(_row.id, managerId));
  }

  Future<void> _removeManager(OrganizationManager manager) async {
    if (!await _confirm('إزالة المسؤول', 'هل تريد إزالة ${manager.fullName} من المؤسسة؟')) return;
    if (mounted) await _run(() => widget.repository.removeManager(_row.id, manager.userId));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppHeader(title: 'تفاصيل القسم'),
    body: FutureBuilder<(Department, OrganizationManager?)>(
      future: _details,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError || !snapshot.hasData) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(snapshot.error?.toString() ?? 'تعذر تحميل تفاصيل المؤسسة'),
            TextButton(onPressed: () => setState(_reload), child: const Text('إعادة المحاولة')),
          ]));
        }
        final (department, manager) = snapshot.data!;
        return ListView(padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.page), children: [
          AdminSectionCard(title: department.name, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(department.description),
            const SizedBox(height: AppSpacing.sm),
            Chip(label: Text(_row.active ? 'نشط' : 'غير نشط')),
            const SizedBox(height: AppSpacing.gap10),
            Row(children: [
              Expanded(child: FilledButton.tonalIcon(onPressed: _busy ? null : () => _edit(department),
                icon: const Icon(Icons.edit), label: const Text('تعديل القسم'))),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: OutlinedButton(onPressed: _busy ? null : _toggleStatus,
                child: Text(_row.active ? 'تعطيل' : 'تفعيل'))),
            ]),
          ])),
          AdminSectionCard(title: 'المحافظات', child: Wrap(spacing: AppSpacing.sm, children: [
            for (final id in department.regions) Chip(label: Text(regionNames[id] ?? 'المحافظة $id')),
            if (department.regions.isEmpty) const Text('لا توجد محافظات محددة.'),
          ])),
          AdminSectionCard(title: 'أنواع البلاغات', child: Wrap(spacing: AppSpacing.sm, children: [
            for (final issue in department.issues) Chip(label: Text(issue.name)),
            if (department.issues.isEmpty) const Text('لا توجد أنواع بلاغات محددة.'),
          ])),
          AdminSectionCard(title: 'مسؤولو المؤسسة', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (manager == null)
              const Text('لم يتم تعيين مسؤول.')
            else ...[
              Text(manager.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
              if (manager.phoneNumber != null) Text(manager.phoneNumber!),
              if (manager.email != null) Text(manager.email!),
            ],
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _busy ? null : () async {
                  await Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DepartmentManagersScreen(
                        department: department,
                        repository: widget.repository,
                        searchUser: widget.repository.searchUserByNationalId,
                      ),
                    ),
                  );
                  if (mounted) setState(_reload);
                },
                icon: const Icon(Icons.manage_accounts),
                label: const Text('إدارة المسؤولين'),
              ),
            ),
          ])),
          if (_busy) const LinearProgressIndicator(),
          if (_actionError != null) Padding(padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(_actionError!, style: const TextStyle(color: AppColors.error))),
        ]);
      },
    ),
  );
}
