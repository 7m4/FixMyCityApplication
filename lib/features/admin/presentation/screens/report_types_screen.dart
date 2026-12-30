// قائمة أنواع المشاكل وإدارة الأنواع.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/models/admin_models.dart';
import 'package:fix_my_city_application/core/repositories/admin_repository.dart';
import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';
import 'package:fix_my_city_application/features/admin/presentation/screens/report_type_form_screen.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/admin_widgets.dart';

class ReportTypesScreen extends StatefulWidget {
  const ReportTypesScreen({
    super.key,
    this.repository = const AdminRepository(),
  });

  final AdminRepository repository;

  @override
  State<ReportTypesScreen> createState() => _ReportTypesScreenState();
}

class _ReportTypesScreenState extends State<ReportTypesScreen> {
  static const _pageSize = 20;

  final _types = <ReportType>[];
  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;
  String? _error;
  String _query = '';

  List<ReportType> get _filteredTypes {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _types;

    return _types.where((type) {
      return type.name.toLowerCase().contains(query) ||
          type.code.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool next = false}) async {
    if (_loading) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    final page = next ? _page + 1 : 1;

    try {
      final items = await widget.repository.getIssues(
        page: page,
        size: _pageSize,
      );

      if (!mounted) return;

      setState(() {
        if (!next) _types.clear();
        _types.addAll(items);
        _page = page;
        _hasMore = items.length == _pageSize;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _edit([ReportType? row]) async {
    if (_loading) return;

    ReportType? existing;

    if (row != null) {
      setState(() => _loading = true);

      try {
        existing = await widget.repository.getIssue(row.id);
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.toString())),
          );
        }
        return;
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    }

    if (!mounted) return;

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ReportTypeFormScreen(
          existing: existing,
          existingCodes: _types.map((type) => type.code).toSet(),
          repository: widget.repository,
        ),
      ),
    );

    if (mounted && saved == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final types = _filteredTypes;

    return Scaffold(
      appBar: const AppHeader(title: 'إدارة أنواع المشاكل'),
      body: ColoredBox(
        color: AppColors.background,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PortalHeader(
              subtitle: 'بوابة المسؤول العام',
              icon: Icons.location_city,
            ),
            const AdminPageHeader(
              'إدارة أنواع المشاكل',
              'تابع أنواع المشاكل والرموز التعريفية الخاصة بها',
            ),
            _buildSearchBar(),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.page,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${types.length} أنواع مشاكل',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: AppFontSizes.bodySmall,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'أنواع المشاكل',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: AppFontSizes.caption,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.between),
            if (_loading) const LinearProgressIndicator(),
            if (_error != null)
              ListTile(
                title: Text(_error!),
                trailing: TextButton(
                  onPressed: _loading ? null : () => _load(),
                  child: const Text('إعادة المحاولة'),
                ),
              ),
            Expanded(child: _buildTypeList(types)),
          ],
        ),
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
                onChanged: (value) => setState(() => _query = value),
                style: const TextStyle(fontSize: AppFontSizes.bodySmall),
                decoration: InputDecoration(
                  hintText: 'ابحث عن نوع مشكلة أو رمز...',
                  hintStyle: const TextStyle(
                    fontSize: AppFontSizes.hint,
                    color: AppColors.text,
                  ),
                  prefixIcon: const Icon(Icons.search),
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
              onPressed: _loading ? null : () => _edit(),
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
                'نوع جديد',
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

  Widget _buildTypeList(List<ReportType> types) {
    return RefreshIndicator(
      onRefresh: () async {
        if (!_loading) await _load();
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
          if (!_loading && _error == null && types.isEmpty)
            const Center(child: Text('لا توجد أنواع مشاكل مطابقة')),
          for (final type in types)
            _ReportTypeCard(
              type: type,
              onEdit: _loading ? null : () => _edit(type),
            ),
          if (_hasMore && !_loading && _error == null && _types.isNotEmpty)
            TextButton(
              onPressed: () => _load(next: true),
              child: const Text('عرض المزيد'),
            ),
        ],
      ),
    );
  }
}

class _ReportTypeCard extends StatelessWidget {
  const _ReportTypeCard({
    required this.type,
    required this.onEdit,
  });

  final ReportType type;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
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
                child: Text(
                  type.name,
                  style: const TextStyle(
                    fontSize: AppFontSizes.subtitle,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.between,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  type.code,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: AppFontSizes.micro,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (type.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              type.description,
              style: const TextStyle(
                fontSize: AppFontSizes.caption,
                color: AppColors.text,
              ),
            ),
          ],
          const Divider(color: AppColors.border, height: AppSizes.size16),
          SizedBox(
            width: double.infinity,
            height: AppSizes.size38,
            child: TextButton(
              onPressed: onEdit,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.primaryLight,
                foregroundColor: AppColors.primary,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
              ),
              child: const Text(
                'تعديل نوع المشكلة',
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
}
