import 'package:latlong2/latlong.dart';
import '../../../core/network/report_repository.dart';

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
