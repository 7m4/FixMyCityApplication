import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/admin_models.dart';
import '../widgets/admin_widgets.dart';
import '../widgets/admin_dashboard_summary.dart';

class DashboardScreen extends StatelessWidget {
  final int? total;
  final int? solved;
  final List<Department> departments;
  final VoidCallback? onAddDepartment;
  final VoidCallback? onAddType;
  final VoidCallback onOpenMap;
  final VoidCallback onOpenDepartments;

  const DashboardScreen({
    super.key,
    required this.total,
    required this.solved,
    required this.departments,
    required this.onAddDepartment,
    required this.onAddType,
    required this.onOpenMap,
    required this.onOpenDepartments,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: AdminHeader()),
        const SliverToBoxAdapter(
          child: AdminPageHeader(
            'لوحة المسؤول العام',
            'نظرة شاملة على البلاغات والأقسام',
          ),
        ),
        SliverToBoxAdapter(
          child: total != null && solved != null
              ? AdminDashboardSummary(total: total!, solved: solved!)
              : const AdminSectionCard(
                  title: 'إجمالي البلاغات',
                  child: Text('إحصائيات البلاغات العامة غير متاحة حاليًا.'),
                ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onAddType,
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة نوع بلاغ'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onAddDepartment,
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة قسم'),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: AdminSectionCard(
            title: 'الأقسام والمؤسسات',
            child: onAddDepartment == null && departments.isEmpty
                ? const Text('إدارة الأقسام وأنواع البلاغات غير متاحة حاليًا.')
                : Column(
                    children: departments
                        .map(
                          (d) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    d.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${d.reports}',
                                  style: const TextStyle(color: AppColors.navy),
                                ),
                                const SizedBox(width: 22),
                                Text(
                                  '${d.solved}',
                                  style: const TextStyle(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: onOpenMap,
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('استعراض خريطة جميع البلاغات'),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: onOpenDepartments,
                    icon: const Icon(Icons.apartment),
                    label: const Text('إدارة الأقسام'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
