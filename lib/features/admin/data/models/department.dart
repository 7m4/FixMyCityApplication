// نموذج المؤسسة وتفاصيلها في لوحة مدير النظام.
import 'report_type.dart';

int? _regionId(dynamic value) {
  final number = int.tryParse('$value');
  if (number != null) return number;

  const names = [
    'Amman',
    'Zarqa',
    'Irbid',
    'Balqa',
    'Madaba',
    'Mafraq',
    'Jerash',
    'Ajloun',
    'Karak',
    'Tafilah',
    'Maan',
    'Aqaba',
  ];
  final index = names.indexWhere(
    (name) => name.toLowerCase() == '$value'.toLowerCase(),
  );
  return index < 0 ? null : index + 1;
}

class Department {
  const Department({
    required this.id,
    required this.name,
    required this.description,
    required this.manager,
    required this.active,
    required this.supportedIssuesCount,
    this.regions = const [],
    this.issues = const [],
  });

  final int id;
  final String name;
  final String description;
  final String manager;
  final bool active;
  final int supportedIssuesCount;
  final List<int> regions;
  final List<ReportType> issues;

  factory Department.fromRow(Map<String, dynamic> row) => Department(
    id: row['id'] as int,
    name: row['organizationName']?.toString() ?? '',
    description: row['organizationDescription']?.toString() ?? '',
    manager: row['managerName']?.toString() ?? '',
    active: row['isActive'] == true,
    supportedIssuesCount: row['supportedIssuesCount'] as int? ?? 0,
  );

  factory Department.fromDetails(Department row, Map<String, dynamic> data) {
    final issues = (data['issues'] as List? ?? [])
        .whereType<Map>()
        .map((item) => ReportType.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    final regions = (data['regions'] as List? ?? [])
        .map(_regionId)
        .whereType<int>()
        .toList();

    return Department(
      id: row.id,
      name: data['name']?.toString() ?? row.name,
      description: data['description']?.toString() ?? '',
      manager: data['managerName']?.toString() ?? '',
      active: row.active,
      supportedIssuesCount: issues.length,
      issues: issues,
      regions: regions,
    );
  }

  Department withActive(bool active) => Department(
    id: id,
    name: name,
    description: description,
    manager: manager,
    active: active,
    supportedIssuesCount: supportedIssuesCount,
    regions: regions,
    issues: issues,
  );
}
