// بيانات البلاغات التجريبية لبوابة المؤسسة.
import 'package:fix_my_city_application/features/employee/data/employee_reports_data.dart';

class OrganizationReportRepository {
  const OrganizationReportRepository();

  Future<List<Map<String, dynamic>>> list({
    int page = 1,
    int size = 20,
    int? status,
    int? issueTypeId,
  }) async {
    var rows = EmployeeReportsData.reports.map(_toMap).toList();
    if (status != null) rows = rows.where((row) => row['statusCode'] == status).toList();
    if (issueTypeId != null) rows = rows.where((row) => row['issueTypeId'] == issueTypeId).toList();
    final start = (page - 1) * size;
    return rows.skip(start).take(size).toList();
  }

  Future<Map<String, dynamic>> details(String id) async => _toMap(_find(id));

  Future<List<Map<String, dynamic>>> history(String id) async {
    final report = _find(id);
    return [
      {'status': 'تم استلام البلاغ', 'createdAt': report.date, 'notes': 'تم تسجيل البلاغ.'},
      {'status': report.status, 'createdAt': report.lastUpdated.isEmpty ? report.date : report.lastUpdated, 'notes': report.actionHistory.isEmpty ? 'تحديث تجريبي.' : report.actionHistory.last},
    ];
  }

  Future<List<Map<String, dynamic>>> duplicates(String id) async {
    final report = _find(id);
    return report.possibleDuplicateIds.map((candidateId) {
      final candidate = EmployeeReportsData.reports.where((item) => item.id == candidateId).firstOrNull;
      return candidate == null ? <String, dynamic>{} : _toMap(candidate);
    }).where((row) => row.isNotEmpty).toList();
  }

  Future<List<Map<String, dynamic>>> potentialDuplicates(String id) =>
      duplicates(id);

  Future<void> review(String id, String parentId, bool duplicate) async {
    final report = _find(id);
    report.actionHistory.add(duplicate ? 'تم تأكيد البلاغ المكرر مع $parentId.' : 'تم رفض اقتراح التكرار مع $parentId.');
  }

  Future<void> unlink(String id, String notes) async {
    _find(id).actionHistory.add('تم فك الربط: ${notes.trim()}');
  }

  Future<void> updateStatus(String id, int status, String notes) async {
    final report = _find(id);
    report.status = _statusLabel(status);
    report.lastUpdated = 'تم التحديث محلياً';
    report.actionHistory.add('تم تحديث الحالة إلى ${report.status}. ${notes.trim()}');
  }

  Future<void> transfer(String id, int organizationId, int issueTypeId, String notes) async {
    final report = _find(id);
    report.department = organizationId == 2 ? 'قسم النظافة' : 'مديرية الأشغال العامة';
    report.actionHistory.add('تم تحويل البلاغ محلياً. ${notes.trim()}');
  }

  SampleReport _find(String id) => EmployeeReportsData.reports
      .where((report) => report.id == id)
      .firstOrNull ?? (throw StateError('البلاغ غير موجود في البيانات التجريبية.'));

  Map<String, dynamic> _toMap(SampleReport report) => {
    'id': report.id,
    'trackingNumber': report.trackingNumber ?? report.id,
    'title': report.title,
    'description': report.description,
    'location': report.location,
    'area': report.area,
    'landmark': report.landmark,
    'date': report.date,
    'issueType': report.category,
    'issueTypeName': report.category,
    'issueTypeId': 1,
    'organizationName': report.department,
    'department': report.department,
    'status': report.status,
    'statusCode': _statusCode(report.status),
    'attachments': [],
  };

  int _statusCode(String value) => switch (value) {
    'بانتظار الموافقة' => 0,
    'جديد' => 1,
    'قيد العمل' => 3,
    'تم الحل' => 4,
    'مرفوض' => 5,
    _ => 0,
  };

  String _statusLabel(int value) => switch (value) {
    1 => 'جديد',
    3 => 'قيد العمل',
    4 => 'تم الحل',
    5 => 'مرفوض',
    _ => 'بانتظار الموافقة',
  };
}
