import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../logic/controllers/login_controller.dart';
import '../widgets/login_form.dart';
import '../widgets/login_header.dart';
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
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const SizedBox(height: 72),
          const LoginHeader(),
          const SizedBox(height: 24),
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
