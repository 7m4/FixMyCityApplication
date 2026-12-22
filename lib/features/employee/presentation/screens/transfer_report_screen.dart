// اختيار الجهة والنوع والسبب ثم طلب تحويل البلاغ.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';
import 'package:fix_my_city_application/features/employee/data/employee_reports_data.dart';
import 'package:fix_my_city_application/features/employee/logic/controllers/report_action_rules.dart';
import 'package:fix_my_city_application/features/employee/presentation/widgets/report_action_fields.dart';
import 'package:fix_my_city_application/features/employee/presentation/widgets/transfer_report_card.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';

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
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.gap22, AppSpacing.md, AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'تحويل البلاغ',
                textAlign: TextAlign.right,
                style: AppTextStyles.screenTitle,
              ),
              const SizedBox(height: AppSpacing.gap5),
              const Text(
                'وجّه البلاغ إلى القسم الأنسب لمعالجته',
                textAlign: TextAlign.right,
                style: TextStyle(color: AppColors.text, fontSize: AppFontSizes.hint),
              ),
              const SizedBox(height: AppSpacing.page),
              TransferReportCard(report: widget.report),
              const SizedBox(height: AppSpacing.page),
              ReportActionLabel('القسم المستلم *'),
              const SizedBox(height: AppSpacing.sm),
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
                const SizedBox(height: AppSpacing.between),
                ReportActionLabel('نوع المشكلة *'),
                const SizedBox(height: AppSpacing.sm),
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
              const SizedBox(height: AppSpacing.page),
              ReportActionLabel('سبب التحويل *'),
              const SizedBox(height: AppSpacing.sm),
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
                  padding: EdgeInsets.only(top: AppSpacing.gap6),
                  child: Text(
                    'يرجى إدخال سبب التحويل قبل المتابعة.',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: AppColors.error, fontSize: AppFontSizes.caption),
                  ),
                ),
              const SizedBox(height: AppSpacing.page),
              ReportActionLabel('ملاحظات إضافية (اختياري)'),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _notesController,
                minLines: 2,
                maxLines: 3,
                textAlign: TextAlign.right,
                decoration: reportActionDecoration(
                  hint: 'أضف أي ملاحظات للقسم المستلم...',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _notice(
                'سينتقل البلاغ إلى قائمة القسم المستلم، مع الاحتفاظ بسجل الإجراءات السابقة.',
              ),
              const SizedBox(height: AppSpacing.gap22),
              AppButton(
                label: 'تأكيد تحويل البلاغ',
                height: AppSizes.size50,
                isLoading: _saving,
                onPressed: _selectedDepartment == null || _selectedIssue == null
                    ? null
                    : _confirmTransfer,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'إلغاء',
                height: AppSizes.size48,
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
      padding: const EdgeInsets.all(AppSpacing.between),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.22)),
      ),
      child: Text(
        message,
        textAlign: TextAlign.right,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: AppFontSizes.caption,
          height: 1.5,
        ),
      ),
    );
  }
}
