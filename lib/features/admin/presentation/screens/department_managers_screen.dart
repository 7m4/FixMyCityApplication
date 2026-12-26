// عرض المسؤول الحالي وإتاحة إلغاء تعيينه باستخدام endpoints الموجودة.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_application/repositories/admin_repository.dart';

class DepartmentManagersScreen extends StatefulWidget {
  const DepartmentManagersScreen({
    super.key,
    required this.department,
    this.repository = const AdminRepository(),
  });

  final Department department;
  final AdminRepository repository;

  @override
  State<DepartmentManagersScreen> createState() =>
      _DepartmentManagersScreenState();
}

class _DepartmentManagersScreenState extends State<DepartmentManagersScreen> {
  late Future<OrganizationManager?> _manager;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _manager = widget.repository.getManager(widget.department.id);
  }

  Future<void> _remove(OrganizationManager manager) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء تعيين المسؤول'),
        content: Text('هل تريد إلغاء تعيين ${manager.fullName} من هذه المؤسسة؟'),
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

    if (!mounted || confirmed != true || _saving) return;

    setState(() => _saving = true);
    try {
      await widget.repository.removeManager(
        widget.department.id,
        manager.userId,
      );
      if (!mounted) return;
      setState(_reload);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إلغاء تعيين المسؤول.')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppHeader(title: 'مسؤول المؤسسة'),
      body: FutureBuilder<OrganizationManager?>(
        future: _manager,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(snapshot.error.toString()),
                  TextButton(
                    onPressed: () => setState(_reload),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          final manager = snapshot.data;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.page),
            children: [
              Text(
                widget.department.name,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (manager == null)
                const _ManagerMessage(
                  message: 'لم يتم تعيين مسؤول لهذه المؤسسة.',
                )
              else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          manager.fullName,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (manager.phoneNumber != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            manager.phoneNumber!,
                            textAlign: TextAlign.right,
                          ),
                        ],
                        if (manager.email != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            manager.email!,
                            textAlign: TextAlign.right,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        OutlinedButton.icon(
                          onPressed: _saving ? null : () => _remove(manager),
                          icon: const Icon(Icons.person_remove_outlined),
                          label: const Text('إلغاء تعيين المسؤول'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (_saving) const LinearProgressIndicator(),
              const SizedBox(height: AppSpacing.md),
              const _ManagerMessage(
                message:
                    'تعيين مسؤول جديد غير متاح حالياً من التطبيق؛ لأن Backend لا يوفّر بعد واجهة البحث عن المستخدم بالرقم الوطني. لم نربط هذه الصفحة بمسار غير موجود.',
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ManagerMessage extends StatelessWidget {
  const _ManagerMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Text(
      message,
      textAlign: TextAlign.right,
      style: const TextStyle(color: AppColors.text, height: 1.5),
    ),
  );
}
