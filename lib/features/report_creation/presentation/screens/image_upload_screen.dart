import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/app_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:fix_my_city_application/features/reports/data/repositories/report_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../widgets/report_photo_card.dart';
import '../../logic/controllers/report_photo_controller.dart';
import 'problem_description_screen.dart';

class ImageUploadScreen extends StatefulWidget {
  final LatLng location;
  final OrganizationOption organization;
  final IssueOption issue;
  const ImageUploadScreen({super.key, required this.location,
    required this.organization, required this.issue});
  @override
  State<ImageUploadScreen> createState() => _ImageUploadScreenState();
}

class _ImageUploadScreenState extends State<ImageUploadScreen> {
  final _picker = ReportPhotoController();
  XFile? _photo;
  Future<void> _choosePhoto(ImageSource source) async {
    try {
      final image = await _picker.pick(source);
      if (image != null && mounted) {
        setState(() => _photo = image);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح الصور. تحقق من الأذونات.')));
      }
    }
  }

  void _next() {
    if (_photo == null) return;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => ProblemDescriptionScreen(
        location: widget.location, organization: widget.organization,
        issue: widget.issue, imagePath: _photo!.path)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: const AppHeader(title: 'صورة المشكلة'),
      body: SafeArea(child: Column(children: [
        Expanded(child: ListView(padding: const EdgeInsets.all(20), children: [
          const Text('أرفق صورة توضّح المشكلة', style: TextStyle(
            color: AppColors.navy, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('الصورة مطلوبة لإرسال البلاغ والتحقق منه.',
            style: TextStyle(color: AppColors.text)),
          const SizedBox(height: 20),
          ReportPhotoCard(photo: _photo, onChoosePhoto: _choosePhoto,
            onRemove: () => setState(() => _photo = null)),
        ])),
        Padding(padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
          child: Row(children: [
            Expanded(child: AppButton(label: 'السابق', outlined: true,
              onPressed: () => Navigator.pop(context))),
            const SizedBox(width: 10),
            Expanded(child: AppButton(label: 'التالي',
              onPressed: _photo == null ? null : _next)),
          ])),
      ])),
    );
}
