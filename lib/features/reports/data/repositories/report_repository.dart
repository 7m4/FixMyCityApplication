import 'package:latlong2/latlong.dart';
import '../../../../core/network/api_client.dart';
import '../../../report_creation/data/models/creation_options.dart';
import '../models/user_report_list_item.dart';
export '../../../report_creation/data/models/creation_options.dart';
export '../models/user_report_list_item.dart';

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


/// Pagination is performed on the server; no total count is required.
extension UserReportsRepository on ReportRepository {
  Future<List<UserReportListItem>> getMyReports({
    required int page,
    int size = 10,
  }) async {
    final response = await ApiClient.instance.get(
      '/api/Reports/my',
      query: {'Page': '$page', 'Size': '$size'},
    );
    final data = response['data'];
    if (data is! List) {
      throw const ApiException('تعذر قراءة قائمة البلاغات من الخادم.');
    }
    return data.map((item) {
      if (item is! Map) {
        throw const ApiException('بيانات البلاغات المسترجعة غير صالحة.');
      }
      return UserReportListItem.fromJson(item);
    }).toList();
  }
}
