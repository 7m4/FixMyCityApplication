// بيانات تجريبية لإدارة الجهات وأنواع المشاكل في بوابة المسؤول العام.
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';

class AdminRepository {
  const AdminRepository();

  static final List<ReportType> _issues = [
    const ReportType('أضرار الطرق والحفر', 'ROAD', 'الحفر وتلف طبقة الإسفلت.', id: 1),
    const ReportType('أضرار الأرصفة', 'SIDEWALK', 'تلف الأرصفة وممرات المشاة.', id: 2),
    const ReportType('النظافة العامة', 'CLEAN', 'النفايات ومخلفات البناء.', id: 3),
    const ReportType('الإنارة العامة', 'LIGHT', 'أعطال أعمدة الإنارة.', id: 4),
  ];

  static final List<Department> _organizations = [
    Department(id: 1, name: 'مديرية الأشغال العامة', description: 'مسؤولة عن الطرق والأرصفة.', manager: 'مدير تجريبي', active: true, supportedIssuesCount: 2, regions: [2], issues: _issues.take(2).toList()),
    Department(id: 2, name: 'دائرة النظافة والبيئة', description: 'مسؤولة عن النظافة العامة.', manager: 'مدير تجريبي', active: true, supportedIssuesCount: 1, regions: [2], issues: [_issues[2]]),
    Department(id: 3, name: 'دائرة الكهرباء والإنارة', description: 'مسؤولة عن الإنارة العامة.', manager: 'مدير تجريبي', active: true, supportedIssuesCount: 1, regions: [2], issues: [_issues[3]]),
  ];

  Future<List<Department>> getOrganizations({int page = 1, int size = 20, int? region}) async {
    final rows = region == null ? _organizations : _organizations.where((item) => item.regions.contains(region)).toList();
    final start = (page - 1) * size;
    return rows.skip(start).take(size).toList();
  }

  Future<Department> getOrganization(Department row) async =>
      _organizations.where((item) => item.id == row.id).firstOrNull ?? row;

  Future<void> createOrganization({
    required String name,
    required String description,
    required List<int> regions,
    required List<int> issueIds,
    String? managerId,
  }) async {
    final issues = _issues.where((item) => issueIds.contains(item.id)).toList();
    _organizations.add(Department(
      id: (_organizations.map((item) => item.id).fold<int>(0, (a, b) => a > b ? a : b)) + 1,
      name: name.trim(),
      description: description.trim(),
      manager: managerId == null ? 'غير معيّن' : 'مدير تجريبي',
      active: true,
      supportedIssuesCount: issues.length,
      regions: regions,
      issues: issues,
    ));
  }

  Future<void> updateOrganization(int id, {required String name, required String description, required List<int> regions, required List<int> issueIds}) async {
    final index = _organizations.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final issues = _issues.where((item) => issueIds.contains(item.id)).toList();
    final old = _organizations[index];
    _organizations[index] = Department(id: id, name: name.trim(), description: description.trim(), manager: old.manager, active: old.active, supportedIssuesCount: issues.length, regions: regions, issues: issues);
  }

  Future<void> setOrganizationStatus(int id, bool active) async {
    final index = _organizations.indexWhere((item) => item.id == id);
    if (index >= 0) _organizations[index] = _organizations[index].withActive(active);
  }

  Future<List<ReportType>> getIssues({int page = 1, int size = 20}) async {
    final start = (page - 1) * size;
    return _issues.skip(start).take(size).toList();
  }

  Future<List<ReportType>> getAllIssues() async => List.unmodifiable(_issues);

  Future<ReportType> getIssue(int id) async =>
      _issues.where((item) => item.id == id).firstOrNull ?? (throw StateError('نوع المشكلة غير موجود.'));

  Future<void> createIssue(String name, String code, String description) async {
    final nextId = _issues.map((item) => item.id).fold<int>(0, (a, b) => a > b ? a : b) + 1;
    _issues.add(ReportType(name.trim(), code.trim(), description.trim(), id: nextId));
  }

  Future<void> updateIssue(int id, String name, String code, String description) async {
    final index = _issues.indexWhere((item) => item.id == id);
    if (index >= 0) _issues[index] = ReportType(name.trim(), code.trim(), description.trim(), id: id);
  }

  Future<OrganizationManager?> getManager(int organizationId) async =>
      OrganizationManager('demo-manager', 'مدير تجريبي', '0790000000', 'manager@fixmycity.local');

  Future<void> addManager(int organizationId, String managerId) async {}
  Future<void> removeManager(int organizationId, String managerId) async {}
}
