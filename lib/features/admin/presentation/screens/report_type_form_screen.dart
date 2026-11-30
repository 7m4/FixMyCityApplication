import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/admin_models.dart';
import '../../logic/admin_form_rules.dart';
import '../widgets/report_type_preview.dart';
import '../../../../core/widgets/app_button.dart';

class ReportTypeFormScreen extends StatefulWidget {
  final Set<String> existingCodes;
  const ReportTypeFormScreen({super.key, required this.existingCodes});
  @override
  State<ReportTypeFormScreen> createState() => _ReportTypeFormScreenState();
}

class _ReportTypeFormScreenState extends State<ReportTypeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _description = TextEditingController();

  @override
  void dispose() {
    _name.dispose(); _code.dispose(); _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: const AppHeader(title: 'إضافة نوع بلاغ'),
      body: Form(key: _formKey, child: ListView(padding: const EdgeInsets.all(18), children: [
        const Text('أدخل بيانات نوع البلاغ الجديد', style: TextStyle(color: AppColors.text)),
        const SizedBox(height: 18),
        TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'اسم نوع البلاغ'), validator: AdminFormRules.requiredField, onChanged: (_) => setState(() {})),
        const SizedBox(height: 14),
        TextFormField(controller: _code, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'الرمز التعريفي', hintText: 'ROAD-POTHOLE'), validator: AdminFormRules.requiredField),
        const SizedBox(height: 14),
        TextFormField(controller: _description, maxLines: 3, decoration: const InputDecoration(labelText: 'الوصف'), validator: AdminFormRules.requiredField, onChanged: (_) => setState(() {})),
        const SizedBox(height: 18),
        ReportTypePreview(name: _name.text, description: _description.text),
        const SizedBox(height: 18),
        AppButton(onPressed: _save, label: 'إضافة نوع البلاغ'),
      ])),
    );


  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final normalized = AdminFormRules.normalizeCode(_code.text);
    final error = AdminFormRules.codeError(normalized, widget.existingCodes);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.pop(context, ReportType(_name.text.trim(), normalized, _description.text.trim()));
  }
}
