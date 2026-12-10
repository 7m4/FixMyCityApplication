import 'package:material_ui/material_ui.dart';
import '../../../reports/data/repositories/report_repository.dart' as shared;
import '../../data/organization_report_repository.dart';
import '../../../reports/presentation/screens/report_details_screen.dart' as citizen;

class OrganizationReportsScreen extends StatefulWidget {
  const OrganizationReportsScreen({super.key});

  @override
  State<OrganizationReportsScreen> createState() => _OrganizationReportsScreenState();
}

class _OrganizationReportsScreenState extends State<OrganizationReportsScreen> {
  final _repository = const OrganizationReportRepository();
  int _page = 1;
  int? _status;
  late Future<List<Map<String, dynamic>>> _reports;

  @override
  void initState() {
    super.initState();
    _reports = _repository.list();
  }

  void _load() {
    setState(() => _reports = _repository.list(page: _page, status: _status));
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(padding: const EdgeInsets.all(16), child: Row(children: [
        const Expanded(child: Text('بلاغات المؤسسة', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ])),
      Wrap(spacing: 8, children: [
        for (final status in <int?>[null, 0, 1, 3, 4, 5])
          ChoiceChip(label: Text(status == null ? 'الكل' : shared.reportStatusLabel(status)), selected: _status == status, onSelected: (_) {
            _status = status;
            _page = 1;
            _load();
          }),
      ]),
      Expanded(child: FutureBuilder<List<Map<String, dynamic>>>(future: _reports, builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return Center(child: TextButton(onPressed: _load, child: Text('${snapshot.error}\nإعادة المحاولة')));
        final reports = snapshot.data ?? [];
        return Column(children: [
          Expanded(child: reports.isEmpty ? const Center(child: Text('لا توجد بلاغات')) : ListView.builder(itemCount: reports.length, itemBuilder: (context, index) {
            final report = reports[index];
            return Card(child: ListTile(title: Text('${report['trackingNumber']}'), subtitle: Text('${shared.reportStatusLabel(report['status'])}\n${report['createdAt'] ?? ''}'), trailing: const Icon(Icons.chevron_right), onTap: () async {
              await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => OrganizationReportDetailsScreen(id: report['id'].toString())));
              if (mounted) _load();
            }));
          })),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(onPressed: _page > 1 ? () { _page--; _load(); } : null, icon: const Icon(Icons.arrow_back)),
            Text('$_page'),
            IconButton(onPressed: reports.length == 20 ? () { _page++; _load(); } : null, icon: const Icon(Icons.arrow_forward)),
          ]),
        ]);
      })),
    ]);
  }
}

class OrganizationReportDetailsScreen extends StatefulWidget {
  const OrganizationReportDetailsScreen({super.key, required this.id});
  final String id;

  @override
  State<OrganizationReportDetailsScreen> createState() => _OrganizationReportDetailsScreenState();
}

class _OrganizationReportDetailsScreenState extends State<OrganizationReportDetailsScreen> {
  final _repository = const OrganizationReportRepository();
  late Future<Map<String, dynamic>> _details;
  late Future<List<Map<String, dynamic>>> _history;
  late Future<List<Map<String, dynamic>>> _duplicates;
  late Future<List<Map<String, dynamic>>> _potential;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _details = _repository.details(widget.id);
    _history = _repository.history(widget.id);
    _duplicates = _repository.duplicates(widget.id);
    _potential = _repository.potentialDuplicates(widget.id);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      setState(_reload);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الطلب')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _notes(String title) async {
    var value = '';
    return showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(maxLength: 900, onChanged: (text) => value = text, decoration: const InputDecoration(labelText: 'السبب')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        TextButton(onPressed: () { if (value.trim().isNotEmpty) Navigator.pop(context, value.trim()); }, child: const Text('تأكيد')),
      ],
    ));
  }

  Widget _section(String title, Future<List<Map<String, dynamic>>> future, Widget Function(Map<String, dynamic>) item) {
    return Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      FutureBuilder<List<Map<String, dynamic>>>(future: future, builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return const LinearProgressIndicator();
        if (snapshot.hasError) return Text('${snapshot.error}');
        final rows = snapshot.data ?? [];
        return rows.isEmpty ? const Text('لا توجد بيانات') : Column(children: rows.map(item).toList());
      }),
    ])));
  }

  Future<void> _open(String id, {bool review = false}) async {
    final changed = await Navigator.push<bool>(context, MaterialPageRoute<bool>(
      builder: (_) => citizen.ReportDetailsScreen(
        report: {'id': id},
        loadDetails: _repository.details,
        loadHistory: _repository.history,
        onConfirmDuplicate: review ? () => _repository.review(widget.id, id, true) : null,
        onRejectDuplicate: review ? () => _repository.review(widget.id, id, false) : null,
      ),
    ));
    if (mounted && changed == true) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('تفاصيل البلاغ'), actions: [IconButton(onPressed: _busy ? null : () => setState(_reload), icon: const Icon(Icons.refresh))]),
      body: FutureBuilder<Map<String, dynamic>>(future: _details, builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
        final report = snapshot.data!;
        return ListView(padding: const EdgeInsets.all(16), children: [
          if (_busy) const LinearProgressIndicator(),
          Text('${report['trackingNumber']}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(shared.reportStatusLabel(report['status'])),
          Text('${report['issueTypeName'] ?? ''} · ${report['organizationName'] ?? ''}'),
          Text('${report['description'] ?? ''}'),
          Text('${report['latitude']}, ${report['longitude']}'),
          Text('${report['createdAt'] ?? ''}'),
          _section('سجل البلاغ', _history, (row) => ListTile(title: Text(shared.reportStatusLabel(row['newStatus'])), subtitle: Text('${row['actionDate']}\n${row['updateNotes'] ?? ''}'))),
          _section('البلاغات المكررة', _duplicates, (row) => ListTile(title: Text('${row['trackingNumber']}'), onTap: () => _open(row['id'].toString()), trailing: TextButton(onPressed: _busy ? null : () async {
            final notes = await _notes('سبب فك الارتباط');
            if (notes != null && mounted) await _run(() => _repository.unlink(row['id'].toString(), notes));
          }, child: const Text('فك الارتباط')))),
          _section('البلاغات المحتمل تكرارها', _potential, (row) => ListTile(
            title: Text('${row['trackingNumber']}'),
            subtitle: Text('${row['createdAt'] ?? ''}'),
            onTap: _busy ? null : () => _open(row['id'].toString(), review: true),
          )),
        ]);
      }),
    );
  }
}
