// طبقة الربط بين نموذج البلاغ وRepository؛ تعيد رقم التتبع بعد نجاح الخادم.
import 'package:latlong2/latlong.dart';

import 'package:fix_my_city_application/core/models/creation_options.dart';
import 'package:fix_my_city_application/core/repositories/report_repository.dart';

class ReportSubmission {
  const ReportSubmission();
  Future<String> submit({
    required OrganizationOption organization,
    required IssueOption issue,
    required LatLng location,
    required String description,
    required String imagePath,
  }) => const ReportRepository().createReport(
    organization: organization, issue: issue, location: location,
    description: description, imagePath: imagePath,
  );
}
