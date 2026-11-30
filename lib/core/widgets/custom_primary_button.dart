import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_button.dart';

class CustomPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  const CustomPrimaryButton({super.key, required this.text,
    required this.onPressed, this.isLoading = false, this.backgroundColor});
  @override
  Widget build(BuildContext context) => AppButton(
    label: text, onPressed: onPressed, height: 52,
    isLoading: isLoading, backgroundColor: backgroundColor ?? AppColors.primary,
    textStyle: AppTextStyles.primaryButton,
  );
}
