import 'package:material_ui/material_ui.dart';
import 'package:fix_my_city_application/features/authentication/data/repositories/auth_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.onOpenReports, super.key});
  final VoidCallback onOpenReports;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppHeader(title: 'FixMyCity', titleDirection: TextDirection.ltr, showBackButton: false),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Text('مرحباً، ${AuthSession.instance.firstName}',
          style: const TextStyle(color: AppColors.navy,
            fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        const Text('ساعد في تحسين مدينتك بالإبلاغ عن المشاكل.',
          style: TextStyle(color: AppColors.text)),
        const SizedBox(height: 18),
        const AppCard(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ملخص البلاغات', style: TextStyle(
              color: AppColors.navy, fontWeight: FontWeight.bold,
              fontSize: 19)),
            SizedBox(height: 8),
            Text('ستظهر الإحصائيات الفعلية عند إتاحة API لبلاغات المستخدم.',
              style: TextStyle(color: AppColors.text)),
          ],
        )),
        const SizedBox(height: 22),
        TextButton(onPressed: onOpenReports,
          child: const Text('الانتقال إلى بلاغاتي')),
      ],
    ),
  );
}
