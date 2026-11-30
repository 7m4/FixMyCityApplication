import 'package:material_ui/material_ui.dart';
import '../../../../core/network/report_repository.dart';
import '../../../../core/theme/app_colors.dart';

class DepartmentOptionTile extends StatelessWidget {
  const DepartmentOptionTile({super.key, required this.department,
    required this.selected, required this.onTap});
  final OrganizationOption department;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    color: AppColors.surface,
    child: ListTile(
      title: Text(department.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      trailing: Icon(selected ? Icons.check_circle : Icons.circle_outlined,
        color: selected ? AppColors.primary : Colors.grey),
      onTap: onTap,
    ),
  );
}
