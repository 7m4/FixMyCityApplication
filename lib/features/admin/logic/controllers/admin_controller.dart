import '../../data/models/admin_models.dart';

class AdminController {
  final List<Department> departments = List.of(sampleDepartments());
  final List<ReportType> types = List.of(sampleReportTypes());
  final List<CityReport> reports = List.of(sampleCityReports());
  int get total => departments.fold(0, (sum, item) => sum + item.reports);
  int get solved => departments.fold(0, (sum, item) => sum + item.solved);
  void saveDepartment(Department result, {Department? existing}) {
    if (existing == null) {
      departments.add(result);
    } else {
      final index = departments.indexOf(existing);
      if (index >= 0) departments[index] = result;
    }
  }
  void addType(ReportType type) => types.add(type);
  void deleteDepartment(Department department) => departments.remove(department);
  static List<CityReport> filterReports(List<CityReport> reports, String department, String status) =>
      reports.where((r) => (department == 'كل الأقسام' || r.department == department) &&
          (status == 'جميع الحالات' || r.status == status)).toList();
}
