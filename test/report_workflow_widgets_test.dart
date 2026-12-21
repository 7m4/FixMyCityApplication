import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fix_my_city_application/features/employee/data/employee_reports_data.dart';
import 'package:fix_my_city_application/features/employee/data/organization_report_repository.dart';
import 'package:fix_my_city_application/features/employee/presentation/screens/duplicate_reports_screen.dart';
import 'package:fix_my_city_application/features/employee/presentation/screens/update_report_status_screen.dart';

class _LinkedRepo extends OrganizationReportRepository {
  int duplicateCalls = 0;
  @override
  Future<Map<String, dynamic>> details(String id) async => {
    'id': id, 'trackingNumber': id == 'child' ? 'R-CHILD' : 'R-PARENT',
    'status': 1, 'linkedToReportId': id == 'child' ? 'parent' : null,
    'linkedReportsCount': id == 'child' ? 0 : 1,
  };

  @override
  Future<List<Map<String, dynamic>>> duplicates(String id) async {
    duplicateCalls++;
    throw StateError('The server rejects duplicate lists on a child report');
  }
}

class _StatusRepo extends OrganizationReportRepository {
  (String, int, String)? saved;
  @override
  Future<void> updateStatus(String id, int status, String notes) async {
    saved = (id, status, notes);
  }
}

SampleReport _report(String status) => SampleReport(
  id: 'child', trackingNumber: 'R-CHILD', title: 'Report', description: '',
  location: '', area: '', landmark: '', date: '', category: '', mapX: 0, mapY: 0,
  status: status, department: 'Roads',
);

void main() {
  testWidgets('linked child displays its real parent without requesting an invalid child list', (tester) async {
    final repo = _LinkedRepo();
    await tester.pumpWidget(MaterialApp(home: DuplicateReportsScreen(report: _report('جديد'), repository: repo)));
    await tester.pumpAndSettle();
    expect(find.text('البلاغ الأساسي المرتبط'), findsOneWidget);
    expect(find.text('R-PARENT'), findsOneWidget);
    expect(find.text('فك الارتباط'), findsOneWidget);
    expect(repo.duplicateCalls, 0);
  });

  testWidgets('UnderReview can be accepted as New and saves through repository', (tester) async {
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = _StatusRepo();
    String? saved;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: UpdateReportStatusScreen(
      report: _report('بانتظار الموافقة'), repository: repo,
      onSave: (status, _, _) => saved = status, onCancel: () {},
    ))));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('جديد').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ تحديث الحالة'));
    await tester.pumpAndSettle();
    expect(repo.saved, ('child', 1, ''));
    expect(saved, 'جديد');
  });
}
