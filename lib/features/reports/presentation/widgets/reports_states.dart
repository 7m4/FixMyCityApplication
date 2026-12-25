// عناصر حالات القائمة، بما فيها التذييل الخاص بالتحميل والتقسيم إلى صفحات.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';

class ReportsFooter extends StatelessWidget {
  const ReportsFooter({
    super.key,
    required this.loading,
    required this.hasMore,
    required this.error,
    required this.onRetry,
  });

  final bool loading;
  final bool hasMore;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.page),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.between),
        child: Column(
          children: [
            Text(error!, textAlign: TextAlign.center),
            TextButton(
              onPressed: onRetry,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }
    if (!hasMore) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: Text(
            'تم عرض جميع البلاغات',
            style: TextStyle(color: AppColors.text),
          ),
        ),
      );
    }
    return const SizedBox(height: AppSpacing.lg);
  }
}
