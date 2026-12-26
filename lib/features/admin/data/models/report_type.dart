// نموذج نوع المشكلة في لوحة مدير النظام.
class ReportType {
  const ReportType(this.name, this.code, this.description, {required this.id});

  final int id;
  final String name;
  final String code;
  final String description;

  factory ReportType.fromJson(Map<String, dynamic> data) => ReportType(
    data['name']?.toString() ?? '',
    data['code']?.toString() ?? '',
    data['description']?.toString() ?? '',
    id: data['id'] as int,
  );
}
