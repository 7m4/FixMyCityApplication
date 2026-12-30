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
    int asInt(dynamic value) => value is num
        ? value.toInt()
        : int.tryParse(value?.toString() ?? '') ?? 0;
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
