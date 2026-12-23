// عرض بلاغات المؤسسة مع الفلاتر والترقيم واختيار البلاغ.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/features/reports/data/repositories/report_repository.dart' as shared;
import 'package:fix_my_city_application/features/employee/data/organization_report_repository.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/features/reports/presentation/screens/report_details_screen.dart'
    as citizen;

class OrganizationReportsScreen extends StatefulWidget {
  const OrganizationReportsScreen({super.key});

  @override
  State<OrganizationReportsScreen> createState() =>
      _OrganizationReportsScreenState();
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'بلاغات المؤسسة',
                  style: TextStyle(fontSize: AppFontSizes.titleLarge, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
            ],
          ),
        ),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final status in <int?>[null, 0, 1, 3, 4, 5])
              ChoiceChip(
                label: Text(
                  status == null ? 'الكل' : shared.reportStatusLabel(status),
                ),
                selected: _status == status,
                onSelected: (_) {
                  _status = status;
                  _page = 1;
                  _load();
                },
              ),
          ],
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _reports,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: _load,
                    child: Text('${snapshot.error}\nإعادة المحاولة'),
                  ),
                );
              }
              final reports = snapshot.data ?? [];
              return Column(
                children: [
                  Expanded(
                    child: reports.isEmpty
                        ? const Center(child: Text('لا توجد بلاغات'))
                        : ListView.builder(
                            itemCount: reports.length,
                            itemBuilder: (context, index) {
                              final report = reports[index];
                              return Card(
                                child: ListTile(
                                  title: Text('${report['trackingNumber']}'),
                                  subtitle: Text(
                                    '${shared.reportStatusLabel(report['status'])}\n${report['createdAt'] ?? ''}',
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            OrganizationReportDetailsScreen(
                                              id: report['id'].toString(),
                                            ),
                                      ),
                                    );
                                    if (mounted) _load();
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: _page > 1
                            ? () {
                                _page--;
                                _load();
                              }
                            : null,
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Text('$_page'),
                      IconButton(
                        onPressed: reports.length == 20
                            ? () {
                                _page++;
                                _load();
                              }
                            : null,
                        icon: const Icon(Icons.arrow_forward),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class OrganizationReportDetailsScreen extends StatelessWidget {
  const OrganizationReportDetailsScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    const repository = OrganizationReportRepository();
    return citizen.ReportDetailsScreen(
      report: {'id': id},
      loadDetails: repository.details,
      loadHistory: repository.history,
    );
  }
}
