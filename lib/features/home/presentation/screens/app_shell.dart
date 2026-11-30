import 'package:flutter/material.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/network/auth_repository.dart';
import '../../../authentication/presentation/screens/login_screen.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_bottom_navigation.dart';
import '../../../report_creation/screens/location_confirmation_screen.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import '../../../reports/presentation/screens/reports_screen.dart';
import 'home_screen.dart';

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
      HomeScreen(onOpenReports: () => _selectTab(AppTab.reports)),
      ReportsScreen(refreshRevision: _reportsRefreshRevision),
      const NotificationsScreen(),
      const _ProfileScreen(),
    ];
    return Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      body: IndexedStack(index: AppTab.values.indexOf(_selectedTab), children: pages),
      floatingActionButton: _selectedTab == AppTab.home || _selectedTab == AppTab.reports
          ? FloatingActionButton.extended(
              onPressed: _createReport,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('بلاغ جديد'),
            )
          : null,
      bottomNavigationBar: AppBottomNavigation(selectedTab: _selectedTab, onSelected: _selectTab),
    ));
  }

  Future<void> _createReport() async {
    await Navigator.push(context, MaterialPageRoute(
      settings: const RouteSettings(name: '/report-creation'),
      builder: (_) => const LocationConfirmationScreen(),
    ));
    if (mounted) setState(() => _reportsRefreshRevision++);
  }
}

class _ProfileScreen extends StatefulWidget {
  const _ProfileScreen();
  @override
  State<_ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<_ProfileScreen> {
  final session = AuthSession.instance;
  bool busy = false;

  Future<void> _edit(String type) async {
    final controller = TextEditingController();
    final old = TextEditingController();
    final next = TextEditingController();
    final isPassword = type == 'password';
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(type == 'email' ? 'تغيير البريد الإلكتروني'
          : type == 'phone' ? 'تغيير رقم الهاتف' : 'تغيير كلمة المرور'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          if (isPassword) ...[
            TextField(controller: old, obscureText: true,
              decoration: const InputDecoration(labelText: 'كلمة المرور الحالية')),
            TextField(controller: next, obscureText: true,
              decoration: const InputDecoration(labelText: 'كلمة المرور الجديدة')),
          ] else
            TextField(controller: controller,
              keyboardType: type == 'phone'
                ? TextInputType.phone : TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: type == 'phone' ? 'رقم الهاتف الجديد' : 'البريد الإلكتروني الجديد')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حفظ')),
        ],
      ),
    );
    if (submitted == true && mounted) {
      setState(() => busy = true);
      try {
        if (isPassword) {
          await session.changePassword(old.text, next.text);
        } else if (type == 'phone') {
          await session.changePhone(controller.text.trim());
        } else {
          await session.changeEmail(controller.text.trim());
        }
        if (mounted) {
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم حفظ التغيير بنجاح')));
        }
      } catch (error) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())));
      } finally {
        if (mounted) setState(() => busy = false);
      }
    }
    controller.dispose();
    old.dispose();
    next.dispose();
  }

  Future<void> _logout() async {
    if (busy) return;
    setState(() => busy = true);
    await session.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
      MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppHeader(title: 'حسابي'),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const CircleAvatar(radius: 42,
        backgroundColor: AppColors.primaryLight,
        child: Icon(Icons.person, color: AppColors.primary, size: 42)),
      const SizedBox(height: 16),
      Center(child: Text(
        '${session.firstName} ${session.lastName}'.trim(),
        style: const TextStyle(color: AppColors.navy, fontSize: 20,
          fontWeight: FontWeight.bold))),
      const SizedBox(height: 24),
      ListTile(leading: const Icon(Icons.email_outlined),
        title: const Text('البريد الإلكتروني'),
        subtitle: Text(session.email),
        onTap: busy ? null : () => _edit('email')),
      ListTile(leading: const Icon(Icons.phone_outlined),
        title: const Text('رقم الهاتف'),
        subtitle: Text(session.phoneNumber),
        onTap: busy ? null : () => _edit('phone')),
      ListTile(leading: const Icon(Icons.lock_outline),
        title: const Text('تغيير كلمة المرور'),
        onTap: busy ? null : () => _edit('password')),
      const SizedBox(height: 24),
      OutlinedButton.icon(
        onPressed: busy ? null : _logout,
        icon: const Icon(Icons.logout),
        label: Text(busy ? 'جاري المعالجة...' : 'تسجيل الخروج')),
    ]),
  );
}
