import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class AdminDashboardSummary extends StatelessWidget {
  final int? total;
  final int? solved;

  const AdminDashboardSummary({
    super.key,
    required this.total,
    required this.solved,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total == null || total! <= 0 || solved == null
        ? 0.0
        : (solved! / total!).clamp(0.0, 1.0).toDouble();

    final percentage = total == null || solved == null
        ? '—'
        : '${(progress * 100).toStringAsFixed(1)}%';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'إجمالي البلاغات',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: AppFontSizes.bodySmall,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  Text(
                    solved == null
                        ? 'الإحصائيات غير متاحة'
                        : '$solved بلاغاً تم حله',
                    style: const TextStyle(
                      color: AppColors.white70,
                      fontSize: AppFontSizes.caption,
                    ),
                  ),
                ],
              ),

              Text(
                total?.toString() ?? '—',
                style: const TextStyle(
                  fontSize: AppFontSizes.display,
                  fontWeight: FontWeight.w900,
                  color: AppColors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: AppSizes.size9,
              backgroundColor: AppColors.white30,
              color: AppColors.progressAccent,
            ),
          ),

          const SizedBox(height: AppSpacing.xs),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'نسبة الإنجاز',
                style: TextStyle(
                  fontSize: AppFontSizes.micro,
                  color: AppColors.white70,
                ),
              ),

              Text(
                percentage,
                style: const TextStyle(
                  fontSize: AppFontSizes.micro,
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
