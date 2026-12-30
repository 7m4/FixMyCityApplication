// Repository مسؤول المؤسسة: استعلامات البلاغات وإجراءات التكرار والتحويل والحالة.
import 'package:fix_my_city_application/core/network/api_client.dart';
import 'package:fix_my_city_application/core/network/api_exception.dart';

class OrganizationReportRepository {
  const OrganizationReportRepository();

  String _path(String id) => '/api/Reports/${Uri.encodeComponent(id)}';

  Future<List<Map<String, dynamic>>> list({
    int page = 1,
    int size = 20,
    int? status,
    int? issueTypeId,
  }) async {
    final response = await ApiClient.instance.dio.get(
      '/api/Reports/organization',
      queryParameters: {
        'pageNumber': page,
        'pageSize': size,
        if (status != null) 'status': status,
        if (issueTypeId != null) 'issueTypeId': issueTypeId,
      },
    );
    return _items(response.data is Map ? response.data['data'] : null);
  }

  Future<Map<String, dynamic>> details(String id) async {
    final response = await ApiClient.instance.dio.get(
      '/api/Reports/organization/${Uri.encodeComponent(id)}',
    );
    final data = response.data is Map ? response.data['data'] : null;
    if (data is! Map) throw const ApiException('تعذر قراءة تفاصيل البلاغ.');
    return Map<String, dynamic>.from(data);
  }

  Future<List<Map<String, dynamic>>> history(String id) async {
    final response = await ApiClient.instance.dio.get(
      '/api/Reports/organization/${Uri.encodeComponent(id)}/history',
    );
    return _items(response.data is Map ? response.data['data'] : null);
  }

  Future<List<Map<String, dynamic>>> duplicates(String id) async {
    final response = await ApiClient.instance.dio.get('${_path(id)}/duplicates');
    return _items(response.data is Map ? response.data['data'] : null);
  }

  Future<List<Map<String, dynamic>>> potentialDuplicates(String id) async {
    final response = await ApiClient.instance.dio.get(
      '${_path(id)}/potential-duplicates',
    );
    final data = response.data is Map ? response.data['data'] : null;
    if (data is! Map) throw const ApiException('تعذر قراءة البلاغات المحتملة.');
    return _items(data['potentialReport']);
  }

  Future<void> review(String id, String parentId, bool duplicate) async {
    await ApiClient.instance.dio.post(
      '${_path(id)}/duplication/${Uri.encodeComponent(parentId)}/confirmation',
      data: {'report1': id, 'report2': parentId, 'isDuplicate': duplicate},
    );
  }

  Future<void> unlink(String id, String notes) async {
    await ApiClient.instance.dio.patch(
      '${_path(id)}/duplication/unlink',
      data: {'reportId': id, 'notes': notes.trim()},
    );
  }

  Future<void> updateStatus(String id, int status, String notes) async {
    if (!const [0, 1, 3, 4, 5].contains(status) ||
        (status == 5 && notes.trim().isEmpty)) {
      throw const ApiException('الحالة أو سبب الرفض غير صالح.');
    }

    await ApiClient.instance.dio.patch(
      '${_path(id)}/status',
      data: {'status': status, 'notes': notes.trim()},
    );
  }

  Future<void> transfer(
    String id,
    int organizationId,
    int issueTypeId,
    String notes,
  ) async {
    await ApiClient.instance.dio.patch(
      '${_path(id)}/transfer',
      data: {
        'reportId': id,
        'organizationId': organizationId,
        'issueTypeId': issueTypeId,
        'notes': notes.trim(),
      },
    );
  }

  List<Map<String, dynamic>> _items(dynamic data) {
    if (data is! List || data.any((item) => item is! Map)) {
      throw const ApiException('تعذر قراءة قائمة البلاغات.');
    }
    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }
}
