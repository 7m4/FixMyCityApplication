// طبقة البيانات ضمن إنشاء البلاغ؛ تحويل واسترجاع بيانات الميزة.
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';

/// مسودة بلاغ واحدة في الذاكرة، مشتركة بين جميع خطوات النموذج.
/// لا يتم إرسالها إلى الخادم إلا عند الضغط على زر الإرسال.
class ReportDraft {
  LatLng? location;
  String? region;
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
        !available.issues.any(
          (item) =>
              item.id == selectedIssue.id && item.organizationId == value.id,
        )) {
      issue = null;
    }
    region = _getRegionNameByNumber(available.regionNo!);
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

  String? _getRegionNameByNumber(int regionNo) {
    switch (regionNo) {
      case 1:
        return "عمان";
      case 2:
        return "الزرقاء";
      case 3:
        return "إربد";
      case 4:
        return "البلقاء";
      case 5:
        return "مأدبا";
      case 6:
        return "المفرق";
      case 7:
        return "جرش";
      case 8:
        return "عجلون";
      case 9:
        return "الكرك";
      case 10:
        return "الطفيلة";
      case 11:
        return "معان";
      case 12:
        return "العقبة";
      default:
        return "مجهول";
    }
  }
}
