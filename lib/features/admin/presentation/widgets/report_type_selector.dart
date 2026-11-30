import 'package:material_ui/material_ui.dart';
import '../../data/models/admin_models.dart';

class ReportTypeSelector extends StatelessWidget {
  const ReportTypeSelector({super.key, required this.types, required this.selectedTypes, required this.onChanged});
  final List<ReportType> types;
  final List<String> selectedTypes;
  final void Function(String name, bool selected) onChanged;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    children: types.map((type) => FilterChip(
      label: Text(type.name),
      selected: selectedTypes.contains(type.name),
      onSelected: (selected) => onChanged(type.name, selected),
    )).toList(),
  );
}
