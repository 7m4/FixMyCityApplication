import 'package:flutter/material.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/network/auth_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import 'portal_screen.dart';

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

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'هذا الحقل مطلوب' : null;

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
      await AuthSession.instance.register(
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
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())));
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
          padding: const EdgeInsets.all(24),
          child: Form(key: _formKey, child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('إنشاء حساب • الخطوة ${_step + 1} من 3',
                style: const TextStyle(color: AppColors.primary,
                  fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: (_step + 1) / 3,
                color: AppColors.primary),
              const SizedBox(height: 24),
              Text(titles[_step], style: const TextStyle(color: AppColors.navy,
                fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              if (_step == 0) ...[
                TextFormField(controller: _firstName,
                  decoration: const InputDecoration(labelText: 'الاسم الأول'),
                  validator: _required),
                const SizedBox(height: 12),
                TextFormField(controller: _middleName,
                  decoration: const InputDecoration(labelText: 'اسم الأب')),
                const SizedBox(height: 12),
                TextFormField(controller: _lastName,
                  decoration: const InputDecoration(labelText: 'اسم العائلة'),
                  validator: _required),
                const SizedBox(height: 12),
                TextFormField(controller: _identity,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'رقم الهوية'),
                  validator: (v) => v == null || v.trim().length != 9
                    ? 'يجب أن يتكون رقم الهوية من 9 أرقام' : null),
                const SizedBox(height: 12),
                OutlinedButton.icon(onPressed: _chooseBirthDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_birthDate == null ? 'اختر تاريخ الميلاد'
                    : '${_birthDate!.year}-${_birthDate!.month.toString().padLeft(2, '0')}-${_birthDate!.day.toString().padLeft(2, '0')}')),
              ] else if (_step == 1) ...[
                TextFormField(controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                  validator: (v) => v == null || !RegExp(r'^\+?[0-9]{9,15}$').hasMatch(v.trim())
                    ? 'أدخل رقم هاتف من 9 إلى 15 رقماً' : null),
                const SizedBox(height: 16),
                TextFormField(controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
                  validator: (v) => v == null || !v.contains('@')
                    ? 'أدخل بريداً إلكترونياً صحيحاً' : null),
              ] else ...[
                TextFormField(controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'كلمة المرور'),
                  validator: (v) {
                    if (v == null || v.length < 8) return 'استخدم 8 أحرف على الأقل';
                    if (!RegExp(r'[A-Z]').hasMatch(v) ||
                        !RegExp(r'[a-z]').hasMatch(v) ||
                        !RegExp(r'[0-9]').hasMatch(v)) {
                      return 'أضف حرفاً كبيراً وحرفاً صغيراً ورقماً';
                    }
                    return null;
                  }),
                const SizedBox(height: 12),
                const Text('سيتم إنشاء حساب حقيقي على الخادم.',
                  style: TextStyle(color: AppColors.text)),
              ],
              const SizedBox(height: 28),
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
