// الخطوة الرابعة: اختيار صورة وعرضها مع حفظ مرجعها في المسودة.
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/report_draft.dart';
import 'package:fix_my_city_application/features/report_creation/logic/controllers/report_photo_controller.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/report_photo_card.dart';

class ImageUploadScreen extends StatefulWidget {
  final ReportDraft draft;
  final VoidCallback onNext;
  final VoidCallback onBack;
  const ImageUploadScreen({super.key, required this.draft, required this.onNext, required this.onBack});
  @override
  State<ImageUploadScreen> createState() => _ImageUploadScreenState();
}

class _ImageUploadScreenState extends State<ImageUploadScreen> {
  final _picker = ReportPhotoController();
  // الصورة تبقى في المسودة حتى لو أُزيلت هذه الخطوة من شجرة الواجهات.
  XFile? get _photo => widget.draft.photo;
  Future<void> _choosePhoto(ImageSource source) async {
    try {
      final image = await _picker.pick(source);
      if (image != null && mounted) {
        setState(() => widget.draft.photo = image);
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
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppHeader(title: 'صورة المشكلة', onBack: widget.onBack),
      body: SafeArea(child: Column(children: [
        Expanded(child: ListView(padding: const EdgeInsets.all(AppSpacing.page), children: [
          const Text('أرفق صورة توضّح المشكلة', style: TextStyle(
            color: AppColors.navy, fontSize: AppFontSizes.title, fontWeight: FontWeight.bold)),
          const SizedBox(height: AppSpacing.sm),
          const Text('الصورة مطلوبة لإرسال البلاغ والتحقق منه.',
            style: TextStyle(color: AppColors.text)),
          const SizedBox(height: AppSpacing.page),
          ReportPhotoCard(photo: _photo, onChoosePhoto: _choosePhoto,
            onRemove: () => setState(() => widget.draft.photo = null)),
        ])),
        Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.gap10, AppSpacing.lg, AppSpacing.page),
          child: Row(children: [
            Expanded(child: AppButton(label: 'السابق', outlined: true,
              onPressed: widget.onBack)),
            const SizedBox(width: AppSpacing.gap10),
            Expanded(child: AppButton(label: 'التالي',
              onPressed: _photo == null ? null : _next)),
          ])),
      ])),
    );
}
