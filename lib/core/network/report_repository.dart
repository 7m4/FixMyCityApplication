import 'package:latlong2/latlong.dart';
import 'api_client.dart';

class OrganizationOption {
  final int id;
  final String name;
  const OrganizationOption(this.id, this.name);
  factory OrganizationOption.fromJson(Map value) =>
      OrganizationOption((value['id'] as num).toInt(), value['name'].toString());
}

class IssueOption {
  final int id;
  final int organizationId;
  final String name;
  const IssueOption(this.id, this.organizationId, this.name);
  factory IssueOption.fromJson(Map value) => IssueOption(
      (value['id'] as num).toInt(),
      (value['organizationId'] as num).toInt(),
      value['name'].toString());
}

class CreationOptions {
  final List<OrganizationOption> organizations;
  final List<IssueOption> issues;
  const CreationOptions(this.organizations, this.issues);
}

class ReportRepository {
  const ReportRepository();

  Future<CreationOptions> getCreationOptions(LatLng location) async {
    final response = await ApiClient.instance.get(
      '/api/Reports/creation-options',
      query: {
        'Latitude': location.latitude.toString(),
        'Longitude': location.longitude.toString()
      },
    );
    final data = response['data'];
    if (data is! Map) throw const ApiException('تعذر قراءة الجهات والمشاكل.');
    final orgs = data['organizations'];
    final issues = data['issueTypes'];
    return CreationOptions(
      orgs is List
          ? orgs.whereType<Map>().map(OrganizationOption.fromJson).toList()
          : [],
      issues is List
          ? issues.whereType<Map>().map(IssueOption.fromJson).toList()
          : [],
    );
  }

  Future<String> createReport({
    required OrganizationOption organization,
    required IssueOption issue,
    required LatLng location,
    required String description,
    required String imagePath,
  }) async {
    final response = await ApiClient.instance.uploadReport(
      organizationId: organization.id,
      issueTypeId: issue.id,
      latitude: location.latitude,
      longitude: location.longitude,
      description: description,
      imagePath: imagePath,
    );
    final data = response['data'];
    if (data is! Map || data['trackingNumber'] == null) {
      throw const ApiException('لم يرجع الخادم رقم تتبع البلاغ.');
    }
    return data['trackingNumber'].toString();
  }
}
