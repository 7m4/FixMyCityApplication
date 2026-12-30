import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

/// Shared single-select chip used by dashboard and map filters.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final Widget label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: label,
    selected: selected,
    onSelected: onSelected,
    selectedColor: AppColors.primary,
    backgroundColor: AppColors.white,
    showCheckmark: false,
    labelStyle: TextStyle(
      color: selected ? AppColors.white : AppColors.text,
      fontSize: AppFontSizes.micro,
      fontWeight: FontWeight.w600,
    ),
    shape: StadiumBorder(
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
    ),
  );
}
