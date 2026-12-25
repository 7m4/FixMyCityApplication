// عرض سجل تغيرات الحالة المسترجع من الخادم.
import 'package:fix_my_city_application/core/widgets/status_chip.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';
import 'package:fix_my_city_application/features/reports/data/repositories/report_repository.dart';

class ReportHistoryScreen extends StatefulWidget {
  const ReportHistoryScreen({
    required this.report,
    super.key,
    this.loadHistory,
  });
  final Map<String, dynamic> report;
  final Future<List<Map<String, dynamic>>> Function(String)? loadHistory;
  @override
  State<ReportHistoryScreen> createState() => _ReportHistoryScreenState();
}

class _ReportHistoryScreenState extends State<ReportHistoryScreen> {
  late Future<List<Map<String, dynamic>>> _history;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final id = widget.report['id'].toString();
    _history =
        widget.loadHistory?.call(id) ?? const ReportRepository().getHistory(id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppHeader(title: 'سجل حالات البلاغ'),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: _history,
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
                  onPressed: () => setState(_load),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        }
        final records = snapshot.data ?? [];
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            Text(
              "رقم البلاغ# ${widget.report['trackingNumber'] ?? widget.report['id']}",
            ),
            const SizedBox(height: AppSpacing.gap15),
            if (records.isEmpty) const Text('لا توجد تحديثات للبلاغ'),
            for (final record in records)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.gap15),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(record['actionDate']?.toString() ?? '-'),
                      StatusChip(
                        status: reportStatusLabel(record['newStatus']),
                      ),
                      if (record['oldStatus'] != null)
                        Text(
                          'الحالة السابقة: ${reportStatusLabel(record['oldStatus'])}',
                        ),
                      const SizedBox(height: AppSpacing.between),
                      const Text('ملاحظات العملية'),
                      Text(
                        record['updateNotes']?.toString() ?? 'لا توجد ملاحظات',
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
