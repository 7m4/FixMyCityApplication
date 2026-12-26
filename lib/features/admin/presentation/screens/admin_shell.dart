// واجهة مدير النظام؛ تنظم التبويبات وتربط التصميم بعمليات المستودع.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_application/repositories/admin_repository.dart';
import 'package:fix_my_city_application/repositories/reports_repository.dart';
import 'package:fix_my_city_application/features/reports/data/models/report_statistics.dart';
import 'package:fix_my_city_application/features/admin/presentation/screens/dashboard_screen.dart';
import 'package:fix_my_city_application/features/admin/presentation/screens/department_details_screen.dart';
import 'package:fix_my_city_application/features/admin/presentation/screens/department_form_screen.dart';
import 'package:fix_my_city_application/features/admin/presentation/screens/departments_screen.dart';
import 'package:fix_my_city_application/features/admin/presentation/screens/report_type_form_screen.dart';
import 'package:fix_my_city_application/features/admin/presentation/screens/report_types_screen.dart';
import 'package:fix_my_city_application/features/admin/presentation/screens/reports_map_screen.dart';
import 'package:fix_my_city_application/features/home/presentation/screens/profile_screen.dart';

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
  bool _hasMore = true;
  bool _loading = true;
  String? _error;
  static const _size = 20;
  int _revision = 0;
  late Future<ReportStatistics> _statistics;

  @override
  void initState() {
    super.initState();
    _statistics = const ReportRepository().getAdminStatistics();
    _load();
  }

  Future<void> _load({bool next = false}) async {
    final revision = ++_revision;
    final page = next ? _page + 1 : 1;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final rows = await widget.repository.getOrganizations(
        page: page,
        size: _size,
      );
      if (!mounted || revision != _revision) return;

      setState(() {
        if (!next) _departments.clear();
        _departments.addAll(rows);
        _page = page;
        _hasMore = rows.length == _size;
      });
    } catch (error) {
      if (mounted && revision == _revision) {
        setState(() => _error = error.toString());
      }
    } finally {
      if (mounted && revision == _revision) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _createDepartment() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DepartmentFormScreen(repository: widget.repository),
      ),
    );
    if (mounted && saved == true) await _load();
  }

  Future<void> _editDepartment(Department department) async {
    try {
      // The list endpoint returns summary rows without regions or issue types.
      // Load the full details before opening the edit form.
      final details = await widget.repository.getOrganization(department);
      if (!mounted) return;

      final saved = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => DepartmentFormScreen(
            existing: details,
            repository: widget.repository,
          ),
        ),
      );
      if (mounted && saved == true) await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  Future<void> _toggleDepartmentStatus(Department department) async {
    try {
      await widget.repository.setOrganizationStatus(
        department.id,
        !department.active,
      );
      if (mounted) await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  Future<void> _openDepartment(Department row) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => DepartmentDetailsScreen(
          row: row,
          repository: widget.repository,
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _createType() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ReportTypeFormScreen(repository: widget.repository),
      ),
    );
    if (mounted && saved == true) {
      // The dashboard and list read issue types from the repository on entry.
      setState(() {});
    }
  }

  void _openTypes() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ReportTypesScreen(repository: widget.repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      FutureBuilder<ReportStatistics>(
        future: _statistics,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('تعذر تحميل إحصائيات النظام.'),
                  TextButton(
                    onPressed: () => setState(
                      () => _statistics = const ReportRepository().getAdminStatistics(),
                    ),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }
          final stats = snapshot.data!;
          return DashboardScreen(
            total: stats.totalReports,
            solved: stats.resolved,
            inProgress: stats.inProgress,
            underReview: stats.underReview,
            newReports: stats.newReports,
            rejected: stats.rejected,
            departments: _departments,
            departmentReports: const {},
            departmentSolved: const {},
            onAddDepartment: _createDepartment,
            onAddType: _createType,
            onOpenMap: () => setState(() => _tab = 1),
            onOpenTypes: _openTypes,
            onOpenDepartments: () => setState(() => _tab = 2),
          );
        },
      ),
      ReportsMapScreen(
        reports: const [],
        departments: _departments,
        onReportTap: null,
        available: false,
        onStatusChanged: (_) {},
      ),
      DepartmentsScreen(
        departments: _departments,
        onAdd: _createDepartment,
        onOpen: _loading ? null : _openDepartment,
        onEdit: _loading ? null : _editDepartment,
        onToggleStatus: _loading ? null : _toggleDepartmentStatus,
        onRefresh: _loading ? null : () => _load(),
        loading: _loading,
        error: _error,
        onLoadMore: !_loading &&
                _error == null &&
                _hasMore &&
                _departments.isNotEmpty
            ? () => _load(next: true)
            : null,
      ),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        top: false,
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'الخريطة',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_outlined),
            selectedIcon: Icon(Icons.account_balance),
            label: 'الأقسام',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}
