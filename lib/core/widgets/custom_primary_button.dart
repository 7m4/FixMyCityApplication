// غلاف توافق للأزرار القديمة؛ التصميم الفعلي في AppButton.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';

class CustomPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  const CustomPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
  });
  @override
  Widget build(BuildContext context) => AppButton(
    label: text,
    onPressed: onPressed,
    height: AppSizes.buttonHeight,
    isLoading: isLoading,
    backgroundColor: backgroundColor ?? AppColors.primary,
    textStyle: AppTextStyles.primaryButton,
  );
}
