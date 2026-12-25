// غلاف توافق للأزرار القديمة؛ التصميم الفعلي في AppButton.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });
  @override
  Widget build(BuildContext context) => AppButton(
    label: label,
    onPressed: onPressed,
    height: AppSizes.largeButtonHeight,
  );
}
