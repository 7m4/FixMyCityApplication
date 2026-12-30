import 'package:material_ui/material_ui.dart';

/// Shared wrapper for multi-select filter chips.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final Widget label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: label,
    selected: selected,
    onSelected: onSelected,
  );
}
