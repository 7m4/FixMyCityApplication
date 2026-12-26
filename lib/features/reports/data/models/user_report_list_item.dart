import 'package:fix_my_city_application/core/utilities/getters.dart';

/// A report as returned by GET /api/Reports/my.
/// Status remains the numeric ReportStatus enum value from the backend.
class UserReportListItem {
  final String id;
  final String trackingNumber;
  final int issueTypeId;
  final int organizationId;
  final int status;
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
    int asInt(dynamic item) => item is num
        ? item.toInt()
        : int.tryParse(item?.toString() ?? '') ?? 0;

    return UserReportListItem(
      id: value['id']?.toString() ?? '',
      trackingNumber: value['trackingNumber']?.toString() ?? '',
      issueTypeId: asInt(value['issueType']),
      organizationId: asInt(value['organizationName']),
      status: asInt(value['status']),
      createdAt: DateTime.tryParse(value['createdAt']?.toString() ?? ''),
    );
  }

  String get statusLabel => Getters.reportStatusLabel(status);

  String get formattedDate {
    final date = createdAt?.toLocal();
    if (date == null) return 'تاريخ غير متاح';
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year}  '
        '${two(date.hour)}:${two(date.minute)}';
  }
}
