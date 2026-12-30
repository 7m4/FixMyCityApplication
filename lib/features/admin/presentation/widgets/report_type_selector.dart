// عنصر عرض قابل لإعادة الاستخدام ضمن مدير النظام؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/models/admin_models.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/widgets/app_filter_chip.dart';

class ReportTypeSelector extends StatelessWidget {
  const ReportTypeSelector({super.key, required this.types, required this.selectedTypes, required this.onChanged});
  final List<ReportType> types;
  final List<String> selectedTypes;
  final void Function(String name, bool selected) onChanged;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.gap6,
    children: types.map((type) => AppFilterChip(
      label: Text(type.name),
      selected: selectedTypes.contains(type.name),
      onSelected: (selected) => onChanged(type.name, selected),
    )).toList(),
  );
}
