import 'package:material_ui/material_ui.dart';
import '../widgets/transfer_report_card.dart';
import '../widgets/report_action_fields.dart';
import '../../../../core/widgets/app_button.dart';
import '../../logic/controllers/report_action_rules.dart';
import '../../../../core/widgets/portal_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/employee_reports_data.dart';

class TransferReportScreen extends StatefulWidget {
  const TransferReportScreen({
    super.key,
    required this.report,
    required this.onTransfer,
    required this.onCancel,
  });

  final SampleReport report;
  final void Function(String department, String reason, String notes) onTransfer;
  final VoidCallback onCancel;

  @override
  State<TransferReportScreen> createState() => _TransferReportScreenState();
}

class _TransferReportScreenState extends State<TransferReportScreen> {
  static const _departments = [
    'إدارة صيانة الطرق',
    'إدارة الأرصفة',
    'قسم الإنارة',
    'قسم النظافة',
  ];

  late String _selectedDepartment;
  final _reasonController = TextEditingController(
    text: 'يتطلب البلاغ تدخل فريق صيانة الطرق لمعاينة الحفرة وإصلاح طبقة الإسفلت.',
  );
  final _notesController = TextEditingController(
    text: 'يرجى إعطاء الأولوية للموقع لقربه من دوار الجيش.',
  );
  bool _showReasonError = false;

  @override
  void initState() {
    super.initState();
    _selectedDepartment = _departments.first;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _confirmTransfer() {
    final reason = _reasonController.text.trim();
    if (!ReportActionRules.validTransferReason(reason)) {
      setState(() => _showReasonError = true);
      return;
    }

    widget.onTransfer(
      _selectedDepartment,
      reason,
      _notesController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildHeader(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'تحويل البلاغ',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'وجّه البلاغ إلى القسم الأنسب لمعالجته',
                textAlign: TextAlign.right,
                style: TextStyle(color: AppColors.text, fontSize: 13),
              ),
              const SizedBox(height: 20),
              TransferReportCard(report: widget.report),
              const SizedBox(height: 20),
              ReportActionLabel('القسم المستلم *'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedDepartment,
                isExpanded: true,
                decoration: reportActionDecoration(),
                items: _departments
                    .map(
                      (department) => DropdownMenuItem(
                        value: department,
                        child: Text(department),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedDepartment = value);
                  }
                },
              ),
              const SizedBox(height: 7),
              const Text(
                'معالجة الحفر وأضرار الطرق والأرصفة',
                textAlign: TextAlign.right,
                style: TextStyle(color: AppColors.hint, fontSize: 12),
              ),
              const SizedBox(height: 20),
              ReportActionLabel('سبب التحويل *'),
              const SizedBox(height: 8),
              TextField(
                controller: _reasonController,
                minLines: 3,
                maxLines: 4,
                textAlign: TextAlign.right,
                onChanged: (_) {
                  if (_showReasonError) {
                    setState(() => _showReasonError = false);
                  }
                },
                decoration: reportActionDecoration(
                  hint: 'اكتب سبب تحويل البلاغ...',
                  error: _showReasonError,
                ),
              ),
              if (_showReasonError)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    'يرجى إدخال سبب التحويل قبل المتابعة.',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: AppColors.error, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 20),
              ReportActionLabel('ملاحظات إضافية (اختياري)'),
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                minLines: 2,
                maxLines: 3,
                textAlign: TextAlign.right,
                decoration: reportActionDecoration(
                  hint: 'أضف أي ملاحظات للقسم المستلم...',
                ),
              ),
              const SizedBox(height: 16),
              _notice(
                'سينتقل البلاغ إلى قائمة القسم المستلم، مع الاحتفاظ بسجل الإجراءات السابقة.',
              ),
              const SizedBox(height: 22),
              AppButton(label: 'تأكيد تحويل البلاغ',
                height: 50, onPressed: _confirmTransfer),
              const SizedBox(height: 8),
              AppButton(label: 'إلغاء', height: 48, outlined: true,
                onPressed: widget.onCancel),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() => const PortalHeader(subtitle: 'بوابة مدير القسم');

  Widget _notice(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.22),
        ),
      ),
      child: Text(
        message,
        textAlign: TextAlign.right,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          height: 1.5,
        ),
      ),
    );
  }
}
