import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Shared button for all feature screens. Prefer this to custom button styles.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.icon,
    this.loading = false,
    this.height = 54,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final IconData? icon;
  final bool loading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final content = loading
        ? const SizedBox(
            height: 22, width: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[
              Icon(icon, size: 18),
              const SizedBox(width: 8),
            ],
            Flexible(child: Text(label, textAlign: TextAlign.center)),
          ]);

    return SizedBox(
      width: double.infinity,
      height: height,
      child: outlined
          ? OutlinedButton(
              onPressed: loading ? null : onPressed,
              child: content,
            )
          : ElevatedButton(
              onPressed: loading ? null : onPressed,
              style: ElevatedButton.styleFrom(
                disabledBackgroundColor: AppColors.primaryLight,
              ),
              child: content,
            ),
    );
  }
}
