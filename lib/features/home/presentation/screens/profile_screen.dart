import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../logic/controllers/profile_controller.dart';
import 'package:fix_my_city_application/features/authentication/data/repositories/auth_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../authentication/presentation/screens/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _profile = ProfileController();
  AuthSession get session => _profile.session;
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
        await _profile.update(type, controller.text, old.text, next.text);
        if (mounted) {
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم حفظ التغيير بنجاح')));
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.toString())));
        }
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
    try {
      await _profile.logout();
    } catch (error) {
      if (mounted) {
        setState(() => busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
      }
      return;
    }
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
      MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppHeader(title: 'حسابي', showBackButton: false),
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
