// عرض تفاصيل الجهة وإدارة ارتباط المسؤولين بها.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/models/admin_models.dart';
import 'package:fix_my_city_application/core/repositories/admin_repository.dart';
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
  late Future<(Department, List<OrganizationManager>)> _details;
  bool _busy = false;
  String? _actionError;

  @override
  void initState() { super.initState(); _row = widget.row; _reload(); }
  void _reload() => _details = _fetch();

  Future<(Department, List<OrganizationManager>)> _fetch() async {
    final department = await widget.repository.getOrganization(_row);
    // A null manager is a valid successful response for an unassigned organization.
    final managers = await widget.repository.getManagers(_row.id);
    return (department, managers);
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppHeader(title: 'تفاصيل القسم'),
    body: FutureBuilder<(Department, List<OrganizationManager>)>(
      future: _details,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError || !snapshot.hasData) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(snapshot.error?.toString() ?? 'تعذر تحميل تفاصيل المؤسسة'),
            TextButton(onPressed: () => setState(_reload), child: const Text('إعادة المحاولة')),
          ]));
        }
        final (department, managers) = snapshot.data!;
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
          AdminSectionCard(
            title: 'مسؤولو المؤسسة',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (managers.isEmpty)
                  const Text('لم يتم تعيين مسؤولين بعد.')
                else
                  for (final manager in managers)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.person_outline),
                      title: Text(manager.fullName),
                      subtitle: [
                        if (manager.phoneNumber != null) manager.phoneNumber!,
                        if (manager.email != null) manager.email!,
                      ].isEmpty
                          ? null
                          : Text([
                              if (manager.phoneNumber != null) manager.phoneNumber!,
                              if (manager.email != null) manager.email!,
                            ].join(' · ')),
                    ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () async {
                      await Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DepartmentManagersScreen(
                            department: department,
                            repository: widget.repository,
                            searchUser: widget.repository.searchManager,
                          ),
                        ),
                      );
                      if (mounted) setState(_reload);
                    },
                    icon: const Icon(Icons.people_outline),
                    label: const Text('إدارة المسؤولين'),
                  ),
                ),
              ],
            ),
          ),
          if (_busy) const LinearProgressIndicator(),
          if (_actionError != null) Padding(padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(_actionError!, style: const TextStyle(color: AppColors.error))),
        ]);
      },
    ),
  );
}
