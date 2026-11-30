import 'package:flutter_test/flutter_test.dart';
import 'package:fix_my_city_application/features/reports/data/models/user_report_list_item.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';

void main() {
  test('creation options parse numeric identifiers', () {
    final org = OrganizationOption.fromJson({'id': 2, 'name': 'Roads'});
    final issue = IssueOption.fromJson({'id': 3, 'organizationId': 2, 'name': 'Pothole'});
    expect(org.id, issue.organizationId);
    expect(issue.id, 3);
  });
  test('report status and missing date have safe display labels', () {
    final report = UserReportListItem.fromJson({'status': 'resolved'});
    expect(report.statusLabel, 'تم الحل');
    expect(report.formattedDate, 'تاريخ غير متاح');
  });
}
