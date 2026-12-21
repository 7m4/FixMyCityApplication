import 'package:material_ui/material_ui.dart';
import '../widgets/update_report_status_card.dart';
import '../../data/organization_report_repository.dart';
import '../widgets/report_action_fields.dart';
import '../../../../core/widgets/app_button.dart';
import '../../logic/controllers/report_action_rules.dart';
import '../../../../core/widgets/portal_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/employee_reports_data.dart';

class UpdateReportStatusScreen extends StatefulWidget {
  const UpdateReportStatusScreen({
    super.key,
    required this.report,
    required this.onSave,
    required this.onCancel,
    this.repository = const OrganizationReportRepository(),
  });

  final SampleReport report;
  final OrganizationReportRepository repository;
  final void Function(String status, String notes, String rejectionReason) onSave;
  final VoidCallback onCancel;

  @override
  State<UpdateReportStatusScreen> createState() =>
      _UpdateReportStatusScreenState();
}

class _UpdateReportStatusScreenState extends State<UpdateReportStatusScreen> {
  List<String> get _statuses => switch (widget.report.status) {
    'بانتظار الموافقة' => const ['جديد', 'مرفوض'],
    'جديد' => const ['قيد العمل', 'تم الحل', 'مرفوض'],
    'قيد العمل' => const ['تم الحل', 'مرفوض'],
    _ => const [],
  };

  String? _selectedStatus;
  final _notesController = TextEditingController();
  final _rejectionController = TextEditingController();
  bool _saving = false;

  bool _showRejectionError = false;

  bool get _requiresRejectionReason => ReportActionRules.requiresRejectionReason(_selectedStatus ?? '');

  @override
  void dispose() {
    _notesController.dispose();
    _rejectionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _selectedStatus == null) return;
    if (!ReportActionRules.validStatusReason(_selectedStatus!, _rejectionController.text)) {
      setState(() => _showRejectionError = true);
      return;
    }
    setState(() => _saving = true);
    try {
      final status = {'جديد': 1, 'قيد العمل': 3, 'تم الحل': 4, 'مرفوض': 5}[_selectedStatus]!;
      final notes = [_notesController.text.trim(),
        if (_requiresRejectionReason) _rejectionController.text.trim()]
        .where((value) => value.isNotEmpty).join('\n');
      await widget.repository.updateStatus(widget.report.id, status, notes);
      if (!mounted) return;
      widget.onSave(_selectedStatus!, _notesController.text.trim(),
        _requiresRejectionReason ? _rejectionController.text.trim() : '');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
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
                'تعديل حالة البلاغ',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'حدّث حالة البلاغ وأضف ملاحظات المعالجة',
                textAlign: TextAlign.right,
                style: TextStyle(color: AppColors.text, fontSize: 13),
              ),
              const SizedBox(height: 20),
              StatusReportCard(report: widget.report),
              const SizedBox(height: 20),
              ReportActionLabel('الحالة الجديدة'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
                hint: const Text('اختر الحالة الجديدة'),
                isExpanded: true,
                decoration: reportActionDecoration(),
                items: _statuses
                    .map(
                      (status) => DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      ),
                    )
                    .toList(),
                onChanged: _saving ? null : (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedStatus = value;
                    _showRejectionError = false;
                  });
                },
              ),
              const SizedBox(height: 7),
              const Text(
                'اختر الحالة المناسبة لسير معالجة البلاغ.',
                textAlign: TextAlign.right,
                style: TextStyle(color: AppColors.hint, fontSize: 12),
              ),
              const SizedBox(height: 20),
              ReportActionLabel('ملاحظات المعالجة'),
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                minLines: 3,
                maxLines: 4,
                textAlign: TextAlign.right,
                decoration: reportActionDecoration(
                  hint: 'أضف ملاحظات حول معالجة البلاغ...',
                ),
              ),
              if (_requiresRejectionReason) ...[
                const SizedBox(height: 20),
                ReportActionLabel('سبب الرفض *', color: AppColors.error),
                const SizedBox(height: 8),
                TextField(
                  controller: _rejectionController,
                  minLines: 2,
                  maxLines: 3,
                  textAlign: TextAlign.right,
                  onChanged: (_) {
                    if (_showRejectionError) {
                      setState(() => _showRejectionError = false);
                    }
                  },
                  decoration: reportActionDecoration(
                    hint: 'اكتب سبب رفض البلاغ...',
                    error: _showRejectionError,
                  ),
                ),
                if (_showRejectionError)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'يرجى إدخال سبب الرفض قبل الحفظ.',
                      textAlign: TextAlign.right,
                      style: TextStyle(color: AppColors.error, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 8),
                _notice(
                  'سبب الرفض إلزامي عند اختيار «مرفوض».',
                  icon: Icons.info_outline,
                  color: AppColors.error,
                ),
              ],
              const SizedBox(height: 14),
              _notice(
                'سيُرسل إشعار للمواطن عند حفظ التحديث.',
                icon: Icons.notifications_active_outlined,
                color: AppColors.primary,
              ),
              const SizedBox(height: 22),
              AppButton(label: 'حفظ تحديث الحالة',
                height: 50, isLoading: _saving, onPressed: _selectedStatus == null || _saving ? null : _save),
              const SizedBox(height: 8),
              AppButton(label: 'إلغاء', height: 48, outlined: true,
                onPressed: _saving ? null : widget.onCancel),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() => const PortalHeader(subtitle: 'بوابة مدير القسم');

  Widget _notice(
    String message, {
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              textAlign: TextAlign.right,
              style: TextStyle(color: color, fontSize: 12, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

}
