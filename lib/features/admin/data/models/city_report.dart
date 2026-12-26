// نموذج عرض بلاغ المدينة في لوحة مدير النظام.
class CityReport {
  final String id;
  final String title;
  final String department;
  final String status;
  final String location;
  final String date;
  final double? latitude;
  final double? longitude;

  bool get hasLocation => latitude != null && longitude != null;

  const CityReport(
    this.id,
    this.title,
    this.department,
    this.status,
    this.location,
    this.date, {
    this.latitude,
    this.longitude,
  });
}
