// يطلب من Repository الجهات وأنواع المشاكل المتاحة حسب الإحداثيات.
import 'package:latlong2/latlong.dart';

import 'package:fix_my_city_application/core/repositories/report_repository.dart';
import 'package:fix_my_city_application/core/models/creation_options.dart';

class CreationOptionsController {
  const CreationOptionsController();
  Future<CreationOptions> load(LatLng location) =>
      const ReportRepository().getCreationOptions(location);
}
