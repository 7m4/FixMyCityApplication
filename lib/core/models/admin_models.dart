// طبقة البيانات ضمن مدير النظام؛ تحويل واسترجاع بيانات الميزة.
const regionNames = <int, String>{
  1: 'عمّان',
  2: 'الزرقاء',
  3: 'إربد',
  4: 'البلقاء',
  5: 'مادبا',
  6: 'المفرق',
  7: 'جرش',
  8: 'عجلون',
  9: 'الكرك',
  10: 'الطفيلة',
  11: 'معان',
  12: 'العقبة',
};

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

class OrganizationManager {
  const OrganizationManager(
    this.userId,
    this.fullName,
    this.phoneNumber,
    this.email,
  );
  final String userId;
  final String fullName;
  final String? phoneNumber;
  final String? email;
  factory OrganizationManager.fromJson(Map<String, dynamic> data) =>
      OrganizationManager(
        data['userId'].toString(),
        data['fullName']?.toString() ?? '',
        data['phoneNumber']?.toString(),
        data['email']?.toString(),
      );
}

class CityReport {
  final String id;
  final String title;
  final String department;
  final String status;
  final String location;
  final String date;
  const CityReport(
    this.id,
    this.title,
    this.department,
    this.status,
    this.location,
    this.date,
  );
}


class AdminMapReport {
  const AdminMapReport({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.status,
  });

  final String id;
  final double latitude;
  final double longitude;
  final int status;

  bool get hasLocation =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude.abs() <= 90 &&
      longitude.abs() <= 180;

  factory AdminMapReport.fromJson(Map<String, dynamic> json) => AdminMapReport(
    id: json['id']?.toString() ?? '',
    latitude: (json['latitude'] as num?)?.toDouble() ?? double.nan,
    longitude: (json['longitude'] as num?)?.toDouble() ?? double.nan,
    status: int.tryParse('${json['status']}') ?? -1,
  );
}

class AdminReportMapResult {
  const AdminReportMapResult({
    required this.items,
    required this.totalCount,
    required this.isTruncated,
  });

  final List<AdminMapReport> items;
  final int totalCount;
  final bool isTruncated;
}
