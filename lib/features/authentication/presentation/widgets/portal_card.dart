import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';

class PortalCard extends StatelessWidget {
  const PortalCard({super.key, required this.icon, required this.title,
    required this.subtitle, required this.selected, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 126),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(children: [
          Container(width: 54, height: 54,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15),
              color: AppColors.primaryLight),
            child: Icon(icon, color: AppColors.primary, size: 31)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(title, style: const TextStyle(color: AppColors.navy,
                fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: AppColors.text,
                fontSize: 12)),
            ])),
          Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: selected ? AppColors.primary : AppColors.hint),
        ]),
      ),
    );
}
