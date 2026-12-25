// شاشة ضمن مدير النظام؛ تعرض البيانات وتستقبل أحداث المستخدم.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';

class AdminAccountScreen extends StatelessWidget {
  final VoidCallback onLogout;
  const AdminAccountScreen({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) => Column(children: [
    const PortalHeader(subtitle: 'بوابة المسؤول العام', icon: Icons.location_city),
    const AdminPageHeader('حسابي', 'بيانات حساب المسؤول العام'),
    Card(color: AppColors.white, elevation: 0, margin: const EdgeInsets.all(AppSpacing.gap18), child: const Padding(
      padding: EdgeInsets.all(AppSpacing.gap18),
      child: Column(children: [
        CircleAvatar(radius: AppSizes.size38, backgroundColor: AppColors.primaryLight, child: Icon(Icons.person, color: AppColors.primary, size: AppSizes.size42)),
        SizedBox(height: AppSpacing.between),
        Text('المسؤول العام', style: TextStyle(fontSize: AppFontSizes.title, fontWeight: FontWeight.bold)),
        Text('admin@fixmycity.example', style: TextStyle(color: AppColors.text)),
        Divider(height: AppSizes.size28),
        ListTile(leading: Icon(Icons.verified_user_outlined), title: Text('نوع الحساب'), subtitle: Text('مسؤول عام')),
        ListTile(leading: Icon(Icons.apartment), title: Text('المؤسسة'), subtitle: Text('إدارة النظام')),
      ]),
    )),
    const Spacer(),
    Padding(padding: const EdgeInsets.all(AppSpacing.page), child: SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: onLogout, icon: const Icon(Icons.logout), label: const Text('تسجيل الخروج')))),
  ]);
}
