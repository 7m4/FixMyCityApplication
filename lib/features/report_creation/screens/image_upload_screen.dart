import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/network/report_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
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
  final _picker = ImagePicker();
  XFile? _photo;
  Future<void> _choosePhoto(ImageSource source) async {
    try {
      final image = await _picker.pickImage(source: source, imageQuality: 70,
        maxWidth: 1400);
      if (image != null && mounted) {
        setState(() => _photo = image);
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح الصور. تحقق من الأذونات.')));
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
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('صورة المشكلة'),
        backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: SafeArea(child: Column(children: [
        Expanded(child: ListView(padding: const EdgeInsets.all(20), children: [
          const Text('أرفق صورة توضّح المشكلة', style: TextStyle(
            color: AppColors.navy, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('الصورة مطلوبة لإرسال البلاغ والتحقق منه.',
            style: TextStyle(color: AppColors.text)),
          const SizedBox(height: 20),
          AppCard(padding: const EdgeInsets.all(14),
            child: Column(children: [
              if (_photo == null)
                Container(height: 190, width: double.infinity,
                  decoration: BoxDecoration(color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.add_a_photo_outlined, size: 72,
                    color: AppColors.primary))
              else
                ClipRRect(borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(_photo!.path), height: 220,
                    width: double.infinity, fit: BoxFit.cover)),
              const SizedBox(height: 16),
              Text(_photo == null ? 'لم يتم اختيار صورة' : 'تم اختيار الصورة'),
              const SizedBox(height: 12),
              AppButton(label: 'اختيار صورة', icon: Icons.photo_library_outlined,
                onPressed: () => _choosePhoto(ImageSource.gallery)),
              const SizedBox(height: 8),
              AppButton(label: 'التقاط صورة', outlined: true,
                icon: Icons.camera_alt_outlined,
                onPressed: () => _choosePhoto(ImageSource.camera)),
              if (_photo != null) TextButton(
                onPressed: () => setState(() => _photo = null),
                child: const Text('إزالة الصورة')),
            ])),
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
    ),
  );
}
