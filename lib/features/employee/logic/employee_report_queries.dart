// استعلامات محلية على البلاغات المحمّلة من الخادم.
import 'package:fix_my_city_application/core/models/employee_report.dart';

class EmployeeReportQueries {
  EmployeeReportQueries._();

  static int count(List<EmployeeReport> reports, String status) =>
      reports.where((report) => report.status == status).length;
}
