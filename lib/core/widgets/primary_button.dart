import 'package:material_ui/material_ui.dart';
import 'app_button.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const PrimaryButton({super.key, required this.label, required this.onPressed});
  @override
  Widget build(BuildContext context) =>
      AppButton(label: label, onPressed: onPressed, height: 56);
}
