import 'package:material_ui/material_ui.dart';

class AppButton extends StatelessWidget {
  const AppButton({required this.label, required this.onPressed,
    this.outlined = false, this.icon, this.height = 54,
    this.isLoading = false, this.loading = false, this.backgroundColor, this.textStyle, super.key});

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final IconData? icon;
  final double height;
  final bool isLoading;
  final bool loading;
  final Color? backgroundColor;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final child = (isLoading || loading)
      ? const SizedBox(width: 24, height: 24,
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
      : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
          Flexible(child: Text(label, style: textStyle ??
            const TextStyle(fontWeight: FontWeight.bold))),
        ]);
    final callback = (isLoading || loading) ? null : onPressed;
    return SizedBox(width: double.infinity, height: height,
      child: outlined
        ? OutlinedButton(onPressed: callback, child: child)
        : ElevatedButton(onPressed: callback,
            style: backgroundColor == null ? null : ElevatedButton.styleFrom(
              backgroundColor: backgroundColor,
              disabledBackgroundColor: backgroundColor!.withValues(alpha: 0.6)),
            child: child));
  }
}
