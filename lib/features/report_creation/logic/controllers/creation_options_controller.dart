// يطلب من Repository الجهات وأنواع المشاكل المتاحة حسب الإحداثيات.
import 'package:latlong2/latlong.dart';

import 'package:fix_my_city_application/features/reports/data/repositories/report_repository.dart';

class CreationOptionsController {
  const CreationOptionsController();
  Future<CreationOptions> load(LatLng location) =>
      const ReportRepository().getCreationOptions(location);
}
