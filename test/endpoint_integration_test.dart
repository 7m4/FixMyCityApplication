import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:latlong2/latlong.dart';
import 'package:fix_my_city_application/core/network/api_client.dart';
import 'package:fix_my_city_application/features/employee/data/organization_report_repository.dart';
import 'package:fix_my_city_application/features/reports/data/repositories/report_repository.dart'
    show ReportRepository;
import 'package:fix_my_city_application/features/admin/presentation/screens/admin_shell.dart';
import 'package:fix_my_city_application/features/admin/data/repositories/admin_repository.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_application/features/employee/data/employee_reports_data.dart';
import 'package:fix_my_city_application/features/employee/presentation/screens/transfer_report_screen.dart';
import 'package:fix_my_city_application/features/home/presentation/screens/home_screen.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';
import 'package:fix_my_city_application/features/reports/data/models/user_report_list_item.dart';

class _LoopbackHttpOverrides extends HttpOverrides {}

class _TestAdminRepository extends AdminRepository {
  const _TestAdminRepository();
  @override
  Future<List<Department>> getOrganizations({int page = 1, int size = 20, int? region}) async => [
    const Department(id: 7, name: 'Server department', description: 'Server description',
      manager: 'Manager', active: true, supportedIssuesCount: 2),
  ];
}

void main() {
  const options = CreationOptions(
    [
      OrganizationOption(1, 'Current department'),
      OrganizationOption(2, 'Receiving department'),
      OrganizationOption(3, 'No supported issue'),
    ],
    [IssueOption(7, 1, 'Current issue'), IssueOption(8, 2, 'Receiving issue')],
  );

  test('transfer choices are valid organization and issue pairs', () {
    final result = options.forTransfer(
      currentOrganizationId: 1,
      currentOrganizationName: 'Renamed department',
    );
    expect(result.organizations.map((o) => o.id), [2]);
    expect(result.issues.map((i) => i.id), [8]);
  });

  test(
    'transfer contract sends coordinates, bearer and the JSON payload',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      FlutterSecureStorage.setMockInitialValues({});
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final requests =
          <(String, String, String?, Map<String, String>, String)>[];
      final originalBaseUrl = ApiClient.baseUrl;
      addTearDown(() async {
        await server.close(force: true);
        await ApiClient.configureBaseUrl(originalBaseUrl);
      });
      server.listen((request) async {
        final body = await utf8.decoder.bind(request).join();
        requests.add((
          request.method,
          request.uri.path,
          request.headers.value(HttpHeaders.authorizationHeader),
          request.uri.queryParameters,
          body,
        ));
        if (request.method == 'GET') {
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode({
              'data': {
                'organizations': [
                  {'id': 2, 'name': 'Receiving department'},
                ],
                'issueTypes': [
                  {'id': 8, 'name': 'Issue', 'organizationId': 2},
                ],
              },
            }),
          );
        } else {
          request.response.statusCode = HttpStatus.noContent;
        }
        await request.response.close();
      });
      await ApiClient.configureBaseUrl('http://127.0.0.1:${server.port}');
      const storage = FlutterSecureStorage();
      await storage.write(key: 'fixmycity_access_token', value: 'test-token');
      await HttpOverrides.runWithHttpOverrides(() async {
        final options = await const ReportRepository().getCreationOptions(
          const LatLng(31.95, 35.93),
        );
        await const OrganizationReportRepository().transfer(
          'report-id',
          options.organizations.single.id,
          options.issues.single.id,
          ' Reason ',
        );
      }, _LoopbackHttpOverrides());

      expect(requests[0].$1, 'GET');
      expect(requests[0].$2, '/api/Reports/creation-options');
      expect(requests[0].$3, 'Bearer test-token');
      expect(requests[0].$4, {'Latitude': '31.95', 'Longitude': '35.93'});
      expect(requests[1].$1, 'PATCH');
      expect(requests[1].$2, '/api/Reports/report-id/transfer');
      expect(jsonDecode(requests[1].$5), {
        'reportId': 'report-id',
        'organizationId': 2,
        'issueTypeId': 8,
        'notes': 'Reason',
      });
    },
  );

  testWidgets('citizen home shows up to three server reports and keeps RTL', (
    tester,
  ) async {
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: HomeScreen(
            onOpenReports: () => opened = true,
            loadRecent: () async => List.generate(
              4,
              (i) => UserReportListItem(
                id: 'report-$i',
                trackingNumber: 'R-00$i',
                issueTypeId: 1,
                organizationId: 1,
                status: '1',
                createdAt: null,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('R-000'), findsOneWidget);
    expect(find.text('R-002'), findsOneWidget);
    expect(find.text('R-003'), findsNothing);
    expect(
      Directionality.of(tester.element(find.text('ملخص البلاغات'))),
      TextDirection.rtl,
    );
    await tester.tap(find.text('الانتقال إلى بلاغاتي'));
    expect(opened, isTrue);
  });

  testWidgets('admin opens real management controls without fake statistics', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: AdminShell(repository: _TestAdminRepository())));
    await tester.pumpAndSettle();
    expect(
      find.text('إحصائيات البلاغات العامة غير متاحة حاليًا.'),
      findsOneWidget,
    );
    final add = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('إضافة قسم'),
        matching: find.byWidgetPredicate((widget) => widget is FilledButton),
      ),
    );
    expect(add.onPressed, isNotNull);
    expect(find.text('Server department'), findsOneWidget);
    expect(find.text('نسبة الإنجاز 0.0%'), findsNothing);
  });

  testWidgets(
    'transfer form starts blank and passes server IDs with the reason',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      (int, int, String)? submitted;
      var attempts = 0;
      final report = SampleReport(
        id: 'server-report-id',
        trackingNumber: 'R-110',
        title: 'Report',
        description: '',
        location: '',
        area: '',
        landmark: '',
        date: '',
        category: '',
        mapX: 0,
        mapY: 0,
        status: 'جديد',
        department: 'Current department',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (context) => Scaffold(
                    body: TransferReportScreen(
                      report: report,
                      options: options.forTransfer(currentOrganizationId: 1),
                      onTransfer: (organization, issue, notes) async {
                        if (attempts++ == 0) {
                          throw const ApiException('رفض الخادم التحويل.', 403);
                        }
                        submitted = (organization, issue, notes);
                      },
                      onCancel: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ),
              child: const Text('Open form'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open form'));
      await tester.pumpAndSettle();
      expect(find.text('R-110'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller?.text,
        isEmpty,
      );
      await tester.tap(find.byType(DropdownButtonFormField<int>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Receiving department').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<int>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Receiving issue').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Reason entered');
      await tester.pumpAndSettle();
      await tester.tap(find.text('تأكيد تحويل البلاغ'));
      await tester.pumpAndSettle();
      expect(submitted, isNull);
      expect(find.text('رفض الخادم التحويل.'), findsOneWidget);
      expect(find.text('تأكيد تحويل البلاغ'), findsOneWidget);
      await tester.tap(find.text('تأكيد تحويل البلاغ'));
      await tester.pumpAndSettle();
      expect(submitted, (2, 8, 'Reason entered'));
      expect(find.text('Open form'), findsOneWidget);
    },
  );
}
