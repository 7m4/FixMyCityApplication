import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_bottom_navigation.dart';
import '../../../report_creation/presentation/screens/location_confirmation_screen.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import '../../../reports/presentation/screens/reports_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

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
              foregroundColor: Colors.white,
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
        builder: (_) => const LocationConfirmationScreen(),
      ),
    );
    if (mounted) setState(() => _reportsRefreshRevision++);
  }
}
