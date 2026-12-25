// شاشة ضمن مدير النظام؛ تعرض البيانات وتستقبل أحداث المستخدم.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/admin_dashboard_summary.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';

class DashboardScreen extends StatelessWidget {
  final int? total;
  final int? solved;
  final List<Department> departments;
  final VoidCallback? onAddDepartment;
  final VoidCallback? onAddType;
  final VoidCallback onOpenMap;
  final VoidCallback onOpenTypes;
  final VoidCallback onOpenDepartments;

  const DashboardScreen({
    super.key,
    required this.total,
    required this.solved,
    required this.departments,
    required this.onAddDepartment,
    required this.onAddType,
    required this.onOpenMap,
    required this.onOpenTypes,
    required this.onOpenDepartments,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: PortalHeader(subtitle: 'بوابة المسؤول العام', icon: Icons.location_city)),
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
            padding: const EdgeInsets.all(AppSpacing.gap18),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onAddType,
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة نوع بلاغ'),
                  ),
                ),
                const SizedBox(width: AppSpacing.gap10),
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
            child: departments.isEmpty
                ? const Text('اعرض قائمة الأقسام للاطلاع على المؤسسات.')
                : Column(
                    children: departments
                        .map(
                          (d) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap9),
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
                                Text('${d.supportedIssuesCount} أنواع', style: const TextStyle(color: AppColors.navy)),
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
            padding: const EdgeInsets.fromLTRB(AppSpacing.gap18, AppSpacing.none, AppSpacing.gap18, AppSpacing.lg),
            child: Column(
              children: [
                SizedBox(width: double.infinity, child: TextButton.icon(onPressed: onOpenTypes, icon: const Icon(Icons.category_outlined), label: const Text('إدارة أنواع البلاغات'))),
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
