// Repository مدير النظام: إدارة الجهات وأنواع المشاكل والمسؤولين.
import 'package:fix_my_city_application/core/network/api_client.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';

/// SysAdmin routes return `Result<T>` wrappers; create, status and manager actions
/// may return 204 with no response body.
class AdminRepository {
  const AdminRepository();
  ApiClient get _api => ApiClient.instance;
  static const _organizations = '/api/Admin/organizations';
  static const _issues = '/api/Admin/issues';

  Future<List<Department>> getOrganizations({
    int page = 1,
    int size = 20,
    int? region,
  }) async {
    final result = await _api.get(
      _organizations,
      query: {
        'page': '$page',
        'size': '$size',
        if (region != null) 'Regions': '$region',
      },
    );
    return _list(result).map(Department.fromRow).toList();
  }

  Future<Department> getOrganization(Department row) async =>
      Department.fromDetails(
        row,
        _object(await _api.get('$_organizations/${row.id}')),
      );

  Future<void> createOrganization({
    required String name,
    required String description,
    required List<int> regions,
    required List<int> issueIds,
    String? managerId,
  }) async {
    // CreateOrganizationCommand expects Region and a collection of OrganizationIssueType.
    // The server supplies its generated organization ID and creation timestamp when linking.
    await _api.post(
      '$_organizations/create',
      body: {
        'name': name.trim(),
        'description': description.trim(),
        'region': regions,
        'managerId': managerId,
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
    await _api.patch(
      '$_organizations/$id/edit',
      body: {
        'name': name.trim(),
        'description': description.trim(),
        'regions': regions,
        'issuesTypes': issueIds,
      },
    );
  }

  Future<void> setOrganizationStatus(int id, bool active) async {
    await _api.patch('$_organizations/$id/status', body: {'isActive': active});
  }

  Future<List<ReportType>> getIssues({int page = 1, int size = 20}) async =>
      _list(await _api.get(_issues, query: {'page': '$page', 'size': '$size'}))
          .map(ReportType.fromJson)
          .toList();

  Future<List<ReportType>> getAllIssues() async {
    const size = 100;
    final result = <ReportType>[];
    for (var page = 1; ; page++) {
      final rows = await getIssues(page: page, size: size);
      result.addAll(rows);
      if (rows.length < size) return result;
    }
  }

  Future<ReportType> getIssue(int id) async =>
      ReportType.fromJson(_object(await _api.get('$_issues/$id')));

  Future<void> createIssue(String name, String code, String description) async {
    await _api.post(
      '$_issues/create',
      body: {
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
    await _api.patch(
      '$_issues/$id/edit',
      body: {
        'name': name.trim(),
        'code': code.trim(),
        'description': description.trim(),
      },
    );
  }

  // IMPLEMENT HERE: Backend does not currently expose GET /api/Admin/users/search.
  // Expected response: { "data": { "userId": "GUID", "fullName": "string",
  //   "phoneNumber": "string|null", "email": "string|null" } }.
  // userId must be a GUID string; the other fields are strings (phone/email nullable).
  // This request is already wired to the planned route; add the matching GET action in Backend.
  Future<OrganizationManager?> searchUserByNationalId(String nationalId) async {
    final result = await _api.get(
      '/api/Admin/users/search',
      query: {'nationalId': nationalId.trim()},
    );
    if (result['data'] == null) return null;
    return OrganizationManager.fromJson(_object(result));
  }

  // IMPLEMENT HERE: Backend currently exposes only GET /manager (single manager).
  // Add GET /api/Admin/organizations/{organizationId}/managers.
  // Expected response data: an array of objects:
  // [{ "userId": "GUID", "fullName": "string",
  //    "phoneNumber": "string|null", "email": "string|null" }].
  // userId is a GUID string; fullName is string; phoneNumber/email are nullable strings.
  // This method already calls the planned route and maps each row to OrganizationManager.
  Future<List<OrganizationManager>> getManagers(int organizationId) async {
    final result = await _api.get('$_organizations/$organizationId/managers');
    final data = result['data'];
    if (data is! List || data.any((item) => item is! Map)) {
      throw const ApiException('تعذر قراءة مديري المنظمة من الخادم.');
    }
    return data
        .map((item) => OrganizationManager.fromJson(
              Map<String, dynamic>.from(item as Map),
            ))
        .toList();
  }

  Future<OrganizationManager?> getManager(int organizationId) async {
    final result = await _api.get('$_organizations/$organizationId/manager');
    if (result['data'] == null) return null;
    return OrganizationManager.fromJson(_object(result));
  }

  Future<void> addManager(int organizationId, String managerId) async {
    await _api.post(
      '$_organizations/$organizationId/managers',
      body: {'managerId': managerId.trim()},
    );
  }

  Future<void> removeManager(int organizationId, String managerId) async {
    await _api.delete(
      '$_organizations/$organizationId/managers/${Uri.encodeComponent(managerId)}',
    );
  }

  Map<String, dynamic> _object(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is! Map) throw const ApiException('استجابة الخادم غير صالحة.');
    return Map<String, dynamic>.from(data);
  }

  List<Map<String, dynamic>> _list(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is! List || data.any((row) => row is! Map)) {
      throw const ApiException('تعذر قراءة القائمة من الخادم.');
    }
    return data.map((row) => Map<String, dynamic>.from(row as Map)).toList();
  }
}
