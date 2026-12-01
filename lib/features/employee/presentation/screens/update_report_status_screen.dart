import 'package:material_ui/material_ui.dart';
import '../widgets/update_report_status_card.dart';
import '../../../reports/data/repositories/report_repository.dart';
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
  });

  final SampleReport report;
  final void Function(String status, String notes, String rejectionReason) onSave;
  final VoidCallback onCancel;

  @override
  State<UpdateReportStatusScreen> createState() =>
      _UpdateReportStatusScreenState();
}

class _UpdateReportStatusScreenState extends State<UpdateReportStatusScreen> {
  static const _statuses = [
    'قيد العمل',
    'تم الحل',
    'مرفوض',
  ];

  late String _selectedStatus;
  final _notesController = TextEditingController();
  final _rejectionController = TextEditingController();
  Map<String, dynamic>? _serverReport;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  bool _showRejectionError = false;

  bool get _requiresRejectionReason => ReportActionRules.requiresRejectionReason(_selectedStatus);

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.report.status == 'بانتظار الموافقة'
        ? 'مرفوض'
        : widget.report.status;
    if (!_statuses.contains(_selectedStatus)) {
      _selectedStatus = _statuses.first;
    }
    _load();
  }

  @override
  void dispose() {
    _notesController.dispose();
    _rejectionController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      if (!RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}
    if (!ReportActionRules.validStatusReason(_selectedStatus, _rejectionController.text)) {
      setState(() => _showRejectionError = true);
      return;
    }
    setState(() => _saving = true);
    try {
      final status = {'قيد العمل': 3, 'تم الحل': 4, 'مرفوض': 5}[_selectedStatus]!;
      final notes = [_notesController.text.trim(),
        if (_requiresRejectionReason) _rejectionController.text.trim()]
        .where((value) => value.isNotEmpty).join('\n');
      await const ReportRepository().updateStatus(widget.report.id, status, notes);
      if (!mounted) return;
      widget.onSave(_selectedStatus, _notesController.text.trim(),
        _requiresRejectionReason ? _rejectionController.text.trim() : '');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_error!), TextButton(onPressed: _load, child: const Text('إعادة المحاولة')), TextButton(onPressed: widget.onCancel, child: const Text('إلغاء'))]));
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
              Text('رقم التتبع: ${_serverReport?['trackingNo'] ?? '-'}'),
              Text('الحالة الحالية: ${reportStatusLabel(_serverReport?['status'])}'),
              Text('التاريخ: ${_serverReport?['date'] ?? '-'}'),
              const SizedBox(height: 20),
              ReportActionLabel('الحالة الجديدة'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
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
                onChanged: (value) {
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
                height: 50, onPressed: _saving ? () {} : _save),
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
).hasMatch(widget.report.id)) {
        throw StateError('هذا بلاغ تجريبي وليس بلاغاً من الخادم.');
      }
      final data = await const ReportRepository().getStatusForEdit(widget.report.id);
      if (!mounted) return;
      setState(() {
        _serverReport = data;
        final label = reportStatusLabel(data['status']);
        _selectedStatus = label == 'قيد التنفيذ' ? 'قيد العمل' :
            (_statuses.contains(label) ? label : _statuses.first);
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _save() async {
    if (_saving || _serverReport == null) return;
    if (!ReportActionRules.validStatusReason(_selectedStatus, _rejectionController.text)) {
      setState(() => _showRejectionError = true);
      return;
    }
    widget.onSave(
      _selectedStatus,
      _notesController.text.trim(),
      _requiresRejectionReason ? _rejectionController.text.trim() : '',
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
                onChanged: (value) {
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
                height: 50, onPressed: _save),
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
