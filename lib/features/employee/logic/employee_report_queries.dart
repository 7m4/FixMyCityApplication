// منطق العمل ضمن مسؤول المؤسسة؛ فصل العمليات عن بناء الواجهة.
import 'package:fix_my_city_application/features/employee/data/employee_reports_data.dart';

class EmployeeReportQueries {
  EmployeeReportQueries._();
  static int count(List<SampleReport> reports, String status) =>
      reports.where((report) => report.status == status).length;
  static List<SampleReport> filter(List<SampleReport> reports, String filter) {
    if (filter == 'الكل') return reports;
    final status = filter == 'المنتهية' ? 'تم الحل' : filter;
    return reports.where((report) => report.status == status).toList();
  }
  static SampleReport primary(List<SampleReport> reports, String id) =>
      reports.firstWhere((report) => report.id == id, orElse: () => reports.first);
  static List<SampleReport> duplicates(List<SampleReport> reports, SampleReport primary) =>
      primary.possibleDuplicateIds
          .map((id) => reports.where((report) => report.id == id))
          .where((matches) => matches.isNotEmpty)
          .map((matches) => matches.first).toList();
  static List<SampleReport> mapFilter(List<SampleReport> reports, String status, String area) =>
      reports.where((report) =>
          (status == 'جميع الحالات' || report.status == status) &&
          (area == 'كل المناطق' || report.area == area)).toList();
}
