// شاشة التسجيل: تجمع حقول المستخدم وتتحقق منها قبل استدعاء RegisterController.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/features/authentication/logic/controllers/register_controller.dart';
import 'package:fix_my_city_application/features/authentication/presentation/screens/portal_screen.dart';
import 'package:fix_my_city_application/features/authentication/presentation/widgets/register_fields.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _middleName = TextEditingController();
  final _lastName = TextEditingController();
  final _identity = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  DateTime? _birthDate;
  int _step = 0;
  bool _loading = false;

  @override
  void dispose() {
    for (final controller in [_firstName, _middleName, _lastName,
      _identity, _phone, _email, _password]) {
      controller.dispose();
    }
    super.dispose();
  }


  Future<void> _next() async {
    if (!_formKey.currentState!.validate() || _loading) return;
    if (_step == 0 && _birthDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار تاريخ الميلاد')));
      return;
    }
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    setState(() => _loading = true);
    try {
      await const RegisterController().register(
        firstName: _firstName.text.trim(),
        middleName: _middleName.text.trim(),
        lastName: _lastName.text.trim(),
        nationalId: _identity.text.trim(),
        birthDate: _birthDate!,
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const PortalScreen()), (_) => false);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _chooseBirthDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 10)),
    );
    if (date != null && mounted) setState(() => _birthDate = date);
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['البيانات الشخصية', 'معلومات التواصل', 'كلمة المرور'];
    return Directionality(textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: const AppHeader(title: 'إنشاء حساب جديد'),
        body: SafeArea(child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(key: _formKey, child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('إنشاء حساب • الخطوة ${_step + 1} من 3',
                style: const TextStyle(color: AppColors.primary,
                  fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.between),
              LinearProgressIndicator(value: (_step + 1) / 3,
                color: AppColors.primary),
              const SizedBox(height: AppSpacing.lg),
              Text(titles[_step], style: const TextStyle(color: AppColors.navy,
                fontSize: AppFontSizes.titleLarge, fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.page),
              RegisterFields(step: _step, firstName: _firstName,
                middleName: _middleName, lastName: _lastName, identity: _identity,
                phone: _phone, email: _email, password: _password,
                birthDate: _birthDate, onChooseBirthDate: _chooseBirthDate),
              const SizedBox(height: AppSpacing.gap28),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else
                AppButton(label: _step == 2 ? 'إنشاء الحساب' : 'التالي',
                  onPressed: _next),
              if (_step > 0) TextButton(
                onPressed: _loading ? null : () => setState(() => _step--),
                child: const Text('رجوع')),
            ],
          )),
        )),
      ),
    );
  }
}
