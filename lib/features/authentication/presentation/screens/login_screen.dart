// شاشة تسجيل الدخول: تربط قيم حقول النموذج بـ LoginController.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/features/authentication/logic/controllers/login_controller.dart';
import 'package:fix_my_city_application/features/authentication/presentation/screens/portal_screen.dart';
import 'package:fix_my_city_application/features/authentication/presentation/screens/register_screen.dart';
import 'package:fix_my_city_application/features/authentication/presentation/widgets/login_form.dart';
import 'package:fix_my_city_application/features/authentication/presentation/widgets/login_header.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identityController = TextEditingController();
  final _passwordController = TextEditingController();
  final _controller = LoginController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onStateChanged);
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    _identityController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate() || _controller.isLoading) return;
    try {
      await _controller.login(
        _identityController.text, _passwordController.text,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const PortalScreen()),
        (_) => false,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(children: [
          const SizedBox(height: AppSizes.size72),
          const LoginHeader(),
          const SizedBox(height: AppSpacing.lg),
          LoginForm(
            formKey: _formKey,
            identityController: _identityController,
            passwordController: _passwordController,
            isLoading: _controller.isLoading,
            onLogin: _login,
            onRegister: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const RegisterScreen())),
          ),
        ]),
      )),
    ),
  );
}
