// عنصر عرض قابل لإعادة الاستخدام ضمن بلاغات المواطن؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class ReportsMessage extends StatelessWidget {
  const ReportsMessage({super.key, required this.icon, required this.title,
    required this.description, required this.onRefresh});
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: AppColors.primary, size: AppSizes.size58),
      const SizedBox(height: AppSpacing.md),
      Text(title, textAlign: TextAlign.center,
        style: const TextStyle(fontSize: AppFontSizes.title, fontWeight: FontWeight.bold,
          color: AppColors.navy)),
      const SizedBox(height: AppSpacing.sm),
      Text(description, textAlign: TextAlign.center),
      const SizedBox(height: AppSpacing.md),
      ElevatedButton.icon(onPressed: onRefresh,
        icon: const Icon(Icons.refresh), label: const Text('إعادة المحاولة / تحديث')),
    ]),
  ));
}

class ReportsFooter extends StatelessWidget {
  const ReportsFooter({super.key, required this.loading, required this.hasMore,
    required this.error, required this.onRetry});
  final bool loading;
  final bool hasMore;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(padding: EdgeInsets.all(AppSpacing.page),
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)));
    }
    if (error != null) {
      return Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.between),
        child: Column(children: [
          Text(error!, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
        ]));
    }
    if (!hasMore) {
      return const Padding(padding: EdgeInsets.all(AppSpacing.md),
        child: Center(child: Text('تم عرض جميع البلاغات',
          style: TextStyle(color: AppColors.text))));
    }
    return const SizedBox(height: AppSpacing.lg);
  }
}
