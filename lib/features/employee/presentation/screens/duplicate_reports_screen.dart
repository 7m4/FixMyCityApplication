// مراجعة البلاغات المحتمل تكرارها أو المرتبطة، وتحديث العلاقة باستخدام Repository.
import 'package:material_ui/material_ui.dart';
import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/models/employee_report.dart';
import 'package:fix_my_city_application/core/repositories/organization_report_repository.dart';
import 'package:fix_my_city_application/core/repositories/report_repository.dart' as shared;
import 'package:fix_my_city_application/features/reports/presentation/screens/report_details_screen.dart' as citizen;
import 'package:fix_my_city_application/features/employee/presentation/widgets/duplicate_report_cards.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';

/// The opened report is the possible child; candidate IDs are older parents.
/// All decisions are persisted by the server, never by editing local samples.
class DuplicateReportsScreen extends StatefulWidget {
  const DuplicateReportsScreen({
    super.key, required this.report,
    this.repository = const OrganizationReportRepository(),
  });

  final EmployeeReport report;
  final OrganizationReportRepository repository;

  @override
  State<DuplicateReportsScreen> createState() => _DuplicateReportsScreenState();
}

class _DuplicateReportsScreenState extends State<DuplicateReportsScreen> {
  late Future<_DuplicateData> _data;
  bool _busy = false;
  var _actionError = '';

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _data = _fetch();

  Future<_DuplicateData> _fetch() async {
    final repo = widget.repository;
    final details = await repo.details(widget.report.id);
    final parentId = details['linkedToReportId']?.toString();
    final parent = parentId != null && parentId.isNotEmpty
        ? await repo.details(parentId) : null;
    // The server rejects GET /duplicates for a linked child. Only a primary
    // report has child reports; for a linked report show its parent instead.
    final children = parent == null ? await repo.duplicates(widget.report.id) : <Map<String, dynamic>>[];
    final currentStatus = shared.reportStatusLabel(details['status']);
    final potential = parent == null && children.isEmpty && currentStatus == 'جديد'
        ? await repo.potentialDuplicates(widget.report.id) : <Map<String, dynamic>>[];
    return _DuplicateData(details, parent, children, potential);
  }

  EmployeeReport _candidate(Map<String, dynamic> row) => EmployeeReport(
    id: row['id'].toString(), trackingNumber: row['trackingNumber']?.toString(),
    title: row['issueTypeName']?.toString() ?? 'بلاغ رقم ${row['trackingNumber']}',
    description: row['description']?.toString() ?? '',
    location: row['latitude'] == null ? 'افتح التفاصيل لعرض الموقع' : '${row['latitude']}, ${row['longitude']}', landmark: row['landmark']?.toString() ?? 'غير متاح',
    date: row['createdAt']?.toString() ?? '', category: '', latitude: double.tryParse(row['latitude']?.toString() ?? ''), longitude: double.tryParse(row['longitude']?.toString() ?? ''),
    status: shared.reportStatusLabel(row['status']), department: '',
  );

  Future<void> _open(Map<String, dynamic> row, {bool review = false}) async {
    final id = row['id'].toString();
    final result = await Navigator.push<bool>(context, MaterialPageRoute(
      builder: (_) => citizen.ReportDetailsScreen(
        report: {'id': id},
        loadDetails: widget.repository.details,
        loadHistory: widget.repository.history,
        onConfirmDuplicate: !review ? null : () => widget.repository.review(widget.report.id, id, true),
        onRejectDuplicate: !review ? null : () => widget.repository.review(widget.report.id, id, false),
      ),
    ));
    if (!mounted || result != true) return;
    setState(() {
      _reload();
    });
  }

