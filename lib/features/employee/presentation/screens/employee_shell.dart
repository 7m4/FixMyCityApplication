// واجهة مسؤول المؤسسة؛ تنظم التبويبات وإجراءات الحساب والتنقل.
import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';

import 'package:fix_my_city_application/features/home/presentation/screens/profile_screen.dart';
import 'package:fix_my_city_application/features/employee/presentation/screens/duplicate_reports_screen.dart';
import 'package:fix_my_city_application/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:fix_my_city_application/features/employee/presentation/screens/update_report_status_screen.dart';
import 'package:fix_my_city_application/features/employee/data/sample_report.dart';
import 'package:fix_my_city_application/repositories/organization_reports_repository.dart';
import 'package:fix_my_city_application/repositories/reports_repository.dart' as shared;
import 'package:fix_my_city_application/features/reports/data/models/report_statistics.dart';
import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/features/employee/presentation/screens/manager_dashboard_screen.dart';
import 'package:fix_my_city_application/features/employee/presentation/screens/department_reports_map_screen.dart';
import 'package:fix_my_city_application/features/employee/presentation/screens/report_details_screen.dart';
import 'package:fix_my_city_application/features/employee/presentation/screens/transfer_report_screen.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';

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
  int? _potentialCount;
  int? _statusFilter;
  Set<int> _issueFilters = {};
  final Map<int, String> _knownIssues = {};

  final _repository = const OrganizationReportRepository();
  late Future<ReportStatistics> _statistics;
  final List<SampleReport> _reports = [];
  bool _loading = true;
  String? _error;
  int _page = 1;
  int _reportsRevision = 0;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _statistics = const shared.ReportRepository().getOrganizationStatistics();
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
      title: (row['issueTypeName'] ?? 'نوع المشكلة ${row['issueType'] ?? 'غير محدد'}')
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
          : row['organizationName'] == null
          ? 'المؤسسة الحالية'
          : 'المؤسسة رقم ${row['organizationName']}',
      lastUpdated: (row['updatedAt'] ?? '').toString(),
      actionHistory: List.of(history),
      latitude: double.tryParse('${row['latitude']}'),
      longitude: double.tryParse('${row['longitude']}'),
    );
  }

  Future<void> _loadReports({bool next = false}) async {
    final revision = ++_reportsRevision;
    final page = next ? _page + 1 : 1;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await _repository.list(page: page, status: _statusFilter, issueTypeIds: _issueFilters.toList());
      if (!mounted || revision != _reportsRevision) return;
      setState(() {
        if (!next) _reports.clear();
        _reports.addAll(rows.map((row) => _fromJson(row)));
        for (final row in rows) {
          final id = int.tryParse('${row['issueType']}');
          if (id != null) _knownIssues.putIfAbsent(id, () => row['issueTypeName']?.toString() ?? 'نوع المشكلة $id');
        }
        _page = page;
        _hasMore = rows.length == 20;
      });
    } catch (e) {
      if (mounted && revision == _reportsRevision) {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted && revision == _reportsRevision) {
        setState(() => _loading = false);
      }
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
      int? potentialCount;
      if (shared.reportStatusLabel(detail['status']) == 'جديد' &&
          detail['linkedToReportId'] == null && (int.tryParse('${detail['linkedReportsCount']}') ?? 0) == 0) {
        try {
          potentialCount = (await _repository.potentialDuplicates(report.id)).length;
        } catch (_) {
          // The review screen can retry independently. Do not hide report details.
        }
      }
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
        _potentialCount = potentialCount;
        final issueId = int.tryParse('${detail['issueTypeId']}');
        if (issueId != null && detail['issueTypeName'] != null) {
          _knownIssues[issueId] = detail['issueTypeName'].toString();
        }
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool get _closed => const ['تم الحل', 'مرفوض'].contains(_selectedReport?.status);
  bool get _linked => _selectedDetails?['linkedToReportId'] != null;
  bool get _hasChildren => (int.tryParse('${_selectedDetails?['linkedReportsCount']}') ?? 0) > 0;
  bool get _canReview => _linked || _hasChildren || _selectedReport?.status == 'جديد';

  Future<void> _refreshAfterChange(SampleReport report) async {
    await _loadReports();
    if (mounted) await _openReport(report);
  }

  Future<void> _openStatus(SampleReport report) async {
    final saved = await Navigator.push<bool>(context, MaterialPageRoute(
      builder: (context) => Scaffold(body: SafeArea(child: UpdateReportStatusScreen(
        report: report, onSave: (_, _, _) => Navigator.pop(context, true),
        onCancel: () => Navigator.pop(context, false),
      ))),
    ));
    if (!mounted || saved != true) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تحديث حالة البلاغ.')));
    await _refreshAfterChange(report);
  }

  Future<void> _openDuplicates(SampleReport report) async {
    await Navigator.push<void>(context, MaterialPageRoute(
      builder: (_) => DuplicateReportsScreen(report: report),
    ));
    if (mounted) await _refreshAfterChange(report);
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
              issueTypes: _knownIssues,
              selectedIssues: _issueFilters,
              onIssuesSelected: (ids) {
                _issueFilters = ids;
                _loadReports();
              },
              onRefresh: _loading ? null : () => _loadReports(),
              onReportTap: _openReport,
              statistics: _statistics,
            ),
          ),
          if (_hasMore && _reports.isNotEmpty)
            TextButton(
              onPressed: _loading ? null : () => _loadReports(next: true),
              child: const Text('عرض المزيد'),
            ),
        ],
      ),
      DepartmentReportsMapScreen(
        reports: _reports,
        onReportTap: _openReport,
        hasMore: _hasMore,
        onLoadMore: _hasMore && !_loading
            ? () => _loadReports(next: true)
            : null,
      ),
      const NotificationsScreen(organizationMode: true),
      const ProfileScreen(),
    ];

    return ColoredBox(
      color: AppColors.background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.size720),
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
                        onEditStatus: _closed ? null : () => _openStatus(_selectedReport!),
                        onTransferReport:
                            _openingTransfer || _linked || _hasChildren ||
                                [
                                  'تم الحل',
                                  'مرفوض',
                                ].contains(_selectedReport!.status)
                            ? null
                            : () => _openTransfer(_selectedReport!),
                        onReviewDuplicates: _canReview ? () => _openDuplicates(_selectedReport!) : null,
                        potentialCount: _potentialCount,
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
                    icon: Icon(Icons.notifications_none),
                    selectedIcon: Icon(Icons.notifications),
                    label: 'الإشعارات',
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
