import 'package:material_ui/material_ui.dart';
import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class StatusChip extends StatelessWidget {
  final String status;
  final Color? textColor;
  final Color? backgroundColor;

  const StatusChip({
    super.key,
    required this.status,
    this.textColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.between,
        vertical: AppSpacing.gap6,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.warningLight,
        borderRadius: BorderRadius.circular(AppRadius.radius9),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor ?? AppColors.warning,
          fontSize: AppFontSizes.caption,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
