import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fix_my_city_application/core/network/api_client.dart';
import 'package:fix_my_city_application/features/admin/data/repositories/admin_repository.dart';
import 'package:fix_my_city_application/features/employee/data/organization_report_repository.dart';
import 'package:fix_my_city_application/features/reports/data/repositories/report_repository.dart';

class _LoopbackOverrides extends HttpOverrides {}
typedef _Request = (String, String, String?, Map<String, String>, Map<String, dynamic>?);

Future<void> _withServer(
  Future<void> Function(HttpRequest request, List<_Request> calls) respond,
  Future<void> Function(List<_Request> calls) run,
) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  FlutterSecureStorage.setMockInitialValues({});
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final oldUrl = ApiClient.baseUrl;
  final calls = <_Request>[];
  addTearDown(() async {
    await server.close(force: true);
    await ApiClient.configureBaseUrl(oldUrl);
  });
  server.listen((request) async {
    final body = await utf8.decoder.bind(request).join();
    calls.add((request.method, request.uri.path,
      request.headers.value(HttpHeaders.authorizationHeader), request.uri.queryParameters,
      body.isEmpty ? null : Map<String, dynamic>.from(jsonDecode(body) as Map)));
    await respond(request, calls);
    await request.response.close();
  });
  await ApiClient.configureBaseUrl('http://127.0.0.1:${server.port}');
  const storage = FlutterSecureStorage();
  await storage.write(key: 'fixmycity_access_token', value: 'test-access');
  await storage.write(key: 'fixmycity_refresh_token', value: 'test-refresh');
  await HttpOverrides.runWithHttpOverrides(() => run(calls), _LoopbackOverrides());
}

void _json(HttpRequest request, dynamic data) {
  request.response.headers.contentType = ContentType.json;
  request.response.write(jsonEncode({'isSuccessed': true, 'data': data}));
}

