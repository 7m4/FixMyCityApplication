import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';

import '../widgets/employee_account_panel.dart';
import '../../data/employee_reports_data.dart';
import '../../data/organization_report_repository.dart';
import '../../../reports/data/repositories/report_repository.dart' as shared;
import '../../../../core/theme/app_colors.dart';
import 'manager_dashboard_screen.dart';
import 'report_details_screen.dart';
import 'transfer_report_screen.dart';

class EmployeeShell extends StatefulWidget {
  const EmployeeShell({super.key});

  @override
  State<EmployeeShell> createState() => _EmployeeShellState();
}

class _EmployeeShellState extends State<EmployeeShell> {
  int _tab = 0;
  SampleReport? _selectedReport;
  Map<String, dynamic>? _selectedDetails;
  bool _openingTransfer = false;
  int? _statusFilter;

  final _repository = const OrganizationReportRepository();
  final List<SampleReport> _reports = [];
  bool _loading = true;
  String? _error;
  int _page = 1;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  SampleReport _fromJson(
    Map<String, dynamic> row, {
    List<String> history = const [],
  }) {
    final label = shared.reportStatusLabel(row['status']);
    return SampleReport(
      id: row['id'].toString(),
      trackingNumber: row['trackingNumber']?.toString(),
      title: (row['issueTypeName'] ?? 'بلاغ رقم ${row['trackingNumber']}')
          .toString(),
      description: (row['description'] ?? '').toString(),
      location: row['latitude'] == null
          ? 'غير متاح'
          : '${row['latitude']}, ${row['longitude']}',
      area: 'غير محدد',
      landmark: 'غير متاح',
      date: (row['createdAt'] ?? '').toString(),
      category: (row['issueTypeName'] ?? row['issueType'] ?? '').toString(),
      mapX: 0,
      mapY: 0,
      status: label == 'قيد التنفيذ' ? 'قيد العمل' : label,
      department: row['organizationName'] is String
          ? row['organizationName'] as String
          : 'المؤسسة الحالية',
      lastUpdated: (row['updatedAt'] ?? '').toString(),
      actionHistory: List.of(history),
    );
  }

  Future<void> _loadReports({bool next = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = next ? _page + 1 : 1;
      final rows = await _repository.list(page: page, status: _statusFilter);
      if (!mounted) return;
      setState(() {
        if (!next) _reports.clear();
        _reports.addAll(rows.map((row) => _fromJson(row)));
        _page = page;
        _hasMore = rows.length == 20;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openReport(SampleReport report) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await _repository.details(report.id);
      final history = await _repository.history(report.id);
      if (!mounted) return;
      setState(() {
        _selectedReport = _fromJson(
          detail,
          history: history
              .map(
                (row) =>
                    '${row['actionDate']} · ${shared.reportStatusLabel(row['newStatus'])} · ${row['updateNotes'] ?? ''}',
              )
              .toList(),
        );
        _selectedDetails = detail;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openTransfer(SampleReport report) async {
    if (_openingTransfer) return;
    setState(() => _openingTransfer = true);
    try {
      final row = _selectedDetails ?? await _repository.details(report.id);
      final lat = double.tryParse('${row['latitude']}');
      final lon = double.tryParse('${row['longitude']}');
      if (lat == null ||
          lon == null ||
          !lat.isFinite ||
          !lon.isFinite ||
          lat.abs() > 90 ||
          lon.abs() > 180) {
        throw StateError('إحداثيات البلاغ غير متاحة.');
      }
      final options = await const shared.ReportRepository().getCreationOptions(
        LatLng(lat, lon),
      );
      final destinations = options.forTransfer(
        currentOrganizationId: int.tryParse('${row['organizationId']}'),
        currentOrganizationName: row['organizationName']?.toString(),
      );
      if (!mounted || _selectedReport?.id != report.id) return;
      if (destinations.organizations.isEmpty) {
        throw StateError('لا توجد أقسام أخرى متاحة للتحويل في موقع البلاغ.');
      }
      final saved = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => Scaffold(
            body: SafeArea(
              child: TransferReportScreen(
                report: report,
                options: destinations,
                onTransfer: (org, issue, notes) =>
                    _repository.transfer(report.id, org, issue, notes),
                onCancel: () => Navigator.pop(context),
              ),
            ),
          ),
        ),
      );
      if (!mounted || saved != true) return;
      setState(() {
        _selectedReport = null;
        _selectedDetails = null;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم تحويل البلاغ.')));
      await _loadReports();
    } catch (error) {
      if (mounted) {
        final message = error is StateError ? error.message : error.toString();
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message.toString())));
      }
    } finally {
      if (mounted) setState(() => _openingTransfer = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      Column(
        children: [
          Expanded(
            child: ManagerDashboardScreen(
              reports: _reports,
              selectedStatus: _statusFilter,
              onStatusSelected: (status) {
                _statusFilter = status;
                _loadReports();
              },
              onReportTap: _openReport,
            ),
          ),
          if (_hasMore && _reports.isNotEmpty)
            TextButton(
              onPressed: _loading ? null : () => _loadReports(next: true),
              child: const Text('عرض المزيد'),
            ),
        ],
      ),
      const Center(
        child: Text('خريطة البلاغات غير متاحة حتى ربط الإحداثيات الفعلية.'),
      ),
      const EmployeeAccountPanel(
        title: 'حسابي',
        message: 'معلومات الحساب والجلسة.',
        icon: Icons.person_outline,
      ),
    ];

    return ColoredBox(
      color: AppColors.background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SizedBox(
            width: double.infinity,
            child: Scaffold(
              backgroundColor: AppColors.background,
              body: SafeArea(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_error!),
                            TextButton(
                              onPressed: () => _loadReports(),
                              child: const Text('إعادة المحاولة'),
                            ),
                          ],
                        ),
                      )
                    : _selectedReport != null
                    ? ReportDetailsScreen(
                        report: _selectedReport!,
                        reportData: _selectedDetails!,
                        onBack: () => setState(() {
                          _selectedReport = null;
                          _selectedDetails = null;
                        }),
                        onEditStatus: null,
                        onTransferReport:
                            _openingTransfer ||
                                [
                                  'تم الحل',
                                  'مرفوض',
                                ].contains(_selectedReport!.status)
                            ? null
                            : () => _openTransfer(_selectedReport!),
                        onReviewDuplicates: null,
                      )
                    : IndexedStack(index: _tab, children: pages),
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: (index) {
                  setState(() {
                    _tab = index;
                    _selectedReport = null;
                    _selectedDetails = null;
                  });
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: 'الرئيسية',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.map_outlined),
                    selectedIcon: Icon(Icons.map),
                    label: 'الخريطة',
                  ),

                  NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'حسابي',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
