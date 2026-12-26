// قائمة أنواع المشاكل وإدارة الأنواع.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:fix_my_city_application/repositories/admin_repository.dart';
import 'package:fix_my_city_application/features/admin/presentation/screens/report_type_form_screen.dart';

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
  final _types = <ReportType>[];
  static const _size = 20;
  int _page = 1;
  bool _loading = true;
  bool _hasMore = true;
  String? _error;
  String _query = '';

  List<ReportType> get _filteredTypes {
    final query = _query.toLowerCase();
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
    setState(() {
      _loading = true;
      _error = null;
    });

    final page = next ? _page + 1 : 1;

    try {
      final items = await widget.repository.getIssues(page: page, size: _size);

      if (!mounted) return;

      setState(() {
        if (!next) _types.clear();
        _types.addAll(items);
        _page = page;
        _hasMore = items.length == _size;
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
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.toString())));
        }
        return;
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    }

    if (!mounted) return;

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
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
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PortalHeader(
              subtitle: 'بوابة المسؤول العام',
              icon: Icons.location_city,
            ),

            // هذه الشاشة تفتح عبر Navigator، لذلك نحتفظ بزر الرجوع.
            Row(
              children: [
                const Expanded(
                  child: AdminPageHeader(
                    'إدارة أنواع المشاكل',
                    'تابع أنواع المشاكل والبلاغات',
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: AppSpacing.page,
                  ),
                  child: IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back, color: AppColors.navy),
                    tooltip: 'رجوع',
                  ),
                ),
              ],
            ),

            _buildSearchBar(),

            const SizedBox(height: AppSpacing.md),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${types.length} نوع',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: AppFontSizes.bodySmall,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: _loading ? null : () => _load(),
                    icon: const Icon(Icons.refresh, color: AppColors.navy),
                    tooltip: 'تحديث',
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

            Expanded(child: _buildTypesList(types)),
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
                onChanged: (value) {
                  setState(() => _query = value.trim());
                },
                style: const TextStyle(fontSize: AppFontSizes.bodySmall),
                decoration: InputDecoration(
                  hintText: 'ابحث عن نوع مشكلة...',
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

  Widget _buildTypesList(List<ReportType> types) {
    final showEmpty = !_loading && _error == null && types.isEmpty;
    final canLoadMore =
        _hasMore && !_loading && _error == null && _types.isNotEmpty;

    return RefreshIndicator(
      onRefresh: () async {
        if (!_loading) await _load();
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.none,
          AppSpacing.page,
          AppSpacing.page,
        ),
        itemCount: types.length + (showEmpty ? 1 : 0) + (canLoadMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < types.length) {
            final type = types[index];

            return _ReportTypeCard(
              key: ValueKey(type.id),
              type: type,
              onEdit: _loading ? null : () => _edit(type),
            );
          }

          if (showEmpty && index == types.length) {
            return const Center(child: Text('لا توجد أنواع مشاكل مطابقة'));
          }

          return TextButton(
            onPressed: () => _load(next: true),
            child: const Text('عرض المزيد'),
          );
        },
      ),
    );
  }
}

class _ReportTypeCard extends StatelessWidget {
  const _ReportTypeCard({super.key, required this.type, required this.onEdit});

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
                child: GestureDetector(
                  onTap: onEdit,
                  child: Text(
                    type.name,
                    style: const TextStyle(
                      fontSize: AppFontSizes.subtitle,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ),

              if (type.code.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Container(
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: AppFontSizes.micro,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: AppSpacing.xs),

          if (type.description.isNotEmpty)
            Text(
              type.description,
              style: const TextStyle(
                fontSize: AppFontSizes.caption,
                color: AppColors.text,
              ),
            ),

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
                'تعديل النوع',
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
