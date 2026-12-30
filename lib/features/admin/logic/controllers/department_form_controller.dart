// تنفيذ حفظ بيانات الجهة؛ تبقى الشاشة مسؤولة عن النموذج والتحقق البصري.
import 'package:fix_my_city_application/core/models/admin_models.dart';
import 'package:fix_my_city_application/core/repositories/admin_repository.dart';

class DepartmentFormController {
  const DepartmentFormController(this._repository);

  final AdminRepository _repository;

  Future<void> save({
    required Department? existing,
    required String name,
    required String description,
    required List<int> regions,
    required List<int> issueIds,
    required List<String> managerIds,
  }) async {
    if (existing == null) {
      await _repository.createOrganization(
        name: name,
        description: description,
        regions: regions,
        issueIds: issueIds,
        managerIds: managerIds,
      );
      return;
    }

    await _repository.updateOrganization(
      existing.id,
      name: name,
      description: description,
      regions: regions,
      issueIds: issueIds,
    );
  }
}
