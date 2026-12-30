// Repository المواطن: استدعاء Endpoints وتحويل البيانات إلى Models.
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fix_my_city_application/core/models/report_statistics.dart';
import 'package:latlong2/latlong.dart';

import 'package:fix_my_city_application/core/network/api_client.dart';
import 'package:fix_my_city_application/core/network/api_exception.dart';
import 'package:fix_my_city_application/core/models/creation_options.dart';
import 'package:fix_my_city_application/core/models/user_report_list_item.dart';

class ReportRepository {
  const ReportRepository();

  Future<CreationOptions> getCreationOptions(LatLng location) async {
    final response = await ApiClient.instance.dio.get(
      '/api/Reports/creation-options',
      queryParameters: {
        'Latitude': location.latitude,
        'Longitude': location.longitude,
      },
    );

    final data = response.data is Map ? response.data['data'] : null;
    if (data is! Map) throw const ApiException('تعذر قراءة الجهات والمشاكل.');

    final organizations = data['organizations'];
    final issues = data['issueTypes'];

    return CreationOptions(
      organizations is List
          ? organizations.whereType<Map>().map(OrganizationOption.fromJson).toList()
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
    final image = File(imagePath);
    if (!await image.exists()) {
      throw const ApiException('الصورة غير موجودة.');
    }
    if (await image.length() > 5 * 1024 * 1024) {
      throw const ApiException('حجم الصورة يتجاوز 5 ميغابايت.');
    }

    Future<FormData> createForm() async => FormData.fromMap({
      'OrganizationId': organization.id,
      'IssueTypeId': issue.id,
      'Latitude': location.latitude,
      'Longitude': location.longitude,
      'Description': description,
      'Image': await MultipartFile.fromFile(imagePath),
    });

    final response = await ApiClient.instance.dio.post(
      '/api/Reports/create',
      data: await createForm(),
      options: Options(extra: {'retryBody': createForm}),
    );

    final data = response.data is Map ? response.data['data'] : null;
    if (data is! Map || data['trackingNumber'] == null) {
      throw const ApiException('لم يرجع الخادم رقم تتبع البلاغ.');
    }
    return data['trackingNumber'].toString();
  }

  Future<List<UserReportListItem>> getMyReports({
    required int page,
    int size = 10,
  }) async {
    final response = await ApiClient.instance.dio.get(
      '/api/Reports/my',
      queryParameters: {'Page': page, 'Size': size},
    );

    final data = response.data is Map ? response.data['data'] : null;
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

  Future<Map<String, dynamic>> getDetails(String id) async {
    final response = await ApiClient.instance.dio.get(
      '/api/Reports/${Uri.encodeComponent(id)}',
    );
    return _reportObject(response.data);
  }

  Future<List<Map<String, dynamic>>> getHistory(String id) async {
    final response = await ApiClient.instance.dio.get(
      '/api/Reports/${Uri.encodeComponent(id)}/history',
    );
    final data = response.data is Map ? response.data['data'] : null;
    if (data is! List || data.any((item) => item is! Map)) {
      throw const ApiException('تعذر قراءة سجل البلاغ.');
    }
    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<Uint8List> getAttachment(String reportId, String imageName) async {
    final response = await ApiClient.instance.dio.get<List<int>>(
      '/api/Reports/${Uri.encodeComponent(reportId)}/attachments/${Uri.encodeComponent(imageName)}',
      options: Options(responseType: ResponseType.bytes),
    );

    final contentType = response.headers.value('content-type') ?? '';
    if (response.statusCode != 200 || !contentType.startsWith('image/')) {
      throw const ApiException('استجابة الصورة غير صالحة.');
    }

    final bytes = Uint8List.fromList(response.data ?? []);
    if (bytes.length > 15 * 1024 * 1024) {
      throw const ApiException('حجم الصورة أكبر من الحد المسموح.');
    }
    return bytes;
  }

  Future<ReportStatistics> getStatistics() async {
    final response = await ApiClient.instance.dio.get(
      '/api/Reports/statistics/my',
    );
    final data = response.data is Map ? response.data['data'] : null;
    if (data is! Map) {
      throw const ApiException('تعذر قراءة إحصائيات البلاغات.');
    }
    return ReportStatistics.fromJson(Map<String, dynamic>.from(data));
  }
}

Map<String, dynamic> _reportObject(dynamic response) {
  final data = response is Map ? response['data'] : null;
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
