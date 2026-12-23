// يفتح الكاميرا أو المعرض ويعيد ملف الصورة بعد ضبط الجودة والحجم.
import 'package:image_picker/image_picker.dart';

class ReportPhotoController {
  final ImagePicker _picker = ImagePicker();
  Future<XFile?> pick(ImageSource source) =>
      _picker.pickImage(source: source, imageQuality: 70, maxWidth: 1400);
}