  Future<void> _unlink(Map<String, dynamic> row) async {
    if (_busy) return;
    String notes = '';
    final reason = await showDialog<String>(context: context, builder: (ctx) =>
      StatefulBuilder(builder: (ctx, update) => AlertDialog(
        title: const Text('فك ارتباط البلاغ'),
        content: TextField(
          autofocus: true, maxLength: 1000, maxLines: 3,
          decoration: const InputDecoration(labelText: 'سبب فك الارتباط *'),
          onChanged: (value) => update(() => notes = value.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(onPressed: notes.isEmpty ? null : () => Navigator.pop(ctx, notes),
            child: const Text('فك الارتباط')),
        ],
      )),
    );
    if (!mounted || reason == null) return;
    setState(() { _busy = true; _actionError = ''; });
    try {
      await widget.repository.unlink(row['id'].toString(), reason);
      if (!mounted) return;
      setState(_reload);
    } catch (error) {
      if (mounted) setState(() => _actionError = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _canUnlink(Map<String, dynamic> row) =>
      !const ['تم الحل', 'مرفوض'].contains(shared.reportStatusLabel(row['status']));

  Widget _linkedTile(Map<String, dynamic> row, {bool isParent = false, Map<String, dynamic>? current}) {
    final unlinkRow = isParent ? current! : row;
    return Card(child: Column(children: [
      ListTile(
        title: Text(row['trackingNumber']?.toString() ?? ''),
        subtitle: Text(shared.reportStatusLabel(row['status'])),
        trailing: const Icon(Icons.chevron_left),
        onTap: _busy ? null : () => _open(row),
      ),
      if (_canUnlink(unlinkRow))
        TextButton.icon(onPressed: _busy ? null : () => _unlink(unlinkRow),
          icon: const Icon(Icons.link_off), label: const Text('فك الارتباط')),
    ]));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('إدارة البلاغات المكررة')),
      body: FutureBuilder<_DuplicateData>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(snapshot.error?.toString() ?? 'تعذر تحميل البلاغات'),
              TextButton(onPressed: () => setState(_reload), child: const Text('إعادة المحاولة')),
            ]));
          }
          final data = snapshot.data!;
          return ListView(padding: const EdgeInsets.all(AppSpacing.md), children: [
            PrimaryDuplicateReportCard(primaryReport: _candidate(data.details)),
            if (_busy) const LinearProgressIndicator(),
            if (_actionError.isNotEmpty) Text(_actionError, style: const TextStyle(color: AppColors.error)),
            const SizedBox(height: AppSpacing.gap18),
            if (data.parent != null) ...[
              const Text('البلاغ الأساسي المرتبط', style: TextStyle(fontWeight: FontWeight.bold, fontSize: AppFontSizes.subtitle)),
              _linkedTile(data.parent!, isParent: true, current: data.details),
            ],
            const Text('البلاغات المرتبطة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: AppFontSizes.subtitle)),
            if (data.children.isEmpty) const Text('لا توجد بلاغات مرتبطة.')
            else for (final child in data.children) _linkedTile(child),
            const SizedBox(height: AppSpacing.page),
            if (data.parent == null && data.children.isEmpty && shared.reportStatusLabel(data.details['status']) == 'جديد') ...[
              const Text('بلاغات محتمل تكرارها', style: TextStyle(fontWeight: FontWeight.bold, fontSize: AppFontSizes.subtitle)),
              const Text('راجع البلاغ الأقدم أولاً قبل ربط البلاغ الحالي به.'),
              if (data.potential.isEmpty) const Text('لا توجد بلاغات محتمل تكرارها.')
              else for (final candidate in data.potential)
                CandidateDuplicateReportCard(report: _candidate(candidate),
                  onReviewReport: (_) => _open(candidate, review: true)),
            ],
          ]);
        },
      ),
  );
}

class _DuplicateData {
  const _DuplicateData(this.details, this.parent, this.children, this.potential);
  final Map<String, dynamic> details;
  final Map<String, dynamic>? parent;
  final List<Map<String, dynamic>> children;
  final List<Map<String, dynamic>> potential;
}
