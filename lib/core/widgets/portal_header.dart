import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

class PortalHeader extends StatelessWidget {
  const PortalHeader({super.key, required this.subtitle, this.icon});
  final String subtitle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.primary,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Row(children: [
        if (icon != null) ...[
          Icon(icon, color: AppColors.surface, size: 27),
          const SizedBox(width: 10),
        ],
        const Text('FixMyCity', textDirection: TextDirection.ltr,
          style: TextStyle(color: AppColors.surface, fontSize: 21,
            fontWeight: FontWeight.bold)),
        const SizedBox(width: 12),
        Expanded(child: Text(subtitle, textAlign: TextAlign.end,
          style: const TextStyle(color: AppColors.surface, fontSize: 13,
            fontWeight: FontWeight.w600))),
      ]),
    ),
  );
}
