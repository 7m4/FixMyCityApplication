import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/portal_header.dart';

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
    padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: AppColors.navy)),
      const SizedBox(height: 4),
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
    color: Colors.white, elevation: 0,
    margin: const EdgeInsets.fromLTRB(18, 0, 18, 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: AppColors.border)),
    child: Padding(padding: const EdgeInsets.all(17), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.navy)),
      const SizedBox(height: 14),
      child,
    ])),
  );
}
