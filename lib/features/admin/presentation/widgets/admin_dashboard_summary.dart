import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';

class AdminDashboardSummary extends StatelessWidget {
  const AdminDashboardSummary({super.key, required this.total, required this.solved});
  final int total;
  final int solved;
  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : solved / total;
    return Container(
        margin: const EdgeInsets.symmetric(horizontal: 18),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('إجمالي البلاغات', style: TextStyle(color: Colors.white, fontSize: 16)),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('$total', style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w900)),
            const Spacer(),
            Text('$solved بلاغاً تم حله', style: const TextStyle(color: Colors.white70)),
          ]),
          const SizedBox(height: 15),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 9, backgroundColor: Colors.white30, color: const Color(0xFFB8E3D2))),
          const SizedBox(height: 7),
          Text('نسبة الإنجاز ${(progress * 100).toStringAsFixed(1)}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ]),
       );
  }
}
