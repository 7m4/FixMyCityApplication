import 'package:material_ui/material_ui.dart';

import '../widgets/transfer_report_card.dart';
import '../widgets/report_action_fields.dart';
import '../../../../core/widgets/app_button.dart';
import '../../logic/controllers/report_action_rules.dart';
import '../../../../core/widgets/portal_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/employee_reports_data.dart';
import '../../../report_creation/data/models/creation_options.dart';

class TransferReportScreen extends StatefulWidget {
  const TransferReportScreen({
    super.key,
    required this.report,
    required this.options,
    required this.onTransfer,
    required this.onCancel,
  });

  final SampleReport report;
  final CreationOptions options;
  final Future<void> Function(int organizationId, int issueTypeId, String notes)
  onTransfer;
  final VoidCallback onCancel;

  @override
  State<TransferReportScreen> createState() => _TransferReportScreenState();
}

class _TransferReportScreenState extends State<TransferReportScreen> {
  int? _selectedDepartment;
  int? _selectedIssue;
  bool _saving = false;
  bool _showReasonError = false;
  final _reasonController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _confirmTransfer() async {
    final organization = _selectedDepartment;
    final issue = _selectedIssue;
    if (_saving || organization == null || issue == null) return;
    final reason = _reasonController.text.trim();
    if (!ReportActionRules.validTransferReason(reason)) {
      setState(() => _showReasonError = true);
      return;
    }
    final notes = [
      reason,
      _notesController.text.trim(),
    ].where((value) => value.isNotEmpty).join('\n');
    if (notes.length > 1000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('السبب والملاحظات يجب ألا تتجاوز 1000 حرف.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.onTransfer(organization, issue, notes);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
              DropdownButtonFormField<int>(
                initialValue: _selectedDepartment,
                isExpanded: true,
                decoration: reportActionDecoration(),
                items: widget.options.organizations
                    .map(
                      (org) => DropdownMenuItem(
                        value: org.id,
                        child: Text(org.name),
                      ),
                    )
                    .toList(),
                onChanged: _saving
                    ? null
                    : (id) => setState(() {
                        _selectedDepartment = id;
                        _selectedIssue = null;
                      }),
              ),
              if (_selectedDepartment != null) ...[
                const SizedBox(height: 12),
                ReportActionLabel('نوع المشكلة *'),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  key: ValueKey(_selectedDepartment),
                  initialValue: _selectedIssue,
                  isExpanded: true,
                  decoration: reportActionDecoration(),
                  items: widget.options.issues
                      .where(
                        (item) => item.organizationId == _selectedDepartment,
                      )
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(item.name),
                        ),
                      )
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (id) => setState(() {
                          _selectedIssue = id;
                        }),
                ),
              ],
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
              AppButton(
                label: 'تأكيد تحويل البلاغ',
                height: 50,
                isLoading: _saving,
                onPressed: _selectedDepartment == null || _selectedIssue == null
                    ? null
                    : _confirmTransfer,
              ),
              const SizedBox(height: 8),
              AppButton(
                label: 'إلغاء',
                height: 48,
                outlined: true,
                onPressed: _saving ? null : widget.onCancel,
              ),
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
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.22)),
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
