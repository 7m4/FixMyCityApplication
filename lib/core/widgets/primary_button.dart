import 'package:flutter/material.dart';
import 'app_button.dart';

/// Compatibility wrapper. New screens should use AppButton directly.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) =>
      AppButton(label: label, onPressed: onPressed, height: 56);
}
