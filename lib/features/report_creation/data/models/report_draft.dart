// طبقة البيانات ضمن إنشاء البلاغ؛ تحويل واسترجاع بيانات الميزة.
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';

/// مسودة بلاغ واحدة في الذاكرة، مشتركة بين جميع خطوات النموذج.
/// لا يتم إرسالها إلى الخادم إلا عند الضغط على زر الإرسال.
class ReportDraft {
  LatLng? location;
  OrganizationOption? organization;
  IssueOption? issue;
  CreationOptions? options;
  XFile? photo;
  String description = '';

  // تغيير الموقع يعني أن الجهات المتاحة قد تتغير. نحتفظ بالصورة والوصف.
  void confirmLocation(LatLng value) {
    if (location?.latitude != value.latitude ||
        location?.longitude != value.longitude) {
      options = null;
      organization = null;
      issue = null;
    }
    location = value;
  }

  // تغيير المؤسسة يعني أن نوع المشكلة السابق قد لا يكون صالحاً.
  void selectOrganization(OrganizationOption value, CreationOptions available) {
    if (organization?.id != value.id) issue = null;
    organization = value;
    options = available;
    final selectedIssue = issue;
    if (selectedIssue != null &&
        !available.issues.any((item) =>
            item.id == selectedIssue.id && item.organizationId == value.id)) {
      issue = null;
    }
  }

  bool get isComplete {
    final selectedOrganization = organization;
    final selectedIssue = issue;
    return location != null &&
        selectedOrganization != null &&
        selectedIssue != null &&
        selectedIssue.organizationId == selectedOrganization.id &&
        photo != null;
  }
}
