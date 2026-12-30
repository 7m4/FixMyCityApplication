// تحويل بيانات البلاغ القادمة من Repository إلى نموذج العرض الخاص بمسؤول المؤسسة.
import 'package:fix_my_city_application/core/models/employee_report.dart';
import 'package:fix_my_city_application/core/repositories/report_repository.dart';

class EmployeeReportMapper {
  EmployeeReportMapper._();

  static EmployeeReport fromJson(
    Map<String, dynamic> row, {
    List<String> history = const [],
  }) {
    final label = reportStatusLabel(row['status']);
    return EmployeeReport(
      id: row['id'].toString(),
      trackingNumber: row['trackingNumber']?.toString(),
      title: (row['issueTypeName'] ?? 'بلاغ رقم ${row['trackingNumber']}').toString(),
      description: (row['description'] ?? '').toString(),
      location: (row['address'] ?? row['location'])?.toString() ??
          (row['latitude'] == null ? 'غير متاح' : '${row['latitude']}, ${row['longitude']}'),
      landmark: row['landmark']?.toString() ?? 'غير متاح',
      date: (row['createdAt'] ?? '').toString(),
      category: (row['issueTypeName'] ?? row['issueType'] ?? '').toString(),
      latitude: double.tryParse(row['latitude']?.toString() ?? ''),
      longitude: double.tryParse(row['longitude']?.toString() ?? ''),
      status: label == 'قيد التنفيذ' ? 'قيد العمل' : label,
      department: row['organizationName'] is String
          ? row['organizationName'] as String
          : 'غير محدد',
      lastUpdated: (row['updatedAt'] ?? '').toString(),
      actionHistory: List.of(history),
    );
  }
}
