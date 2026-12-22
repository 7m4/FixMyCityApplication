// واجهة المواطن الرئيسية؛ IndexedStack يحافظ على التبويبات وNavigator يفتح نموذج البلاغ.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/widgets/app_bottom_navigation.dart';
import 'package:fix_my_city_application/features/home/presentation/screens/home_screen.dart';
import 'package:fix_my_city_application/features/home/presentation/screens/profile_screen.dart';
import 'package:fix_my_city_application/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/screens/create_report_screen.dart';
import 'package:fix_my_city_application/features/reports/presentation/screens/reports_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppTab _selectedTab = AppTab.home;
  int _reportsRefreshRevision = 0;

  void _selectTab(AppTab tab) => setState(() {
    if (tab == AppTab.reports && _selectedTab != AppTab.reports) {
      _reportsRefreshRevision++;
    }
    _selectedTab = tab;
  });

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onOpenReports: () => _selectTab(AppTab.reports),
        refreshRevision: _reportsRefreshRevision,
      ),
      ReportsScreen(refreshRevision: _reportsRefreshRevision),
      const NotificationsScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: IndexedStack(
        index: AppTab.values.indexOf(_selectedTab),
        children: pages,
      ),
      floatingActionButton:
          _selectedTab == AppTab.home || _selectedTab == AppTab.reports
          ? FloatingActionButton.extended(
              onPressed: _createReport,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              icon: const Icon(Icons.add),
              label: const Text('بلاغ جديد'),
            )
          : null,
      bottomNavigationBar: AppBottomNavigation(
        selectedTab: _selectedTab,
        onSelected: _selectTab,
      ),
    );
  }

  Future<void> _createReport() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: '/report-creation'),
        builder: (_) => const CreateReportScreen(),
      ),
    );
    if (mounted) setState(() => _reportsRefreshRevision++);
  }
}
