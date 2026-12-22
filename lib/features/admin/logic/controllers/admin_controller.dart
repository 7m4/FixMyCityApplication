// منطق العمل ضمن مدير النظام؛ فصل العمليات عن بناء الواجهة.
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';

/// Shared filtering logic for the existing (currently unavailable) city map.
class AdminController {
  AdminController._();

  static List<CityReport> filterReports(List<CityReport> reports, String department, String status) =>
      reports.where((r) => (department == 'كل الأقسام' || r.department == department) &&
          (status == 'جميع الحالات' || r.status == status)).toList();
}
