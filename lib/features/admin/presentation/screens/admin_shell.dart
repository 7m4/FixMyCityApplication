import 'package:material_ui/material_ui.dart';
import 'package:fix_my_city_application/features/authentication/data/repositories/auth_repository.dart';

import '../../../authentication/presentation/screens/login_screen.dart';
import 'admin_account_screen.dart';
import 'dashboard_screen.dart';
import 'departments_screen.dart';
import 'reports_map_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tab = 0;
  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل تريد إنهاء الجلسة الحالية؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await AuthSession.instance.logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        total: null,
        solved: null,
        departments: const [],
        onAddDepartment: null,
        onAddType: null,
        onOpenMap: () => setState(() => _tab = 1),
        onOpenDepartments: () => setState(() => _tab = 2),
      ),
      const ReportsMapScreen(
        reports: [],
        departments: [],
        onReportTap: null,
        available: false,
      ),
      const DepartmentsScreen(
        departments: [],
        onAdd: null,
        onEdit: null,
        onDelete: null,
        available: false,
      ),
      AdminAccountScreen(onLogout: _logout),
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
