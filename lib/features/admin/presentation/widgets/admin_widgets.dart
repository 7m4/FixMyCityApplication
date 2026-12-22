// عنصر عرض قابل لإعادة الاستخدام ضمن مدير النظام؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';

class AdminHeader extends StatelessWidget {
  const AdminHeader({super.key});
  @override
  Widget build(BuildContext context) => const PortalHeader(
    subtitle: 'بوابة المسؤول العام', icon: Icons.location_city,
  );
}

class AdminPageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const AdminPageHeader(this.title, this.subtitle, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.gap22, AppSpacing.page, AppSpacing.md),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: AppFontSizes.heading25, fontWeight: FontWeight.w900, color: AppColors.navy)),
      const SizedBox(height: AppSpacing.xs),
      Text(subtitle, style: const TextStyle(color: AppColors.text)),
    ]),
  );
}

class AdminSectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const AdminSectionCard({super.key, required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Card(
    color: AppColors.white, elevation: 0,
    margin: const EdgeInsets.fromLTRB(AppSpacing.gap18, AppSpacing.none, AppSpacing.gap18, AppSpacing.gap14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.radius18), side: const BorderSide(color: AppColors.border)),
    child: Padding(padding: const EdgeInsets.all(AppSpacing.gap17), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: AppFontSizes.subtitle, fontWeight: FontWeight.bold, color: AppColors.navy)),
      const SizedBox(height: AppSpacing.gap14),
      child,
    ])),
  );
}
