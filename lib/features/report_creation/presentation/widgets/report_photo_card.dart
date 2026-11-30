import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';

class ReportPhotoCard extends StatelessWidget {
  const ReportPhotoCard({super.key, required this.photo,
    required this.onChoosePhoto, required this.onRemove});
  final XFile? photo;
  final ValueChanged<ImageSource> onChoosePhoto;
  final VoidCallback onRemove;
  @override
  Widget build(BuildContext context) => AppCard(padding: const EdgeInsets.all(14),
            child: Column(children: [
              if (photo == null)
                Container(height: 190, width: double.infinity,
                  decoration: BoxDecoration(color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.add_a_photo_outlined, size: 72,
                    color: AppColors.primary))
              else
                ClipRRect(borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(photo!.path), height: 220,
                    width: double.infinity, fit: BoxFit.cover)),
              const SizedBox(height: 16),
              Text(photo == null ? 'لم يتم اختيار صورة' : 'تم اختيار الصورة'),
              const SizedBox(height: 12),
              AppButton(label: 'اختيار صورة', icon: Icons.photo_library_outlined,
                onPressed: () => onChoosePhoto(ImageSource.gallery)),
              const SizedBox(height: 8),
              AppButton(label: 'التقاط صورة', outlined: true,
                icon: Icons.camera_alt_outlined,
                onPressed: () => onChoosePhoto(ImageSource.camera)),
              if (photo != null) TextButton(
                onPressed: onRemove,
                child: const Text('إزالة الصورة')),
            ]));
}
