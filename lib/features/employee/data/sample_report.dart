// نموذج البلاغ المستخدم في واجهات مسؤول المؤسسة، وتُملأ بياناته من Backend.
class SampleReport {
  SampleReport({
    required this.id,
    this.trackingNumber,
    required this.title,
    required this.description,
    required this.location,
    required this.area,
    required this.landmark,
    required this.date,
    required this.category,
    required this.mapX,
    required this.mapY,
    required this.status,
    this.department = 'مديرية الأشغال العامة',
    this.possibleDuplicateIds = const [],
    this.duplicateDistance = '',
    this.duplicateSimilarity = '',
    this.lastUpdated = '',
    List<String>? actionHistory,
    this.latitude,
    this.longitude,
  }) : actionHistory = actionHistory ?? [];

  final String id;
  final String? trackingNumber;
  final String title;
  final String description;
  final String location;
  final String area;
  final String landmark;
  final String date;
  final String category;
  final double mapX;
  final double mapY;
  final List<String> possibleDuplicateIds;
  final String duplicateDistance;
  final String duplicateSimilarity;
  String status;
  String department;
  String lastUpdated;
  final List<String> actionHistory;
  final double? latitude;
  final double? longitude;
}
