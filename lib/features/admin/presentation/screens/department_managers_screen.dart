import 'package:fix_my_city_application/core/repositories/admin_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';

import 'package:fix_my_city_application/core/models/admin_models.dart';

class DepartmentManagersScreen extends StatefulWidget {
  final Department? department;
  final AdminRepository repository;

  final Future<OrganizationManager?> Function(String) searchUser;

  final List<OrganizationManager> selectedManagers;

  const DepartmentManagersScreen({
    super.key,
    this.department,
    this.repository = const AdminRepository(),
    required this.searchUser,
    this.selectedManagers = const [],
  });

  @override
  State<DepartmentManagersScreen> createState() =>
      _DepartmentManagersScreenState();
}

class _DepartmentManagersScreenState extends State<DepartmentManagersScreen> {
  final _nationalId = TextEditingController();

  OrganizationManager? _foundUser;

  final _managers = <OrganizationManager>[];

  bool _loading = false;
  bool _searching = false;
  bool _saving = false;
  bool _loadFailed = false;

  String? _error;

  bool get _busy => _loading || _searching || _saving;

  @override
  void initState() {
    super.initState();

    _managers.addAll(widget.selectedManagers);

    _loadManagers();
  }

  @override
  void dispose() {
    _nationalId.dispose();
    super.dispose();
  }

  Future<void> _loadManagers() async {
    final department = widget.department;

    if (department == null) return;

    setState(() {
      _loading = true;
      _loadFailed = false;
      _error = null;
    });

    try {
      final managers = await widget.repository.getManagers(department.id);

      if (!mounted) return;

      setState(() {
        _managers
          ..clear()
          ..addAll(managers);
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadFailed = true;
          _error = error.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _search() async {
    if (_busy) return;

    final nationalId = _nationalId.text.trim();

    if (nationalId.length != 9) {
      setState(() {
        _foundUser = null;
        _error = 'أدخل الرقم الوطني كاملاً';
      });
      return;
    }

    setState(() {
      _searching = true;
      _foundUser = null;
      _error = null;
    });

    try {
      final user = await widget.searchUser(nationalId);

      if (!mounted) return;

      setState(() {
        _foundUser = user;

        if (user == null) {
          _error = 'لم يتم العثور على المستخدم';
        }
      });
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _searching = false);
      }
    }
  }

  Future<void> _assignManager() async {
    final user = _foundUser;

    if (user == null || _busy || _loadFailed) return;
    if (_managers.any((manager) => manager.userId == user.userId)) {
      setState(() => _error = 'هذا المستخدم مضاف بالفعل.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final department = widget.department;

      if (department != null) {
        await widget.repository.addManager(department.id, user.userId);
      }

      if (!mounted) return;

      setState(() {
        _managers.add(user);
        _foundUser = null;
        _nationalId.clear();
      });
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _removeManager(OrganizationManager manager) async {
    if (_busy || _loadFailed) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('إلغاء التعيين'),
          content: Text('هل تريد إلغاء تعيين ${manager.fullName}؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('تأكيد'),
            ),
          ],
        ),
      );

      if (!mounted || confirmed != true) return;

      final department = widget.department;

      if (department != null) {
        await widget.repository.removeManager(department.id, manager.userId);
      }

      if (!mounted) return;

      setState(() {
        _managers.removeWhere((item) => item.userId == manager.userId);
      });
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: const AppHeader(title: 'إدارة المسؤولين'),

      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          const Text(
            'تعيين مسؤول جديد',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: AppFontSizes.subtitleLarge,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          const Text(
            'ابحث عن المستخدم باستخدام الرقم الوطني',
            style: TextStyle(color: AppColors.text),
          ),

          const SizedBox(height: AppSpacing.md),

          TextField(
            controller: _nationalId,
            enabled: !_busy,
            keyboardType: TextInputType.number,
            maxLength: 9,

            inputFormatters: [FilteringTextInputFormatter.digitsOnly],

            onChanged: (_) {
              setState(() {
                _foundUser = null;
                _error = null;
              });
            },

            decoration: const InputDecoration(
              labelText: 'الرقم الوطني',
              hintText: 'أدخل الرقم الوطني كاملاً',
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          AppButton(
            label: 'بحث عن المستخدم',
            isLoading: _searching,
            onPressed: _busy ? null : _search,
          ),

          if (_foundUser != null) ...[
            const SizedBox(height: AppSpacing.md),
            _buildSearchResult(_foundUser!),
          ],

          const SizedBox(height: AppSpacing.lg),

          const Divider(),

          const SizedBox(height: AppSpacing.md),

          const Text(
            'المسؤولون الحاليون',
            style: TextStyle(
              fontSize: AppFontSizes.subtitleLarge,
              color: AppColors.navy,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_loadFailed)
            TextButton(
              onPressed: _busy ? null : _loadManagers,
              child: const Text('إعادة تحميل المسؤولين'),
            )
          else if (_managers.isEmpty)
            const Text('لا يوجد مسؤول معين حالياً')
          else
            for (final manager in _managers) _buildManagerCard(manager),

          if (_error != null) ...[
            const SizedBox(height: AppSpacing.md),

            Text(_error!, style: const TextStyle(color: AppColors.error)),
          ],

          if (widget.department == null) ...[
            const SizedBox(height: AppSpacing.lg),

            AppButton(
              label: 'حفظ الاختيار',
              isLoading: false,
              onPressed: _busy
                  ? null
                  : () => Navigator.pop(
                      context,
                      List<OrganizationManager>.of(_managers),
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchResult(OrganizationManager user) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('نتيجة البحث'),

          const SizedBox(height: AppSpacing.sm),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline, color: AppColors.primary),
            title: Text(
              user.fullName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
          ),

          AppButton(
            label: 'تعيين مسؤول',
            isLoading: _saving,
            onPressed: _busy || _loadFailed ? null : _assignManager,
          ),
        ],
      ),
    );
  }

  Widget _buildManagerCard(OrganizationManager manager) {
    return Card(
      color: AppColors.white,
      elevation: 0,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: const BorderSide(color: AppColors.border),
      ),

      child: ListTile(
        leading: const Icon(Icons.person_outline, color: AppColors.primary),

        title: Text(
          manager.fullName,
          style: const TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.bold,
          ),
        ),

        trailing: TextButton(
          onPressed: _busy || _loadFailed
              ? null
              : () => _removeManager(manager),

          style: TextButton.styleFrom(foregroundColor: AppColors.error),

          child: const Text('إلغاء التعيين'),
        ),
      ),
    );
  }
}
