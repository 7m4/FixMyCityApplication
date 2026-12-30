// عنصر عرض قابل لإعادة الاستخدام ضمن مدير النظام؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class AdminDashboardSummary extends StatelessWidget {
  const AdminDashboardSummary({super.key, required this.total, required this.solved});
  final int? total;
  final int? solved;
  @override
  Widget build(BuildContext context) {
    final progress = total == null || solved == null
        ? null
        : total == 0
            ? 0.0
            : (solved! / total!).clamp(0.0, 1.0).toDouble();
    return Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.gap18),
        padding: const EdgeInsets.all(AppSpacing.gap22),
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.radius22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('إجمالي البلاغات', style: TextStyle(color: AppColors.white, fontSize: AppFontSizes.body)),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(total?.toString() ?? '—', style: const TextStyle(color: AppColors.white, fontSize: AppFontSizes.displayLarge, fontWeight: FontWeight.w900)),
            const Spacer(),
            Text(solved == null ? '—' : '$solved بلاغاً تم حله', style: const TextStyle(color: AppColors.white70)),
          ]),
          const SizedBox(height: AppSpacing.gap15),
          ClipRRect(borderRadius: BorderRadius.circular(AppRadius.radius20), child: LinearProgressIndicator(value: progress, minHeight: AppSizes.size9, backgroundColor: AppColors.white30, color: AppColors.progressAccent)),
          const SizedBox(height: AppSpacing.gap7),
          Text(progress == null ? 'الإحصائيات غير متاحة حالياً' : 'نسبة الإنجاز ${(progress * 100).toStringAsFixed(1)}%', style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold)),
        ]),
       );
  }
}
