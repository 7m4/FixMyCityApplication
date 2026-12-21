import 'package:material_ui/material_ui.dart';
import '../../../home/presentation/screens/profile_screen.dart';
import '../../data/models/admin_models.dart';
import '../../data/repositories/admin_repository.dart';
import 'dashboard_screen.dart';
import 'departments_screen.dart';
import 'department_form_screen.dart';
import 'department_details_screen.dart';
import 'report_type_form_screen.dart';
import 'report_types_screen.dart';
import 'reports_map_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key, this.repository = const AdminRepository()});
  final AdminRepository repository;
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tab = 0;
  final _departments = <Department>[];
  int _page = 1;
  int? _region;
  bool _hasMore = true;
  bool _loading = true;
  String? _error;
  static const _size = 20;
  int _revision = 0;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load({bool next = false}) async {
    final revision = ++_revision;
    final page = next ? _page + 1 : 1;
    setState(() { _loading = true; _error = null; });
    try {
      final rows = await widget.repository.getOrganizations(page: page, size: _size, region: _region);
      if (!mounted || revision != _revision) return;
      setState(() {
        if (!next) _departments.clear();
        _departments.addAll(rows);
        _page = page;
        _hasMore = rows.length == _size;
      });
    } catch (error) {
      if (mounted && revision == _revision) setState(() => _error = error.toString());
    } finally {
      if (mounted && revision == _revision) setState(() => _loading = false);
    }
  }

  Future<void> _createDepartment() async {
    final saved = await Navigator.push<bool>(context, MaterialPageRoute(
      builder: (_) => DepartmentFormScreen(repository: widget.repository),
    ));
    if (mounted && saved == true) await _load();
  }

  Future<void> _openDepartment(Department row) async {
    await Navigator.push<void>(context, MaterialPageRoute(
      builder: (_) => DepartmentDetailsScreen(row: row, repository: widget.repository),
    ));
    if (mounted) await _load();
  }

  Future<void> _createType() async {
    await Navigator.push<bool>(context, MaterialPageRoute(
      builder: (_) => ReportTypeFormScreen(repository: widget.repository),
    ));
  }

  void _openTypes() => Navigator.push<void>(context, MaterialPageRoute(
    builder: (_) => ReportTypesScreen(repository: widget.repository),
  ));

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(total: null, solved: null, departments: _departments,
        onAddDepartment: _createDepartment, onAddType: _createType, onOpenTypes: _openTypes,
        onOpenMap: () => setState(() => _tab = 1),
        onOpenDepartments: () => setState(() => _tab = 2)),
      const ReportsMapScreen(reports: [], departments: [], onReportTap: null, available: false),
      DepartmentsScreen(departments: _departments, onAdd: _createDepartment,
        onOpen: _loading ? null : _openDepartment, onRefresh: _loading ? null : () => _load(),
        selectedRegion: _region, onRegionChanged: (value) { _region = value; _load(); },
        loading: _loading, error: _error,
        onLoadMore: !_loading && _error == null && _hasMore && _departments.isNotEmpty ? () => _load(next: true) : null),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: SafeArea(top: false, child: IndexedStack(index: _tab, children: pages)),
      bottomNavigationBar: NavigationBar(selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'الخريطة'),
          NavigationDestination(icon: Icon(Icons.account_balance_outlined), selectedIcon: Icon(Icons.account_balance), label: 'الأقسام'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
        ]),
    );
  }
}
