import 'package:material_ui/material_ui.dart';
import '../widgets/portal_card.dart';
import 'package:fix_my_city_application/features/authentication/data/repositories/auth_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../admin/presentation/screens/admin_shell.dart';
import '../../../employee/presentation/screens/employee_shell.dart';
import '../../../home/presentation/screens/app_shell.dart';

class PortalScreen extends StatefulWidget {
  const PortalScreen({super.key});
  @override
  State<PortalScreen> createState() => _PortalScreenState();
}

class _PortalScreenState extends State<PortalScreen> {
  int _selectedPortal = 0;
  final _session = AuthSession.instance;

  @override
  Widget build(BuildContext context) {
    final entries = <(int, IconData, String, String)>[
      (0, Icons.person, 'بوابة المواطن', 'قدّم بلاغاتك وتابع حالتها في مدينتك.'),
      if (_session.canUseEmployee)
        (1, Icons.work, 'بوابة مسؤول المؤسسة', 'إدارة بلاغات مؤسستك.'),
      if (_session.canUseAdmin)
        (2, Icons.admin_panel_settings_outlined, 'بوابة المسؤول العام',
          'إدارة الجهات وأنواع البلاغات.'),
    ];
    return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: 18),
            const Text('اختر بوابتك', style: AppTextStyles.heading),
            const SizedBox(height: 8),
            const Text('تظهر البوابات الإدارية وفق الأدوار التي يمنحها الخادم.',
              style: TextStyle(color: AppColors.text)),
            const SizedBox(height: 18),
            Expanded(child: SingleChildScrollView(child: Column(children: [
              for (final entry in entries) ...[
                PortalCard(icon: entry.$2, title: entry.$3, subtitle: entry.$4,
                  selected: _selectedPortal == entry.$1,
                  onTap: () => setState(() => _selectedPortal = entry.$1)),
                const SizedBox(height: 12),
              ]
            ]))),
            const SizedBox(height: 14),
            AppButton(label: 'دخول', onPressed: () {
              final destination = switch (_selectedPortal) {
                1 when _session.canUseEmployee => const EmployeeShell(),
                2 when _session.canUseAdmin => const AdminShell(),
                _ => const AppShell(),
              };
              Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => destination));
            }),
          ]),
        )),
    );
  }

}
