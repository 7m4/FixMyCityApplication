// عنصر عرض قابل لإعادة الاستخدام ضمن إنشاء البلاغ؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/features/reports/data/repositories/report_repository.dart';

class DepartmentOptionTile extends StatelessWidget {
  const DepartmentOptionTile({super.key, required this.department,
    required this.selected, required this.onTap});
  final OrganizationOption department;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: AppSpacing.between),
    color: AppColors.surface,
    child: ListTile(
      title: Text(department.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      trailing: Icon(selected ? Icons.check_circle : Icons.circle_outlined,
        color: selected ? AppColors.primary : AppColors.grey),
      onTap: onTap,
    ),
  );
}
