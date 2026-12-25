// عنصر عرض قابل لإعادة الاستخدام ضمن التطبيق؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';

class StepProgressBar extends StatelessWidget {
  final int totalSteps;
  final int currentStep;
  final Color? activeColor;
  final Color? inactiveColor;

  const StepProgressBar({
    super.key,
    required this.totalSteps,
    required this.currentStep,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (index) {
        final bool isActive = index < currentStep;
        return Expanded(
          child: Container(
            height: AppSizes.size5,
            margin: EdgeInsets.only(
              left: index == totalSteps - 1 ? AppSpacing.none : AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: isActive
                  ? (activeColor ?? AppColors.primary)
                  : (inactiveColor ?? AppColors.inactiveStep),
              borderRadius: BorderRadius.circular(AppRadius.radius10),
            ),
          ),
        );
      }),
    );
  }
}
