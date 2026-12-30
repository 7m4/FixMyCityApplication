import 'package:fix_my_city_application/core/widgets/portal_header.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

import 'package:fix_my_city_application/core/models/admin_models.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/admin_widgets.dart';

class DepartmentsScreen extends StatefulWidget {
  final List<Department> departments;
  final VoidCallback? onAdd;
  final ValueChanged<Department>? onOpen;
  final ValueChanged<Department>? onEdit;
  final ValueChanged<Department>? onToggleStatus;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onLoadMore;

  final bool loading;
  final String? error;

  const DepartmentsScreen({
    super.key,
    required this.departments,
    required this.onAdd,
    required this.onOpen,
    required this.onRefresh,
    required this.loading,
    this.onEdit,
    this.onToggleStatus,
    this.error,
    this.onLoadMore,
  });

  @override
  State<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends State<DepartmentsScreen> {
  String _query = '';

  List<Department> get _filteredDepartments =>
      widget.departments.where((department) {
        return department.name.contains(_query) ||
            department.manager.contains(_query);
      }).toList();

  @override
  Widget build(BuildContext context) {
    final departments = _filteredDepartments;

    return ColoredBox(
      color: AppColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PortalHeader(
            subtitle: 'بوابة المسؤول العام',
            icon: Icons.location_city,
          ),
          const AdminPageHeader(
            'إدارة الأقسام',
            'تابع الأقسام والمؤسسات المسؤولة',
          ),

          _buildSearchBar(),

          const SizedBox(height: AppSpacing.md),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${departments.length} أقسام',
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: AppFontSizes.bodySmall,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const Text(
                  'مؤسسات',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: AppFontSizes.caption,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.between),

          if (widget.loading) const LinearProgressIndicator(),

          if (widget.error != null)
            ListTile(
              title: Text(widget.error!),
              trailing: TextButton(
                onPressed: widget.onRefresh,
                child: const Text('إعادة المحاولة'),
              ),
            ),

          Expanded(child: _buildDepartmentList(departments)),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: AppSizes.size48,
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    _query = value.trim();
                  });
                },
                style: const TextStyle(fontSize: AppFontSizes.bodySmall),
                decoration: InputDecoration(
                  hintText: 'ابحث عن قسم أو مؤسسة...',
                  hintStyle: const TextStyle(
                    fontSize: AppFontSizes.hint,
                    color: AppColors.text,
                  ),
                  filled: true,
                  fillColor: AppColors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.between,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: AppSpacing.sm),

          SizedBox(
            height: AppSizes.size48,
            child: FilledButton.icon(
              onPressed: widget.onAdd,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.between,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              icon: const Icon(Icons.add, size: AppSizes.size16),
              label: const Text(
                'قسم جديد',
                style: TextStyle(
                  fontSize: AppFontSizes.bodySmall,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDepartmentList(List<Department> departments) {
    return RefreshIndicator(
      onRefresh: () async {
        await widget.onRefresh?.call();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.none,
          AppSpacing.page,
          AppSpacing.page,
        ),
        children: [
          if (!widget.loading && widget.error == null && departments.isEmpty)
            const Center(child: Text('لا توجد أقسام مطابقة')),

          for (final department in departments)
            _DepartmentCard(
              department: department,
              onOpen: widget.onOpen == null
                  ? null
                  : () => widget.onOpen!(department),

              onEdit: widget.onEdit == null
                  ? null
                  : () => widget.onEdit!(department),

              onToggleStatus: widget.onToggleStatus == null
                  ? null
                  : () => widget.onToggleStatus!(department),
            ),

          if (widget.onLoadMore != null)
            TextButton(
              onPressed: widget.onLoadMore,
              child: const Text('عرض المزيد'),
            ),
        ],
      ),
    );
  }
}

class _DepartmentCard extends StatelessWidget {
  final Department department;
  final VoidCallback? onOpen;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleStatus;

  const _DepartmentCard({
    required this.department,
    required this.onOpen,
    required this.onEdit,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final active = department.active;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.between),
      padding: const EdgeInsets.all(AppSpacing.between),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.radius18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onOpen,
                  child: Text(
                    department.name,
                    style: const TextStyle(
                      fontSize: AppFontSizes.subtitle,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ),

              _StatusBadge(active: active),
            ],
          ),

          const SizedBox(height: AppSpacing.xs),

          if (department.description.isNotEmpty)
            Text(
              department.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: AppFontSizes.caption,
                color: AppColors.text,
              ),
            ),

          Text(
            department.manager.isEmpty ? 'لم يُعيّن مسؤول' : department.manager,
            style: const TextStyle(
              fontSize: AppFontSizes.caption,
              color: AppColors.text,
            ),
          ),

          Text(
            '${department.supportedIssuesCount} أنواع بلاغات',
            style: const TextStyle(
              fontSize: AppFontSizes.caption,
              color: AppColors.text,
            ),
          ),

          const Divider(color: AppColors.border, height: AppSizes.size16),

          Row(
            children: [
              Expanded(
                child: _DepartmentButton(
                  label: 'تعديل القسم',
                  backgroundColor: AppColors.primaryLight,
                  foregroundColor: AppColors.primary,
                  onPressed: onEdit,
                ),
              ),

              const SizedBox(width: AppSpacing.between),

              Expanded(
                child: _DepartmentButton(
                  label: active ? 'تعطيل القسم' : 'تفعيل القسم',

                  backgroundColor: active
                      ? AppColors.errorLight
                      : AppColors.successLight,

                  foregroundColor: active ? AppColors.error : AppColors.success,

                  onPressed: onToggleStatus,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool active;

  const _StatusBadge({required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.between,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: active ? AppColors.primaryLight : AppColors.errorLight,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        active ? 'نشط' : 'غير نشط',
        style: TextStyle(
          color: active ? AppColors.primary : AppColors.error,
          fontSize: AppFontSizes.micro,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _DepartmentButton extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback? onPressed;

  const _DepartmentButton({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.size38,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: AppFontSizes.bodySmall,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
