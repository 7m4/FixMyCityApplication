// Repository المواطن: كل ميثود تربط عملية من التطبيق بـ Endpoint في الخادم.
import 'dart:typed_data';

import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_application/features/reports/data/models/report_statistics.dart';
import 'package:latlong2/latlong.dart';

import 'package:fix_my_city_application/core/network/api_client.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';
import 'package:fix_my_city_application/features/reports/data/models/user_report_list_item.dart';
export 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';
export 'package:fix_my_city_application/features/reports/data/models/user_report_list_item.dart';

class ReportRepository {
  const ReportRepository();

  // GET: نرسل الموقع ونحوّل JSON المسترجع إلى Models.
  Future<CreationOptions> getCreationOptions(LatLng location) async {
    final response = await ApiClient.instance.get(
      '/api/Reports/creation-options',
      query: {
        'Latitude': location.latitude.toString(),
        'Longitude': location.longitude.toString(),
      },
    );
    final data = response['data'];
    if (data is! Map) throw const ApiException('تعذر قراءة الجهات والمشاكل.');
    final orgs = data['organizations'];
    final issues = data['issueTypes'];
    final regionNo = data['region'];
    return CreationOptions(
      orgs is List
          ? orgs.whereType<Map>().map(OrganizationOption.fromJson).toList()
          : [],
      issues is List
          ? issues.whereType<Map>().map(IssueOption.fromJson).toList()
          : [],
      regionNo,
    );
  }

  // POST: يرسل ApiClient الصورة والحقول كـ multipart/form-data.
  Future<String> createReport({
    required OrganizationOption organization,
    required IssueOption issue,
    required LatLng location,
    required String description,
    required String imagePath,
  }) async {
    final response = await ApiClient.instance.uploadReport(
      organizationId: organization.id,
      issueTypeId: issue.id,
      latitude: location.latitude,
      longitude: location.longitude,
      description: description,
      imagePath: imagePath,
    );
    final data = response['data'];
    if (data is! Map || data['trackingNumber'] == null) {
      throw const ApiException('لم يرجع الخادم رقم تتبع البلاغ.');
    }
    return data['trackingNumber'].toString();
  }

  /// جلب بلاغات المواطن؛ التقسيم إلى صفحات يتم على الخادم.
  Future<List<UserReportListItem>> getMyReports({
    required int page,
    int size = 10,
  }) async {
    final response = await ApiClient.instance.get(
      '/api/Reports/my',
      query: {'Page': '$page', 'Size': '$size'},
    );
    final data = response['data'];
    if (data is! List) {
      throw const ApiException('تعذر قراءة قائمة البلاغات من الخادم.');
    }
    return data.map((item) {
      if (item is! Map) {
        throw const ApiException('بيانات البلاغات المسترجعة غير صالحة.');
      }
      return UserReportListItem.fromJson(item);
    }).toList();
  }

  // عمليات تفاصيل البلاغ والسجل والصور والحالة.
  Future<Map<String, dynamic>> getDetails(String id) async {
    final response = await ApiClient.instance.get(
      '/api/Reports/${Uri.encodeComponent(id)}',
    );
    return _reportObject(response);
  }

  Future<List<Map<String, dynamic>>> getHistory(String id) async {
    final response = await ApiClient.instance.get(
      '/api/Reports/${Uri.encodeComponent(id)}/history',
    );
    final data = response['data'];
    if (data is! List) throw const ApiException('تعذر قراءة سجل البلاغ.');
    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<Uint8List> getAttachment(
    String reportId,
    String imageName,
  ) => ApiClient.instance.getImage(
    '/api/Reports/${Uri.encodeComponent(reportId)}/attachments/${Uri.encodeComponent(imageName)}',
  );

  Future<void> updateStatus(String id, int status, String notes) async {
    if (!const [0, 1, 3, 4, 5].contains(status) ||
        (status == 5 && notes.trim().isEmpty)) {
      throw const ApiException('الحالة أو سبب الرفض غير صالح.');
    }
    await ApiClient.instance.patch(
      '/api/Reports/${Uri.encodeComponent(id)}/status',
      body: {'status': status, 'notes': notes.trim()},
    );
  }

  Future<ReportStatistics> getStatistics() async {
    return ReportStatistics(
      totalReports: 10,
      completedReports: 3,
      rejectedReports: 4,
      underreviewReports: 2,
      inprogressReports: 1,
    );
  }
}

Map<String, dynamic> _reportObject(Map<String, dynamic> response) {
  final data = response['data'];
  if (data is! Map) throw const ApiException('تعذر قراءة بيانات البلاغ.');
  return Map<String, dynamic>.from(data);
}

String reportStatusLabel(dynamic status) {
  switch (status.toString().toLowerCase()) {
    case '0':
    case 'underreview':
      return 'بانتظار الموافقة';
    case '1':
    case 'new':
      return 'جديد';
    case '3':
    case 'inprogress':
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
