import 'package:latlong2/latlong.dart';
import '../../../../core/network/report_repository.dart';

class CreationOptionsController {
  const CreationOptionsController();
  Future<CreationOptions> load(LatLng location) =>
      const ReportRepository().getCreationOptions(location);
}