void main() {
  const managerId = 'f84561dd-a9df-40aa-aad0-91e567ae54a7';
  const reportId = '49b24b83-40e0-46ad-aed8-fc9eada0f3dd';
  const parentId = '2ab243dc-c74a-42ff-9cd2-a27ae3472d68';

  test('all 12 SysAdmin endpoints use correct methods, DTOs and bearer credentials', () async {
    await _withServer((request, _) async {
      switch ((request.method, request.uri.path)) {
        case ('GET', '/api/Admin/organizations'):
          _json(request, [{'id': 5, 'organizationName': 'Roads', 'organizationDescription': 'Road repair',
            'managerName': null, 'supportedIssuesCount': 1, 'isActive': true}]);
        case ('GET', '/api/Admin/organizations/5'):
          _json(request, {'name': 'Roads', 'description': 'Road repair', 'regions': [2],
            'issues': [{'id': 4, 'name': 'Potholes'}], 'managerName': ''});
        case ('GET', '/api/Admin/issues'):
          _json(request, [{'id': 4, 'name': 'Potholes', 'code': 'ROAD_DAMAGE', 'description': 'Road damage'}]);
        case ('GET', '/api/Admin/issues/4'):
          _json(request, {'id': 4, 'name': 'Potholes', 'code': 'ROAD_DAMAGE', 'description': 'Road damage'});
        case ('GET', '/api/Admin/organizations/5/manager'):
          _json(request, {'userId': managerId, 'fullName': 'Manager', 'phoneNumber': null, 'email': null});
        default:
          request.response.statusCode = HttpStatus.noContent;
      }
    }, (calls) async {
      const repo = AdminRepository();
      final rows = await repo.getOrganizations(page: 2, size: 20, region: 2);
      expect(rows.single.id, 5);
      expect(rows.single.supportedIssuesCount, 1);
      final details = await repo.getOrganization(rows.single);
      expect(details.regions, [2]);
      expect(details.issues.single.id, 4);
      await repo.createOrganization(name: 'Roads', description: 'Repair', regions: [2], issueIds: [4]);
      await repo.updateOrganization(5, name: 'Roads II', description: 'Repair', regions: [2, 3], issueIds: [4]);
      await repo.setOrganizationStatus(5, false);
      final types = await repo.getIssues();
      expect(types.single.code, 'ROAD_DAMAGE');
      expect((await repo.getIssue(4)).id, 4);
      await repo.createIssue('Name', 'CODE', 'Description');
      await repo.updateIssue(4, 'Edited', 'CODE', 'Description');
      expect((await repo.getManager(5))?.userId, managerId);
      await repo.addManager(5, managerId);
      await repo.removeManager(5, managerId);
      expect(calls.map((c) => (c.$1, c.$2)).toList(), [
        ('GET', '/api/Admin/organizations'),
        ('GET', '/api/Admin/organizations/5'),
        ('POST', '/api/Admin/organizations/create'),
        ('PATCH', '/api/Admin/organizations/5/edit'),
        ('PATCH', '/api/Admin/organizations/5/status'),
        ('GET', '/api/Admin/issues'),
        ('GET', '/api/Admin/issues/4'),
        ('POST', '/api/Admin/issues/create'),
        ('PATCH', '/api/Admin/issues/4/edit'),
        ('GET', '/api/Admin/organizations/5/manager'),
        ('POST', '/api/Admin/organizations/5/managers'),
        ('DELETE', '/api/Admin/organizations/5/managers/$managerId'),
      ]);
      expect(calls.every((c) => c.$3 == 'Bearer test-access'), isTrue);
      expect(calls[0].$4, {'page': '2', 'size': '20', 'Regions': '2'});
      expect(calls[2].$5?['region'], [2]);
      expect((calls[2].$5?['issues'] as List).single['issueId'], 4);
      expect(calls[3].$5, {'name': 'Roads II', 'description': 'Repair', 'regions': [2, 3], 'issuesTypes': [4]});
      expect(calls[4].$5, {'isActive': false});
      expect(calls[7].$5, {'name': 'Name', 'code': 'CODE', 'description': 'Description'});
      expect(calls[10].$5, {'managerId': managerId});
    });
  });

  test('OrgAdmin status and duplication endpoints use child and parent IDs correctly', () async {
    await _withServer((request, _) async {
      if (request.uri.path.endsWith('/potential-duplicates')) {
        _json(request, {'potentialReport': [{'id': parentId, 'trackingNumber': 'R-1', 'status': 1}]});
      } else if (request.method == 'GET') {
        _json(request, [{'id': reportId, 'trackingNumber': 'R-2', 'status': 1}]);
      } else {
        request.response.statusCode = HttpStatus.noContent;
      }
    }, (calls) async {
      const repo = OrganizationReportRepository();
      expect((await repo.potentialDuplicates(reportId)).single['id'], parentId);
      expect((await repo.duplicates(parentId)).single['id'], reportId);
      await repo.review(reportId, parentId, true);
      await repo.review(reportId, parentId, false);
      await repo.unlink(reportId, ' Wrong relation ');
      await repo.updateStatus(reportId, 1, 'Approved');
      await expectLater(repo.updateStatus(reportId, 5, ' '), throwsA(isA<ApiException>()));
      expect(calls.map((c) => (c.$1, c.$2)).toList(), [
        ('GET', '/api/Reports/$reportId/potential-duplicates'),
        ('GET', '/api/Reports/$parentId/duplicates'),
        ('POST', '/api/Reports/$reportId/duplication/$parentId/confirmation'),
        ('POST', '/api/Reports/$reportId/duplication/$parentId/confirmation'),
        ('PATCH', '/api/Reports/$reportId/duplication/unlink'),
        ('PATCH', '/api/Reports/$reportId/status'),
      ]);
      expect(calls[2].$5, {'report1': reportId, 'report2': parentId, 'isDuplicate': true});
      expect(calls[3].$5?['isDuplicate'], false);
      expect(calls[4].$5, {'reportId': reportId, 'notes': 'Wrong relation'});
      expect(calls[5].$5, {'status': 1, 'notes': 'Approved'});
      expect(calls.every((c) => c.$3 == 'Bearer test-access'), isTrue);
    });
  });

  test('attachment request reads bytes and logout uses bearer and refresh token', () async {
    await _withServer((request, _) async {
      if (request.method == 'GET') {
        request.response.headers.contentType = ContentType('image', 'png');
        request.response.add([1, 2, 3, 4]);
      } else {
        request.response.statusCode = HttpStatus.noContent;
      }
    }, (calls) async {
      final bytes = await const ReportRepository().getAttachment(reportId, 'photo.png');
      expect(bytes, [1, 2, 3, 4]);
      await ApiClient.instance.logout();
      expect(calls[0].$2, '/api/Reports/$reportId/attachments/photo.png');
      expect(calls[0].$3, 'Bearer test-access');
      expect(calls[1].$1, 'POST');
      expect(calls[1].$2, '/api/Auth/logout');
      expect(calls[1].$3, 'Bearer test-access');
      expect(calls[1].$5, {'refreshToken': 'test-refresh'});
    });
  });

  test('expired access on logout revokes the rotated refresh token', () async {
    await _withServer((request, calls) async {
      if (request.uri.path.endsWith('/refresh')) {
        _json(request, {'accessToken': 'rotated-access', 'refreshToken': 'rotated-refresh'});
      } else if (request.headers.value(HttpHeaders.authorizationHeader) == 'Bearer test-access') {
        request.response.statusCode = HttpStatus.unauthorized;
      } else {
        request.response.statusCode = HttpStatus.noContent;
      }
    }, (calls) async {
      await ApiClient.instance.logout();
      expect(calls.map((c) => c.$2), ['/api/Auth/logout', '/api/Auth/refresh', '/api/Auth/logout']);
      expect(calls.last.$3, 'Bearer rotated-access');
      expect(calls.last.$5, {'refreshToken': 'rotated-refresh'});
    });
  });
}
