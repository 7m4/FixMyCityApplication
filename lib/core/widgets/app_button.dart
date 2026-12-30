// زر موحد لجميع الشاشات؛ لا تنشئ أزراراً بديلة داخل features.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.icon,
    this.trailing,
    this.alignLabelStart = false,
    this.height = AppSizes.defaultButtonHeight,
    this.isLoading = false,
    this.backgroundColor,
    this.textStyle,
    this.radius,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final IconData? icon;
  final Widget? trailing;
  final bool alignLabelStart;
  final double height;
  final bool isLoading;
  final Color? backgroundColor;
  final TextStyle? textStyle;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            width: AppSizes.size24,
            height: AppSizes.size24,
            child: CircularProgressIndicator(
              color: AppColors.white,
              strokeWidth: 2.5,
            ),
          )
        : alignLabelStart
            ? Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.start,
                      style: textStyle ??
                          const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    trailing!,
                  ],
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: AppSizes.size18),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: textStyle ??
                          const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    trailing!,
                  ],
                ],
              );

    final callback = isLoading ? null : onPressed;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius ?? AppRadius.md),
    );

    return SizedBox(
      width: double.infinity,
      height: height,
      child: outlined
          ? OutlinedButton(
              onPressed: callback,
              style: OutlinedButton.styleFrom(
                backgroundColor: backgroundColor,
                shape: shape,
              ),
              child: child,
            )
          : ElevatedButton(
              onPressed: callback,
              style: ElevatedButton.styleFrom(
                backgroundColor: backgroundColor,
                disabledBackgroundColor:
                    backgroundColor?.withValues(alpha: 0.6),
                shape: shape,
              ),
              child: child,
            ),
    );
  }
}
