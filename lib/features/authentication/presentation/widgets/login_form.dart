import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/custom_text_field.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({
    super.key,
    required this.formKey,
    required this.identityController,
    required this.passwordController,
    required this.isLoading,
    required this.onLogin,
    required this.onRegister,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController identityController;
  final TextEditingController passwordController;
  final bool isLoading;
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) => Form(
    key: formKey,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      CustomTextField(
        label: 'رقم الهوية', hint: 'أدخل رقم الهوية',
        controller: identityController, keyboardType: TextInputType.number,
        validator: (value) => value == null ||
                !RegExp(r'^\d{9}$').hasMatch(value.trim())
            ? 'أدخل رقم هوية من 9 أرقام' : null,
      ),
      const SizedBox(height: 16),
      CustomTextField(
        label: 'كلمة المرور', hint: 'أدخل كلمة المرور',
        controller: passwordController, obscureText: true,
        validator: (value) => value == null || value.isEmpty
            ? 'أدخل كلمة المرور' : null,
      ),
      const SizedBox(height: 24),
      AppButton(label: 'تسجيل الدخول', onPressed: onLogin,
        loading: isLoading),
      const SizedBox(height: 12),
      AppButton(label: 'إنشاء حساب جديد', outlined: true,
        onPressed: isLoading ? null : onRegister),
    ]),
  );
}
