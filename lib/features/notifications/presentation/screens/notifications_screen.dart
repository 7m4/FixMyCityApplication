import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/theme/app_colors.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppHeader(title: 'الإشعارات'),
    body: const Center(child: Padding(
      padding: EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.notifications_none, size: 56, color: AppColors.primary),
        SizedBox(height: 16),
        Text('الإشعارات غير متاحة بعد',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,
            color: AppColors.navy)),
        SizedBox(height: 8),
        Text('سيتم عرض إشعارات حسابك عند استكمال API الخاصة بالإشعارات.',
          textAlign: TextAlign.center),
      ]),
    )),
  );
}
