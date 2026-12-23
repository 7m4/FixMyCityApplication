// قائمة أنواع المشاكل وإدارة الأنواع.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_application/features/admin/data/repositories/admin_repository.dart';
import 'package:fix_my_city_application/features/admin/presentation/screens/report_type_form_screen.dart';

class ReportTypesScreen extends StatefulWidget {
  const ReportTypesScreen({super.key, this.repository = const AdminRepository()});
  final AdminRepository repository;
  @override
  State<ReportTypesScreen> createState() => _ReportTypesScreenState();
}
class _ReportTypesScreenState extends State<ReportTypesScreen> {
  final _types = <ReportType>[];
  static const _size = 20;
  int _page = 1;
  bool _loading = true;
  bool _hasMore = true;
  String? _error;
  String _query = '';

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load({bool next = false}) async {
    setState(() { _loading = true; _error = null; });
    final page = next ? _page + 1 : 1;
    try {
      final items = await widget.repository.getIssues(page: page, size: _size);
      if (!mounted) return;
      setState(() {
        if (!next) _types.clear();
        _types.addAll(items);
        _page = page;
        _hasMore = items.length == _size;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _edit([ReportType? row]) async {
    if (_loading) return;
    ReportType? existing;
    if (row != null) {
      setState(() => _loading = true);
      try {
        existing = await widget.repository.getIssue(row.id);
      } catch (error) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
        return;
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    }
    if (!mounted) return;
    final saved = await Navigator.push<bool>(context, MaterialPageRoute(
      builder: (_) => ReportTypeFormScreen(existing: existing,
        existingCodes: _types.map((type) => type.code).toSet(), repository: widget.repository),
    ));
    if (mounted && saved == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final types = _types.where((type) => type.name.contains(_query) ||
      type.code.toLowerCase().contains(_query.toLowerCase())).toList();
    return Scaffold(
      appBar: const AppHeader(title: 'إدارة أنواع البلاغات'),
      floatingActionButton: FloatingActionButton(onPressed: _loading ? null : () => _edit(), child: const Icon(Icons.add)),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Row(children: [
          Expanded(child: TextField(onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'البحث في الأنواع المعروضة'))),
          IconButton(onPressed: _loading ? null : () => _load(), icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
        ])),
        if (_loading) const LinearProgressIndicator(),
        if (_error != null) ListTile(title: Text(_error!), trailing: TextButton(onPressed: () => _load(), child: const Text('إعادة المحاولة'))),
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.none, AppSpacing.md, AppSpacing.gap100), children: [
          if (!_loading && types.isEmpty) const Center(child: Text('لا توجد أنواع بلاغات.')),
          for (final type in types) Card(child: ListTile(
            title: Text(type.name), subtitle: Text('${type.code}\n${type.description}'),
            trailing: const Icon(Icons.edit), onTap: _loading ? null : () => _edit(type))),
          if (_hasMore && !_loading && _error == null && _types.isNotEmpty)
            TextButton(onPressed: () => _load(next: true), child: const Text('عرض المزيد')),
        ])),
      ]),
    );
  }
}
