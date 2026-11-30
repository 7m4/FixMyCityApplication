import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (color, background) = switch (status.trim()) {
      'تم الحل' => (AppColors.success, const Color(0xFFEAF3EE)),
      'مرفوض' => (AppColors.error, const Color(0xFFFCEDEC)),
      'قيد التنفيذ' || 'قيد العمل' => (AppColors.primary, AppColors.primaryLight),
      _ => (AppColors.warning, const Color(0xFFF8F0E2)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: background,
        borderRadius: BorderRadius.circular(9)),
      child: Text(status, style: TextStyle(color: color, fontSize: 12,
        fontWeight: FontWeight.bold)),
    );
  }
}
