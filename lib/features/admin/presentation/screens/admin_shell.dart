import 'package:flutter/material.dart';
import '../../../../core/network/auth_repository.dart';
import '../../../authentication/presentation/screens/login_screen.dart';
import '../../data/models/admin_models.dart';
import '../widgets/admin_report_details_sheet.dart';
import 'admin_account_screen.dart';
import 'dashboard_screen.dart';
import 'departments_screen.dart';
import 'reports_map_screen.dart';
import 'department_form_screen.dart';
import 'report_type_form_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tab = 0;
  late final List<Department> _departments = sampleDepartments();
  late final List<ReportType> _types = sampleReportTypes();
  late final List<CityReport> _reports = sampleCityReports();

  int get _total => _departments.fold(0, (sum, item) => sum + item.reports);
  int get _solved => _departments.fold(0, (sum, item) => sum + item.solved);

  Future<void> _openDepartmentForm({Department? existing}) async {
    final result = await Navigator.push<Department>(context, MaterialPageRoute(
      builder: (_) => DepartmentFormScreen(existing: existing, allTypes: _types),
    ));
    if (result == null || !mounted) return;
    setState(() {
      if (existing == null) {
        _departments.add(result);
      } else {
        final index = _departments.indexOf(existing);
        if (index >= 0) _departments[index] = result;
      }
    });
    _message(existing == null ? 'تمت إضافة القسم بنجاح' : 'تم حفظ تعديلات القسم');
  }

  Future<void> _openReportTypeForm() async {
    final result = await Navigator.push<ReportType>(context, MaterialPageRoute(
      builder: (_) => ReportTypeFormScreen(existingCodes: _types.map((e) => e.code).toSet()),
    ));
    if (result == null || !mounted) return;
    setState(() => _types.add(result));
    _message('تمت إضافة نوع البلاغ بنجاح');
  }

  void _message(String value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));

  void _deleteDepartment(Department department) {
    showDialog(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('حذف القسم؟'),
      content: Text('هل تريد حذف قسم «${department.name}»؟'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
        FilledButton(onPressed: () {
          setState(() => _departments.remove(department));
          Navigator.pop(dialogContext);
          _message('تم حذف القسم');
        }, child: const Text('حذف')),
      ],
    ));
  }

  void _showReportDetails(CityReport report) {
    showModalBottomSheet(context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => AdminReportDetailsSheet(report: report));
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('تسجيل الخروج'),
      content: const Text('هل تريد إنهاء الجلسة الحالية؟'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تسجيل الخروج')),
      ],
    ));
    if (confirmed == true) {
      await AuthSession.instance.logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(total: _total, solved: _solved, departments: _departments,
        onAddDepartment: () => _openDepartmentForm(), onAddType: _openReportTypeForm,
        onOpenMap: () => setState(() => _tab = 1), onOpenDepartments: () => setState(() => _tab = 2)),
      ReportsMapScreen(reports: _reports, departments: _departments, onReportTap: _showReportDetails),
      DepartmentsScreen(departments: _departments, onAdd: () => _openDepartmentForm(),
        onEdit: (d) => _openDepartmentForm(existing: d), onDelete: _deleteDepartment),
      AdminAccountScreen(onLogout: _logout),
    ];

    return Scaffold(
        body: SafeArea(top: false, child: IndexedStack(index: _tab, children: pages)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) => setState(() => _tab = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'الخريطة'),
            NavigationDestination(icon: Icon(Icons.account_balance_outlined), selectedIcon: Icon(Icons.account_balance), label: 'الأقسام'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
          ],
        ),
    );
  }
}
