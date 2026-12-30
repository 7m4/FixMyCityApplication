// Repository مدير النظام: إدارة الجهات وأنواع المشاكل والمسؤولين.
import 'package:fix_my_city_application/core/network/api_client.dart';
import 'package:fix_my_city_application/core/network/api_exception.dart';
import 'package:fix_my_city_application/core/models/admin_models.dart';

class AdminRepository {
  const AdminRepository();

  static const _organizations = '/api/Admin/organizations';
  static const _issues = '/api/Admin/issues';

  Future<List<Department>> getOrganizations({
    int page = 1,
    int size = 20,
    int? region,
  }) async {
    final response = await ApiClient.instance.dio.get(
      _organizations,
      queryParameters: {
        'page': page,
        'size': size,
        if (region != null) 'Regions': region,
      },
    );
    return _list(response.data).map(Department.fromRow).toList();
  }

  Future<Department> getOrganization(Department row) async {
    final response = await ApiClient.instance.dio.get('$_organizations/${row.id}');
    return Department.fromDetails(row, _object(response.data));
  }

  Future<void> createOrganization({
    required String name,
    required String description,
    required List<int> regions,
    required List<int> issueIds,
    List<String> managerIds = const [],
  }) async {
    await ApiClient.instance.dio.post(
      '$_organizations/create',
      data: {
        'name': name.trim(),
        'description': description.trim(),
        'region': regions,
        'managerIds': managerIds,
        'issues': [
          for (final id in issueIds)
            {
              'organizationId': 0,
              'issueId': id,
              'createdAt': DateTime.now().toUtc().toIso8601String(),
              'isEnabled': true,
            },
        ],
      },
    );
  }

  Future<void> updateOrganization(
    int id, {
    required String name,
    required String description,
    required List<int> regions,
    required List<int> issueIds,
  }) async {
    await ApiClient.instance.dio.patch(
      '$_organizations/$id/edit',
      data: {
        'name': name.trim(),
        'description': description.trim(),
        'regions': regions,
        'issuesTypes': issueIds,
      },
    );
  }

  Future<void> setOrganizationStatus(int id, bool active) async {
    await ApiClient.instance.dio.patch(
      '$_organizations/$id/status',
      data: {'isActive': active},
    );
  }

  Future<List<ReportType>> getIssues({int page = 1, int size = 20}) async {
    final response = await ApiClient.instance.dio.get(
      _issues,
      queryParameters: {'page': page, 'size': size},
    );
    return _list(response.data).map(ReportType.fromJson).toList();
  }

  Future<List<ReportType>> getAllIssues() async {
    const size = 100;
    final result = <ReportType>[];
    for (var page = 1; ; page++) {
      final rows = await getIssues(page: page, size: size);
      result.addAll(rows);
      if (rows.length < size) return result;
    }
  }

  Future<ReportType> getIssue(int id) async {
    final response = await ApiClient.instance.dio.get('$_issues/$id');
    return ReportType.fromJson(_object(response.data));
  }

  Future<void> createIssue(String name, String code, String description) async {
    await ApiClient.instance.dio.post(
      '$_issues/create',
      data: {
        'name': name.trim(),
        'code': code.trim(),
        'description': description.trim(),
      },
    );
  }

  Future<void> updateIssue(
    int id,
    String name,
    String code,
    String description,
  ) async {
    await ApiClient.instance.dio.patch(
      '$_issues/$id/edit',
      data: {
        'name': name.trim(),
        'code': code.trim(),
        'description': description.trim(),
      },
    );
  }

  Future<AdminReportMapResult> getReportMap({
    required double minLatitude,
    required double maxLatitude,
    required double minLongitude,
    required double maxLongitude,
    int? status,
    int? organizationId,
    int? issueTypeId,
    int? region,
    int maxItems = 2000,
  }) async {
    final response = await ApiClient.instance.dio.get(
      '/api/Admin/reports/map',
      queryParameters: {
        'MinLatitude': minLatitude,
        'MaxLatitude': maxLatitude,
        'MinLongitude': minLongitude,
        'MaxLongitude': maxLongitude,
        if (status != null) 'Status': status,
        if (organizationId != null) 'OrganizationId': organizationId,
        if (issueTypeId != null) 'IssueTypeId': issueTypeId,
        if (region != null) 'Region': region,
        'MaxItems': maxItems,
      },
    );

    final data = response.data is Map ? response.data['data'] : null;
    if (data is! Map || data['items'] is! List) {
      throw const ApiException('تعذر قراءة مواقع البلاغات من الخادم.');
    }

    return AdminReportMapResult(
      items: (data['items'] as List)
          .whereType<Map>()
          .map((item) => AdminMapReport.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      totalCount: int.tryParse('${data['totalCount']}') ?? 0,
      isTruncated: data['isTruncated'] == true,
    );
  }

  Future<Map<String, dynamic>> getAdminReportDetails(String reportId) async {
    final response = await ApiClient.instance.dio.get(
      '/api/Admin/reports/${Uri.encodeComponent(reportId)}',
    );
    return _object(response.data);
  }

  Future<List<OrganizationManager>> getManagers(int organizationId) async {
    final response = await ApiClient.instance.dio.get(
      '$_organizations/$organizationId/manager',
    );
    final body = response.data;
    final data = body is Map ? body['data'] : null;
    if (data == null) return [];
    if (data is List) {
      return data.whereType<Map>().map((item) =>
        OrganizationManager.fromJson(Map<String, dynamic>.from(item))).toList();
    }
    if (data is Map) {
      final managers = data['managers'];
      if (managers is List) {
        return managers.whereType<Map>().map((item) =>
          OrganizationManager.fromJson(Map<String, dynamic>.from(item))).toList();
      }
      return [OrganizationManager.fromJson(Map<String, dynamic>.from(data))];
    }
    throw const ApiException('استجابة المسؤولين من الخادم غير صالحة.');
  }

  Future<OrganizationManager> searchManager(String nationalId) async {
    final response = await ApiClient.instance.dio.post(
      '/api/Admin/users/manager/search',
      data: {'nationalId': nationalId.trim()},
    );
    final data = _object(response.data);
    return OrganizationManager(
      data['id'].toString(),
      data['name']?.toString() ?? '',
      null,
      null,
    );
  }

  Future<void> addManager(int organizationId, String managerId) async {
    await ApiClient.instance.dio.post(
      '$_organizations/$organizationId/managers',
      data: {'managerId': managerId.trim()},
    );
  }

  Future<void> removeManager(int organizationId, String managerId) async {
    await ApiClient.instance.dio.delete(
      '$_organizations/$organizationId/managers/${Uri.encodeComponent(managerId)}',
    );
  }

  Map<String, dynamic> _object(dynamic response) {
    final data = response is Map ? response['data'] : null;
    if (data is! Map) throw const ApiException('استجابة الخادم غير صالحة.');
    return Map<String, dynamic>.from(data);
  }

  List<Map<String, dynamic>> _list(dynamic response) {
    final data = response is Map ? response['data'] : null;
    if (data is! List || data.any((row) => row is! Map)) {
      throw const ApiException('تعذر قراءة القائمة من الخادم.');
    }
    return data.map((row) => Map<String, dynamic>.from(row as Map)).toList();
  }
}
