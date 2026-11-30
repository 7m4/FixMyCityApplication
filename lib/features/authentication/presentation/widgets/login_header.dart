import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Center(child: Container(
        width: 100, height: 100,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Icon(Icons.location_city, color: Colors.white, size: 64),
      )),
      const SizedBox(height: 12),
      const Text('FixMyCity', style: TextStyle(
        color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 25,
      )),
      const SizedBox(height: 32),
      Text('مرحباً بعودتك', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 8),
      const Text('أدخل بيانات الدخول للوصول إلى حسابك.',
        textAlign: TextAlign.center),
    ]);
  }
}
