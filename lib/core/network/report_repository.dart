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


/// A report as returned by GET /api/Reports/my.
class UserReportListItem {
  final String id;
  final String trackingNumber;
  final int issueTypeId;
  final int organizationId;
  final String status;
  final DateTime? createdAt;

  const UserReportListItem({
    required this.id,
    required this.trackingNumber,
    required this.issueTypeId,
    required this.organizationId,
    required this.status,
    required this.createdAt,
  });

  factory UserReportListItem.fromJson(Map value) {
    int asInt(dynamic value) =>
        value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;
    return UserReportListItem(
      id: value['id']?.toString() ?? '',
      trackingNumber: value['trackingNumber']?.toString() ?? '',
      issueTypeId: asInt(value['issueType']),
      organizationId: asInt(value['organizationName']),
      status: value['status']?.toString() ?? '',
      createdAt: DateTime.tryParse(value['createdAt']?.toString() ?? ''),
    );
  }

  String get statusLabel {
    switch (status.toLowerCase()) {
      case '0':
      case 'underreview':
        return 'قيد المراجعة';
      case '1':
      case 'new':
        return 'جديد';
      case '3':
      case 'inprogress':
        return 'قيد التنفيذ';
      case '4':
      case 'resolved':
        return 'تم الحل';
      case '5':
      case 'rejected':
        return 'مرفوض';
      default:
        return status.isEmpty ? 'غير معروف' : status;
    }
  }

  String get formattedDate {
    final date = createdAt?.toLocal();
    if (date == null) return 'تاريخ غير متاح';
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year}  '
        '${two(date.hour)}:${two(date.minute)}';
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
