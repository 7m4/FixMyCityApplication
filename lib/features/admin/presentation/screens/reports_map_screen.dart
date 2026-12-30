// خريطة البلاغات الفعلية لمدير النظام.
import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/models/admin_models.dart';
import 'package:fix_my_city_application/core/repositories/admin_repository.dart';
import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';

class ReportsMapScreen extends StatefulWidget {
  const ReportsMapScreen({
    super.key,
    required this.departments,
    this.repository = const AdminRepository(),
  });

  final List<Department> departments;
  final AdminRepository repository;

  @override
  State<ReportsMapScreen> createState() => _ReportsMapScreenState();
}

class _ReportsMapScreenState extends State<ReportsMapScreen> {
  static const _initialBounds = LatLngBounds(
    LatLng(29.0, 34.8),
    LatLng(33.5, 39.5),
  );

  static const _statuses = <int, String>{
    0: 'بانتظار الموافقة',
    1: 'جديد',
    3: 'قيد التنفيذ',
    4: 'تم الحل',
    5: 'مرفوض',
  };

  final _mapController = MapController();
  late final Future<List<ReportType>> _issuesFuture;
  Timer? _reloadTimer;
  List<AdminMapReport> _reports = [];
  AdminMapReport? _selectedReport;
  Future<Map<String, dynamic>>? _selectedDetails;
  int _totalCount = 0;
  bool _truncated = false;
  bool _loading = true;
  bool _mapReady = false;
  String? _error;
  int _revision = 0;
  int? _status;
  int? _organizationId;
  int? _issueTypeId;
  int? _region;

