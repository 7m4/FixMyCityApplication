// Repository المواطن: كل ميثود تربط عملية من التطبيق بـ Endpoint في الخادم.
import 'dart:typed_data';

import 'package:fix_my_city_application/core/network/api_client.dart';
import 'package:fix_my_city_application/core/utilities/getters.dart';
import 'package:fix_my_city_application/features/reports/data/models/report_statistics.dart';
import 'package:latlong2/latlong.dart';

import 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';
import 'package:fix_my_city_application/features/reports/data/models/user_report_list_item.dart';
export 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';
export 'package:fix_my_city_application/features/reports/data/models/user_report_list_item.dart';

class ReportRepository {
  const ReportRepository();

  static final Map<String, Future<Map<String, dynamic>>> _detailsCache = {};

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
    return CreationOptions(
      orgs is List
          ? orgs.whereType<Map>().map(OrganizationOption.fromJson).toList()
          : [],
      issues is List
          ? issues.whereType<Map>().map(IssueOption.fromJson).toList()
          : [],
      data['region'],
    );
  }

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

  Future<List<UserReportListItem>> getMyReports({
    required int page,
    int size = 10,
  }) async {
    final response = await ApiClient.instance.get(
      '/api/Reports/my',
      query: {'Page': '$page', 'Size': '$size'},
    );
    final data = response['data'];
    if (data is! List || data.any((item) => item is! Map)) {
      throw const ApiException('تعذر قراءة قائمة البلاغات من الخادم.');
    }
    return data
        .map((item) => UserReportListItem.fromJson(item as Map))
        .toList();
  }

  Future<Map<String, dynamic>> getDetails(String id) async {
    final cached = _detailsCache.putIfAbsent(id, () => _fetchDetails(id));
    try {
      return await cached;
    } catch (_) {
      _detailsCache.remove(id);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _fetchDetails(String id) async {
    final response = await ApiClient.instance.get(
      '/api/Reports/${Uri.encodeComponent(id)}',
    );
    return _reportObject(response);
  }

  // قائمة البلاغات تعيد معرف نوع المشكلة فقط؛ نسترجع الاسم من endpoint التفاصيل
  // مؤقتاً إلى أن يضيف Backend الاسم إلى ReportListItemDto.
  Future<String> getIssueTypeName(String reportId, int issueTypeId) async {
    try {
      final details = await getDetails(reportId);
      final name = details['issueTypeName'] ?? details['issueType'];
      if (name != null && int.tryParse(name.toString()) == null) {
        return name.toString();
      }
    } catch (_) {
      // إبقاء القائمة متاحة حتى لو تعذر إثراء الاسم.
    }
    return 'نوع المشكلة $issueTypeId';
  }

  Future<List<Map<String, dynamic>>> getHistory(String id) async {
    final response = await ApiClient.instance.get(
      '/api/Reports/${Uri.encodeComponent(id)}/history',
    );
    final data = response['data'];
    if (data is! List || data.any((item) => item is! Map)) {
      throw const ApiException('تعذر قراءة سجل البلاغ.');
    }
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
    _detailsCache.remove(id);
  }

  Future<ReportStatistics> getStatistics() => getMyStatistics();

  Future<ReportStatistics> getMyStatistics() async =>
      _getStatistics('/api/reports/statistics/my');

  Future<ReportStatistics> getOrganizationStatistics() async =>
      _getStatistics('/api/admin/organization/statistics');

  Future<ReportStatistics> getAdminStatistics() async =>
      _getStatistics('/api/admin/statistics/admin');

  Future<ReportStatistics> _getStatistics(String path) async {
    final response = await ApiClient.instance.get(path);
    final data = response['data'];
    if (data is! Map) {
      throw const ApiException('تعذر قراءة إحصائيات البلاغات.');
    }
    return ReportStatistics.fromJson(Map<String, dynamic>.from(data));
  }
}

Map<String, dynamic> _reportObject(Map<String, dynamic> response) {
  final data = response['data'];
  if (data is! Map) throw const ApiException('تعذر قراءة بيانات البلاغ.');
  return Map<String, dynamic>.from(data);
}

/// Kept as a compatibility helper; status display conversion belongs to Getters.
String reportStatusLabel(dynamic status) => Getters.reportStatusLabel(status);
