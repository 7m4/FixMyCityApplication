import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import 'problem_description_screen.dart';

class ImageUploadScreen extends StatefulWidget {
  final LatLng location;
  final String selectedDepartment;
  final String selectedIssue;

  const ImageUploadScreen({
    super.key,
    required this.location,
    required this.selectedDepartment,
    required this.selectedIssue,
  });

  @override
  State<ImageUploadScreen> createState() => _ImageUploadScreenState();
}

class _ImageUploadScreenState extends State<ImageUploadScreen> {
  final _imagePicker = ImagePicker();
  XFile? _photo;

  Future<void> _choosePhoto(ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(source: source, imageQuality: 80, maxWidth: 1600);
      if (mounted && image != null) setState(() => _photo = image);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذّر فتح الصور. تحقق من أذونات التطبيق.')));
    }
  }

  void _next() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProblemDescriptionScreen(
          location: widget.location,
          selectedDepartment: widget.selectedDepartment,
          selectedIssue: widget.selectedIssue,
          imagePath: _photo?.path,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('صورة المشكلة'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _photoStep()),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
              child: Row(
                children: [
                  Expanded(child: AppButton(label: 'السابق', outlined: true, onPressed: () => Navigator.pop(context))),
                  const SizedBox(width: 10),
                  Expanded(child: AppButton(label: 'التالي', onPressed: _next)),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _photoStep() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const Text('أرفق صورة توضّح المشكلة', style: TextStyle(color: AppColors.navy, fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('تساعد الصورة الجهة المختصة على فهم المشكلة والتحقق منها بشكل أسرع.', style: TextStyle(color: AppColors.text, height: 1.6)),
      const SizedBox(height: 20),
      AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          if (_photo == null)
            Container(
              height: 190,
              width: double.infinity,
              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.add_a_photo_outlined, size: 72, color: AppColors.primary),
            )
          else
            ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(File(_photo!.path), height: 220, width: double.infinity, fit: BoxFit.cover)),
          const SizedBox(height: 16),
          Text(_photo == null ? 'لم يتم اختيار صورة بعد' : 'تم اختيار الصورة بنجاح', style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          AppButton(label: 'اختيار صورة من الجهاز', icon: Icons.photo_library_outlined, onPressed: () => _choosePhoto(ImageSource.gallery)),
          const SizedBox(height: 8),
          AppButton(label: 'التقاط صورة بالكاميرا', outlined: true, icon: Icons.camera_alt_outlined, onPressed: () => _choosePhoto(ImageSource.camera)),
          if (_photo != null) TextButton(onPressed: () => setState(() => _photo = null), child: const Text('إزالة الصورة')),
        ]),
      ),
      const SizedBox(height: 10),
      const Text('يمكنك المتابعة دون صورة في هذه النسخة التجريبية.', style: TextStyle(color: AppColors.text, fontSize: 12)),
    ],
  );

}