  @override
  void initState() {
    super.initState();
    _issuesFuture = widget.repository.getAllIssues();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReports(_initialBounds);
    });
  }

  @override
  void dispose() {
    _reloadTimer?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _scheduleReload(LatLngBounds bounds) {
    _reloadTimer?.cancel();
    _reloadTimer = Timer(const Duration(milliseconds: 450), () {
      if (mounted) _loadReports(bounds);
    });
  }

  Future<void> _reloadCurrentArea() async {
    final bounds = _mapReady
        ? _mapController.camera.visibleBounds
        : _initialBounds;
    await _loadReports(bounds);
  }

  Future<void> _loadReports(LatLngBounds bounds) async {
    final revision = ++_revision;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await widget.repository.getReportMap(
        minLatitude: bounds.south,
        maxLatitude: bounds.north,
        minLongitude: bounds.west,
        maxLongitude: bounds.east,
        status: _status,
        organizationId: _organizationId,
        issueTypeId: _issueTypeId,
        region: _region,
      );

      if (!mounted || revision != _revision) return;
      setState(() {
        _reports = result.items.where((report) => report.hasLocation).toList();
        _totalCount = result.totalCount;
        _truncated = result.isTruncated;
      });
    } catch (error) {
      if (!mounted || revision != _revision) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted && revision == _revision) {
        setState(() => _loading = false);
      }
    }
  }

  void _showReportDetails(AdminMapReport report) {
    setState(() {
      _selectedReport = report;
      _selectedDetails = widget.repository.getAdminReportDetails(report.id);
    });
  }

  void _clearSelectedReport() {
    if (_selectedReport == null) return;
    setState(() {
      _selectedReport = null;
      _selectedDetails = null;
    });
  }

  Widget _buildSelectedReportCard() {
    final report = _selectedReport!;
    return FutureBuilder<Map<String, dynamic>>(
          future: _selectedDetails,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(snapshot.error?.toString() ?? 'تعذر تحميل تفاصيل البلاغ.'),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إغلاق'),
                    ),
                  ],
                ),
              );
            }

            final data = snapshot.data!;
            final createdAt = DateTime.tryParse('${data['createdAt'] ?? ''}');
            final status = int.tryParse('${data['status']}') ?? report.status;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
                MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('تفاصيل البلاغ', style: AppTextStyles.screenTitle),
                    const SizedBox(height: AppSpacing.md),
                    _DetailRow(label: 'رقم التتبع', value: '${data['trackingNumber'] ?? report.id}'),
                    _DetailRow(label: 'المؤسسة', value: '${data['organizationName'] ?? '—'}'),
                    _DetailRow(label: 'نوع البلاغ', value: '${data['issueTypeName'] ?? '—'}'),
                    _DetailRow(label: 'الحالة', value: _statusLabel(status)),
                    if (createdAt != null)
                      _DetailRow(label: 'تاريخ الإنشاء', value: createdAt.toLocal().toString().split('.').first),
                    if ('${data['description'] ?? ''}'.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      const Text('الوصف', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('${data['description']}'),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إغلاق'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
  }

  void _showCluster(List<AdminMapReport> reports) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text('البلاغات في هذه المنطقة (${reports.length})',
                style: AppTextStyles.screenTitle),
            ),
            for (final report in reports)
              ListTile(
                leading: Icon(Icons.location_on, color: _statusColor(report.status)),
                title: Text('بلاغ ${report.id}'),
                subtitle: Text(_statusLabel(report.status)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showReportDetails(report);
                },
              ),
          ],
        ),
      ),
    );
  }

  List<_ReportGroup> _groups() {
    final zoom = _mapReady ? _mapController.camera.zoom : 7.0;
    final cellSize = zoom < 8 ? 0.45 : zoom < 10 ? 0.18 : zoom < 12 ? 0.06 : 0.0;
    final buckets = <String, List<AdminMapReport>>{};

    for (final report in _reports) {
      final key = cellSize == 0
          ? report.id
          : '${(report.latitude / cellSize).floor()}:${(report.longitude / cellSize).floor()}';
      (buckets[key] ??= []).add(report);
    }

    return buckets.values.map((items) {
      final latitude = items.map((item) => item.latitude).reduce((a, b) => a + b) / items.length;
      final longitude = items.map((item) => item.longitude).reduce((a, b) => a + b) / items.length;
      return _ReportGroup(
        center: LatLng(latitude, longitude),
        reports: items,
      );
    }).toList();
  }

  Color _statusColor(int status) {
    switch (status) {
      case 0:
        return AppColors.warning;
      case 4:
        return AppColors.success;
      case 5:
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }

  String _statusLabel(int status) => _statuses[status] ?? 'غير معروف';

  Widget _buildFilter<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T?>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Expanded(
      child: DropdownButtonFormField<T?>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppColors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
        ),
        items: items,
        onChanged: (next) {
          onChanged(next);
          _reloadCurrentArea();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const PortalHeader(
          subtitle: 'بوابة المسؤول العام',
          icon: Icons.location_city,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('خريطة البلاغات العامة', style: AppTextStyles.screenTitle),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'اعرض مواقع البلاغات وحدد البلاغ لعرض تفاصيله.',
                style: TextStyle(color: AppColors.text),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  _buildFilter<int>(
                    label: 'الحالة',
                    value: _status,
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('كل الحالات')),
                      for (final item in _statuses.entries)
                        DropdownMenuItem<int?>(value: item.key, child: Text(item.value)),
                    ],
                    onChanged: (value) => setState(() => _status = value),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilter<int>(
                    label: 'المؤسسة',
                    value: _organizationId,
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('كل المؤسسات')),
                      for (final department in widget.departments)
                        DropdownMenuItem<int?>(value: department.id, child: Text(department.name)),
                    ],
                    onChanged: (value) => setState(() => _organizationId = value),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  FutureBuilder<List<ReportType>>(
                    future: _issuesFuture,
                    builder: (context, snapshot) => Expanded(
                      child: DropdownButtonFormField<int?>(
                        initialValue: _issueTypeId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'نوع البلاغ', filled: true, fillColor: AppColors.white),
                        items: [
                          const DropdownMenuItem<int?>(value: null, child: Text('كل الأنواع')),
                          for (final issue in snapshot.data ?? <ReportType>[])
                            DropdownMenuItem<int?>(value: issue.id, child: Text(issue.name)),
                        ],
                        onChanged: (value) {
                          setState(() => _issueTypeId = value);
                          _reloadCurrentArea();
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilter<int>(
                    label: 'المحافظة',
                    value: _region,
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('كل المحافظات')),
                      for (final region in regionNames.entries)
                        DropdownMenuItem<int?>(value: region.key, child: Text(region.value)),
                    ],
                    onChanged: (value) => setState(() => _region = value),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: const LatLng(31.2, 36.2),
                  initialZoom: 7,
                  minZoom: 5,
                  maxZoom: 19,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                  onTap: (_, point) => _clearSelectedReport(),
                  onMapReady: () {
                    if (mounted) setState(() => _mapReady = true);
                  },
                  onPositionChanged: (camera, hasGesture) {
                    if (hasGesture) _scheduleReload(camera.visibleBounds);
                    if (mounted) setState(() {});
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.fix_my_city_application',
                    maxNativeZoom: 19,
                  ),
                  MarkerLayer(
                    markers: [
                      for (final group in _groups())
                        Marker(
                          point: group.center,
                          width: group.reports.length == 1 ? AppSizes.size44 : AppSizes.size48,
                          height: group.reports.length == 1 ? AppSizes.size48 : AppSizes.size48,
                          child: GestureDetector(
                            onTap: () => group.reports.length == 1
                                ? _showReportDetails(group.reports.first)
                                : _showCluster(group.reports),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: group.reports.length == 1
                                    ? _statusColor(group.reports.first.status)
                                    : AppColors.navy,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.white, width: AppSizes.size3),
                              ),
                              child: group.reports.length == 1
                                  ? const Icon(Icons.location_on, color: AppColors.white)
                                  : Text(
                                      group.reports.length.toString(),
                                      style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold),
                                    ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SimpleAttributionWidget(
                    source: Text('© OpenStreetMap contributors'),
                  ),
                ],
              ),
              if (_selectedReport != null)
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: 64,
                  child: Material(
                    color: AppColors.white,
                    elevation: 4,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'تفاصيل البلاغ ${_selectedReport!.id}',
                                  style: AppTextStyles.screenTitle,
                                ),
                              ),
                              IconButton(
                                onPressed: _clearSelectedReport,
                                icon: const Icon(Icons.close),
                                tooltip: 'إغلاق البطاقة',
                              ),
                            ],
                          ),
                          _buildSelectedReportCard(),
                        ],
                      ),
                    ),
                  ),
                ),
              if (_loading)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(),
                ),
              if (_error != null)
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  top: AppSpacing.md,
                  child: Material(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Row(
                        children: [
                          Expanded(child: Text(_error!)),
                          IconButton(
                            onPressed: _reloadCurrentArea,
                            icon: const Icon(Icons.refresh),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Positioned(
                bottom: AppSpacing.md,
                right: AppSpacing.md,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    'المواقع: ${_reports.length} / $_totalCount',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              if (_truncated)
                const Positioned(
                  bottom: AppSpacing.md,
                  left: AppSpacing.md,
                  child: Text('تم تحديد عدد النتائج في هذه المنطقة. كبّر الخريطة لعرض تفاصيل أكثر.'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReportGroup {
  const _ReportGroup({required this.center, required this.reports});

  final LatLng center;
  final List<AdminMapReport> reports;
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 105, child: Text(label, style: const TextStyle(color: AppColors.text))),
        Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
      ],
    ),
  );
}
