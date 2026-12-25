// عنصر عرض قابل لإعادة الاستخدام ضمن التطبيق؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';

/// الزر الموحد للتطبيق: يختار النوع المعَبّأ أو المحدد بالإطار، ويعرض مؤشر التحميل.
/// PrimaryButton وCustomPrimaryButton واجهات قديمة تستدعي هذا العنصر للتوافق.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.icon,
    this.height = AppSizes.defaultButtonHeight,
    this.isLoading = false,
    this.loading = false,
    this.backgroundColor,
    this.textStyle,
    this.radius,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final IconData? icon;
  final double height;
  final bool isLoading;
  final bool loading;
  final Color? backgroundColor;
  final TextStyle? textStyle;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    // الحقلان موجودان للتوافق مع الشاشات القديمة. كلاهما يعني أن الطلب جارٍ.
    final busy = isLoading || loading;
    final child = busy
        ? const SizedBox(
            width: AppSizes.size24,
            height: AppSizes.size24,
            child: CircularProgressIndicator(
              color: AppColors.white,
              strokeWidth: 2.5,
            ),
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
                  style:
                      textStyle ?? const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
    // منع النقر المتكرر أثناء انتظار الطلب.
    final callback = busy ? null : onPressed;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: outlined
          ? OutlinedButton(
              onPressed: callback,
              style: radius == null && backgroundColor == null
                  ? null
                  : OutlinedButton.styleFrom(
                      backgroundColor: backgroundColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          radius ?? AppRadius.md,
                        ),
                      ),
                    ),
              child: child,
            )
          : ElevatedButton(
              onPressed: callback,
              style: backgroundColor == null && radius == null
                  ? null
                  : ElevatedButton.styleFrom(
                      backgroundColor: backgroundColor,
                      disabledBackgroundColor: backgroundColor?.withValues(
                        alpha: 0.6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          radius ?? AppRadius.md,
                        ),
                      ),
                    ),
              child: child,
            ),
    );
  }
}
