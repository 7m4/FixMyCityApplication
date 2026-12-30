// نموذج البلاغ المستخدم في شاشات مسؤول المؤسسة.
class EmployeeReport {
  EmployeeReport({
    required this.id,
    this.trackingNumber,
    required this.title,
    required this.description,
    required this.location,
    required this.landmark,
    required this.date,
    required this.category,
    required this.status,
    this.department = 'غير محدد',
    this.latitude,
    this.longitude,
    this.duplicateDistance = '',
    this.duplicateSimilarity = '',
    this.lastUpdated = '',
    List<String>? actionHistory,
  }) : actionHistory = actionHistory ?? [];

  final String id;
  final String? trackingNumber;
  final String title;
  final String description;
  final String location;
  final String landmark;
  final String date;
  final String category;
  final String duplicateDistance;
  final String duplicateSimilarity;
  String status;
  String department;
  String lastUpdated;
  final List<String> actionHistory;
  final double? latitude;
  final double? longitude;
}
