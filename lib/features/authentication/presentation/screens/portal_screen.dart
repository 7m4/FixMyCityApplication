// شاشة ضمن المصادقة؛ تعرض البيانات وتستقبل أحداث المستخدم.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/features/admin/presentation/screens/admin_shell.dart';
import 'package:fix_my_city_application/features/authentication/data/repositories/auth_repository.dart';
import 'package:fix_my_city_application/features/authentication/presentation/widgets/portal_card.dart';
import 'package:fix_my_city_application/features/employee/presentation/screens/employee_shell.dart';
import 'package:fix_my_city_application/features/home/presentation/screens/app_shell.dart';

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
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: AppSpacing.gap18),
            const Text('اختر بوابتك', style: AppTextStyles.heading),
            const SizedBox(height: AppSpacing.sm),
            const Text('تظهر البوابات الإدارية وفق الأدوار التي يمنحها الخادم.',
              style: TextStyle(color: AppColors.text)),
            const SizedBox(height: AppSpacing.gap18),
            Expanded(child: SingleChildScrollView(child: Column(children: [
              for (final entry in entries) ...[
                PortalCard(icon: entry.$2, title: entry.$3, subtitle: entry.$4,
                  selected: _selectedPortal == entry.$1,
                  onTap: () => setState(() => _selectedPortal = entry.$1)),
                const SizedBox(height: AppSpacing.between),
              ]
            ]))),
            const SizedBox(height: AppSpacing.gap14),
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
