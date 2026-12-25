// بيانات بلاغات تجريبية محلية؛ تحافظ على واجهة Repository التي تستخدمها الشاشات.
import 'dart:typed_data';

import 'package:latlong2/latlong.dart';

import 'package:fix_my_city_application/core/testing/local_report_store.dart';
import 'package:fix_my_city_application/core/testing/test_data_loader.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';
import 'package:fix_my_city_application/features/reports/data/models/report_statistics.dart';
import 'package:fix_my_city_application/features/reports/data/models/user_report_list_item.dart';

export 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';
export 'package:fix_my_city_application/features/reports/data/models/user_report_list_item.dart';

class ReportRepository {
  const ReportRepository();

  Future<CreationOptions> getCreationOptions(LatLng location) async {
    const organizations = [
      OrganizationOption(1, 'مديرية الأشغال العامة'),
      OrganizationOption(2, 'دائرة النظافة والبيئة'),
      OrganizationOption(3, 'دائرة الكهرباء والإنارة'),
    ];
    const issues = [
      IssueOption(1, 1, 'أضرار الطرق والحفر'),
      IssueOption(2, 1, 'أضرار الأرصفة'),
      IssueOption(3, 2, 'النظافة العامة'),
      IssueOption(4, 3, 'الإنارة العامة'),
    ];
    return const CreationOptions(organizations, issues, 2);
  }

  Future<String> createReport({
    required OrganizationOption organization,
    required IssueOption issue,
    required LatLng location,
    required String description,
    required String imagePath,
  }) async {
    final id = 'FMC-DEMO-${DateTime.now().millisecondsSinceEpoch}';
    LocalReportStore.add({
      'id': id,
      'trackingNumber': id,
      'title': issue.name,
      'category': issue.name,
      'issueType': issue.id,
      'organizationName': organization.id,
      'department': organization.name,
      'location': '${location.latitude.toStringAsFixed(5)}, ${location.longitude.toStringAsFixed(5)}',
      'date': DateTime.now().toIso8601String(),
      'createdAt': DateTime.now().toIso8601String(),
      'status': 'قيد المراجعة',
      'description': description,
      'attachments': [{'path': imagePath}],
    });
    return id;
  }

  Future<List<UserReportListItem>> getMyReports({
    required int page,
    int size = 10,
  }) async {
    final rows = await _allReports();
    final start = (page - 1) * size;
    return rows.skip(start).take(size).map((row) => UserReportListItem(
      id: row['id'].toString(),
      trackingNumber: (row['trackingNumber'] ?? row['id']).toString(),
      issueTypeId: int.tryParse(row['issueType']?.toString() ?? '') ?? 1,
      organizationId: int.tryParse(row['organizationName']?.toString() ?? '') ?? 1,
      status: row['status']?.toString() ?? 'قيد المراجعة',
      createdAt: DateTime.tryParse((row['createdAt'] ?? row['date'] ?? '').toString()),
    )).toList();
  }

  Future<Map<String, dynamic>> getDetails(String id) async {
    final rows = await _allReports();
    final row = rows.where((item) => item['id'].toString() == id).firstOrNull;
    if (row == null) throw StateError('البلاغ غير موجود في البيانات التجريبية.');
    return {
      ...row,
      'trackingNumber': row['trackingNumber'] ?? row['id'],
      'issueType': row['category'] ?? row['issueType'] ?? '',
      'organizationName': row['department'] ?? '',
      'attachments': row['attachments'] ?? [],
    };
  }

  Future<List<Map<String, dynamic>>> getHistory(String id) async => [
    {'status': 'تم استلام البلاغ', 'createdAt': '2026-11-15T10:30:00', 'notes': 'تم تسجيل البلاغ محلياً.'},
    {'status': 'قيد المراجعة', 'createdAt': '2026-11-15T11:00:00', 'notes': 'بانتظار مراجعة الجهة المختصة.'},
  ];

  Future<Uint8List> getAttachment(String reportId, String imageName) async =>
      Uint8List(0);

  Future<void> updateStatus(String id, int status, String notes) async {}

  Future<ReportStatistics> getStatistics() async {
    final rows = await _allReports();
    final resolved = rows.where((row) => row['status'] == 'تم الحل').length;
    final rejected = rows.where((row) => row['status'] == 'مرفوض').length;
    final pending = rows.where((row) => row['status'] == 'قيد المراجعة').length;
    return ReportStatistics(
      totalReports: rows.length,
      completedReports: resolved,
      rejectedReports: rejected,
      underreviewReports: pending,
      inprogressReports: rows.length - resolved - rejected - pending,
    );
  }

  Future<List<Map<String, dynamic>>> _allReports() async {
    final samples = await TestDataLoader.loadList('reports.json');
    return [
      ...LocalReportStore.reports,
      ...samples.map((row) => {
        ...row,
        'trackingNumber': row['id'],
        'issueType': 1,
        'organizationName': 1,
        'createdAt': row['date'],
        'attachments': [],
      }),
    ];
  }
}

String reportStatusLabel(dynamic status) {
  switch (status.toString().toLowerCase()) {
    case '0':
    case 'underreview':
    case 'قيد المراجعة':
      return 'بانتظار الموافقة';
    case '1':
    case 'new':
      return 'جديد';
    case '3':
    case 'inprogress':
    case 'قيد العمل':
      return 'قيد التنفيذ';
    case '4':
    case 'resolved':
      return 'تم الحل';
    case '5':
    case 'rejected':
      return 'مرفوض';
    default:
      return 'غير معروف';
  }
}
