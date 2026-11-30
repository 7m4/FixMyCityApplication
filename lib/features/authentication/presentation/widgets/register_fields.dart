import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';

class RegisterFields extends StatelessWidget {
  const RegisterFields({super.key, required this.step, required this.firstName,
    required this.middleName, required this.lastName, required this.identity,
    required this.phone, required this.email, required this.password,
    required this.birthDate, required this.onChooseBirthDate});
  final int step;
  final TextEditingController firstName, middleName, lastName, identity, phone, email, password;
  final DateTime? birthDate;
  final VoidCallback onChooseBirthDate;
  String? requiredField(String? value) =>
      value == null || value.trim().isEmpty ? 'هذا الحقل مطلوب' : null;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (step == 0) ...[
                TextFormField(controller: firstName,
                  decoration: const InputDecoration(labelText: 'الاسم الأول'),
                  validator: requiredField),
                const SizedBox(height: 12),
                TextFormField(controller: middleName,
                  decoration: const InputDecoration(labelText: 'اسم الأب')),
                const SizedBox(height: 12),
                TextFormField(controller: lastName,
                  decoration: const InputDecoration(labelText: 'اسم العائلة'),
                  validator: requiredField),
                const SizedBox(height: 12),
                TextFormField(controller: identity,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'رقم الهوية'),
                  validator: (v) => v == null || v.trim().length != 9
                    ? 'يجب أن يتكون رقم الهوية من 9 أرقام' : null),
                const SizedBox(height: 12),
                OutlinedButton.icon(onPressed: onChooseBirthDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(birthDate == null ? 'اختر تاريخ الميلاد'
                    : '${birthDate!.year}-${birthDate!.month.toString().padLeft(2, '0')}-${birthDate!.day.toString().padLeft(2, '0')}')),
              ] else if (step == 1) ...[
                TextFormField(controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                  validator: (v) => v == null || !RegExp(r'^\+?[0-9]{9,15}$').hasMatch(v.trim())
                    ? 'أدخل رقم هاتف من 9 إلى 15 رقماً' : null),
                const SizedBox(height: 16),
                TextFormField(controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
                  validator: (v) => v == null || !v.contains('@')
                    ? 'أدخل بريداً إلكترونياً صحيحاً' : null),
              ] else ...[
                TextFormField(controller: password,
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
    ],
  );
}
