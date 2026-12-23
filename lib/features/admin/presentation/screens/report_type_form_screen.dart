// نموذج إضافة أو تعديل نوع المشكلة.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_application/features/admin/data/repositories/admin_repository.dart';
import 'package:fix_my_city_application/features/admin/logic/admin_form_rules.dart';
import 'package:fix_my_city_application/features/admin/presentation/widgets/report_type_preview.dart';

class ReportTypeFormScreen extends StatefulWidget {
  const ReportTypeFormScreen({super.key, this.existing, this.existingCodes = const {},
    this.repository = const AdminRepository()});
  final ReportType? existing;
  final Set<String> existingCodes;
  final AdminRepository repository;

  @override
  State<ReportTypeFormScreen> createState() => _ReportTypeFormScreenState();
}

class _ReportTypeFormScreenState extends State<ReportTypeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _code;
  late final TextEditingController _description;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _code = TextEditingController(text: widget.existing?.code ?? '');
    _description = TextEditingController(text: widget.existing?.description ?? '');
  }

  @override
  void dispose() {
    _name.dispose(); _code.dispose(); _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final normalized = AdminFormRules.normalizeCode(_code.text);
    final codes = widget.existingCodes.where((code) =>
      code.toUpperCase() != widget.existing?.code.toUpperCase()).toSet();
    final error = AdminFormRules.codeError(normalized, codes);
    if (error != null) { setState(() => _error = error); return; }
    setState(() { _saving = true; _error = null; });
    try {
      final existing = widget.existing;
      if (existing == null) {
        await widget.repository.createIssue(_name.text, normalized, _description.text);
      } else {
        await widget.repository.updateIssue(existing.id, _name.text, normalized, _description.text);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppHeader(title: widget.existing == null ? 'إضافة نوع بلاغ' : 'تعديل نوع البلاغ'),
    body: Form(key: _formKey, child: ListView(padding: const EdgeInsets.all(AppSpacing.gap18), children: [
      const Text('أدخل بيانات نوع البلاغ', style: TextStyle(color: AppColors.text)),
      const SizedBox(height: AppSpacing.gap18),
      TextFormField(controller: _name, enabled: !_saving, maxLength: 100,
        decoration: const InputDecoration(labelText: 'اسم نوع البلاغ'), validator: AdminFormRules.requiredField, onChanged: (_) => setState(() {})),
      const SizedBox(height: AppSpacing.gap14),
      TextFormField(controller: _code, enabled: !_saving, maxLength: 100, textCapitalization: TextCapitalization.characters,
        textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: 'الرمز التعريفي', hintText: 'ROAD_DAMAGE'),
        validator: AdminFormRules.requiredField),
      const SizedBox(height: AppSpacing.gap14),
      TextFormField(controller: _description, enabled: !_saving, maxLines: 3, maxLength: 500,
        decoration: const InputDecoration(labelText: 'الوصف'), validator: AdminFormRules.requiredField, onChanged: (_) => setState(() {})),
      const SizedBox(height: AppSpacing.gap18),
      ReportTypePreview(name: _name.text, description: _description.text),
      if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.error)),
      const SizedBox(height: AppSpacing.gap18),
      AppButton(onPressed: _saving ? null : _save, isLoading: _saving,
        label: widget.existing == null ? 'إضافة نوع البلاغ' : 'حفظ التعديلات'),
    ])),
  );
}
