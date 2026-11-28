import 'package:flutter/material.dart';
import '../../../../core/network/auth_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import 'portal_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identityController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _identityController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate() || _loading) return;
    setState(() => _loading = true);
    try {
      await AuthSession.instance.login(
        _identityController.text.trim(), _passwordController.text);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const PortalScreen()), (_) => false);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(key: _formKey, child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 72),
            Center(child: Container(width: 100, height: 100,
              decoration: BoxDecoration(color: AppColors.primary,
                borderRadius: BorderRadius.circular(24)),
              child: const Icon(Icons.location_city, color: Colors.white, size: 64))),
            const SizedBox(height: 12),
            const Center(child: Text('FixMyCity', style: TextStyle(
              color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 25))),
            const SizedBox(height: 32),
            const Text('مرحباً بعودتك', textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.navy, fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('أدخل بيانات الدخول للوصول إلى حسابك.',
              style: TextStyle(color: AppColors.text)),
            const SizedBox(height: 24),
            const Text('رقم الهوية', style: TextStyle(fontWeight: FontWeight.bold,
              color: AppColors.navy)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _identityController,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(hintText: 'أدخل رقم الهوية'),
              validator: (v) => v == null || v.trim().length != 9
                  ? 'أدخل رقم هوية من 9 أرقام' : null),
            const SizedBox(height: 16),
            const Text('كلمة المرور', style: TextStyle(
              fontWeight: FontWeight.bold, color: AppColors.navy)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'أدخل كلمة المرور'),
              validator: (v) => v == null || v.isEmpty
                  ? 'أدخل كلمة المرور' : null),
            const SizedBox(height: 24),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else
              AppButton(label: 'تسجيل الدخول', onPressed: _login),
            const SizedBox(height: 12),
            AppButton(label: 'إنشاء حساب جديد', outlined: true,
              onPressed: _loading ? null : () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const RegisterScreen()))),
          ],
        )),
      )),
    ),
  );
}
