import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

/// Shared single-select chip with the app's standard filter appearance.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.selectedColor = AppColors.primary,
    this.backgroundColor = AppColors.white,
    this.showCheckmark = false,
    this.labelStyle,
    this.shape,
  });

  final Widget label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Color selectedColor;
  final Color backgroundColor;
  final bool showCheckmark;
  final TextStyle? labelStyle;
  final OutlinedBorder? shape;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: label,
    selected: selected,
    onSelected: onSelected,
    selectedColor: selectedColor,
    backgroundColor: backgroundColor,
    showCheckmark: showCheckmark,
    labelStyle: labelStyle ??
        TextStyle(
          color: selected ? AppColors.white : AppColors.text,
          fontSize: AppFontSizes.micro,
          fontWeight: FontWeight.w600,
        ),
    shape: shape ??
        StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
  );
}
