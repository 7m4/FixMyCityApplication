import 'package:material_ui/material_ui.dart';
import '../widgets/employee_account_panel.dart';
import '../../data/employee_reports_data.dart';
import '../../data/organization_report_repository.dart';
import '../../../reports/data/repositories/report_repository.dart' as shared;
import '../../../../core/theme/app_colors.dart';
import 'manager_dashboard_screen.dart';
import 'report_details_screen.dart';
import 'transfer_report_screen.dart';
import 'update_report_status_screen.dart';
import 'organization_reports_screen.dart';

class EmployeeShell extends StatefulWidget {
  const EmployeeShell({super.key});

  @override
  State<EmployeeShell> createState() => _EmployeeShellState();
}

class _EmployeeShellState extends State<EmployeeShell> {
  int _tab = 0;
  SampleReport? _selectedReport;
  bool _isUpdatingStatus = false;
  bool _isTransferringReport = false;
  bool _isReviewingDuplicates = false;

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

  SampleReport _fromJson(Map<String, dynamic> row, {List<String> history = const [], List<String> potential = const []}) {
    final label = shared.reportStatusLabel(row['status']);
    return SampleReport(
      id: row['id'].toString(),
      title: (row['issueTypeName'] ?? 'بلاغ رقم ${row['trackingNumber']}').toString(),
      description: (row['description'] ?? '').toString(),
      location: row['latitude'] == null ? 'غير متاح' : '${row['latitude']}, ${row['longitude']}',
      area: 'غير محدد',
      landmark: 'غير متاح',
      date: (row['createdAt'] ?? '').toString(),
      category: (row['issueTypeName'] ?? row['issueType'] ?? '').toString(),
      mapX: 0,
      mapY: 0,
      status: label == 'قيد التنفيذ' ? 'قيد العمل' : label,
      department: (row['organizationName'] ?? '').toString(),
      possibleDuplicateIds: potential,
      lastUpdated: (row['updatedAt'] ?? '').toString(),
      actionHistory: List.of(history),
    );
  }

  Future<void> _loadReports({bool next = false}) async {
    setState(() { _loading = true; _error = null; });
    try {
      final page = next ? _page + 1 : 1;
      final rows = await _repository.list(page: page);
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
    setState(() { _loading = true; _error = null; });
    try {
      final detail = await _repository.details(report.id);
      final history = await _repository.history(report.id);
      if (!mounted) return;
      setState(() {
        _selectedReport = _fromJson(detail, history: history.map((row) => '${row['actionDate']} · ${shared.reportStatusLabel(row['newStatus'])} · ${row['updateNotes'] ?? ''}').toList());
        _isUpdatingStatus = false;
        _isTransferringReport = false;
        _isReviewingDuplicates = false;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      Column(children: [
        Expanded(child: ManagerDashboardScreen(reports: _reports, onReportTap: _openReport)),
        if (_hasMore) TextButton(onPressed: _loading ? null : () => _loadReports(next: true), child: const Text('عرض المزيد')),
      ]),
      const Center(child: Text('خريطة البلاغات غير متاحة حتى ربط الإحداثيات الفعلية.')),
      const EmployeeAccountPanel(title: 'حسابي', message: 'معلومات الحساب والجلسة.', icon: Icons.person_outline),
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
                  child: _loading ? const Center(child: CircularProgressIndicator()) : _error != null ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_error!), TextButton(onPressed: () { if (_selectedReport != null) { _openReport(_selectedReport!); } else { _loadReports(); } }, child: const Text('إعادة المحاولة'))])) : _selectedReport != null
                      ? _isReviewingDuplicates
                          ? OrganizationReportDetailsScreen(id: _selectedReport!.id)
                          : _isUpdatingStatus
                              ? UpdateReportStatusScreen(
                              report: _selectedReport!,
                              onSave: (newStatus, notes, rejectionReason) {
                                _openReport(_selectedReport!);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم تحديث حالة البلاغ بنجاح.'),
                                  ),
                                );
                              },
                              onCancel: () {
                                setState(() => _isUpdatingStatus = false);
                              },
                            )
                          : _isTransferringReport
                              ? TransferReportScreen(
                                  report: _selectedReport!,
                                  onTransfer: (department, reason, notes) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خيارات التحويل الفعلية غير متاحة بعد.')));
                                  },
                                  onCancel: () {
                                    setState(
                                      () => _isTransferringReport = false,
                                    );
                                  },
                                )
                              : ReportDetailsScreen(
                                  report: _selectedReport!,
                                  onBack: () {
                                    setState(() {
                                      _selectedReport = null;
                                      _isUpdatingStatus = false;
                                      _isTransferringReport = false;
                                    });
                                  },
                                  onEditStatus: () {
                                    setState(() {
                                      _isUpdatingStatus = true;
                                      _isTransferringReport = false;
                                    });
                                  },
                                  onTransferReport: () {
                                    setState(() {
                                      _isTransferringReport = true;
                                      _isUpdatingStatus = false;
                                    });
                                  },
                                  onReviewDuplicates: () {
                                    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => OrganizationReportDetailsScreen(id: _selectedReport!.id)));
                                  },
                                )
                      : IndexedStack(
                          index: _tab,
                          children: pages,
                        ),
                ),
                bottomNavigationBar: NavigationBar(
                  selectedIndex: _tab,
                  onDestinationSelected: (index) {
                    setState(() {
                      _tab = index;
                      _selectedReport = null;
                      _isUpdatingStatus = false;
                      _isTransferringReport = false;
                      _isReviewingDuplicates = false;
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

