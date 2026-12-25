// عنصر عرض قابل لإعادة الاستخدام ضمن التطبيق؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/features/authentication/data/repositories/auth_repository.dart';
import 'package:fix_my_city_application/features/authentication/presentation/screens/login_screen.dart';

class AccountActions extends StatefulWidget {
  const AccountActions({super.key});
  @override
  State<AccountActions> createState() => _AccountActionsState();
}

class _AccountActionsState extends State<AccountActions> {
  bool _busy = false;
  Future<void> _logout() async {
    if (_busy) return;
    setState(() => _busy = true);
    await AuthSession.instance.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthSession.instance;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${user.firstName} ${user.lastName}'.trim(),
          style: const TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.bold,
            fontSize: AppFontSizes.subtitle,
          ),
        ),
        if (user.email.isNotEmpty) Text(user.email),
        if (user.phoneNumber.isNotEmpty) Text(user.phoneNumber),
        const SizedBox(height: AppSpacing.page),
        OutlinedButton.icon(
          onPressed: _busy ? null : _logout,
          icon: const Icon(Icons.logout),
          label: Text(_busy ? 'جارٍ تسجيل الخروج' : 'تسجيل الخروج'),
        ),
      ],
    );
  }
}
