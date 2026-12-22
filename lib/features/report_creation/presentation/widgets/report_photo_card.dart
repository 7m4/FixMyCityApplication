// عنصر عرض قابل لإعادة الاستخدام ضمن إنشاء البلاغ؛ يستقبل مدخلاته عبر Constructor.
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';

class ReportPhotoCard extends StatelessWidget {
  const ReportPhotoCard({super.key, required this.photo,
    required this.onChoosePhoto, required this.onRemove});
  final XFile? photo;
  final ValueChanged<ImageSource> onChoosePhoto;
  final VoidCallback onRemove;
  @override
  Widget build(BuildContext context) => AppCard(padding: const EdgeInsets.all(AppSpacing.gap14),
            child: Column(children: [
              if (photo == null)
                Container(height: AppSizes.size190, width: double.infinity,
                  decoration: BoxDecoration(color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppRadius.md)),
                  child: const Icon(Icons.add_a_photo_outlined, size: AppSizes.size72,
                    color: AppColors.primary))
              else
                ClipRRect(borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Image.file(File(photo!.path), height: AppSizes.size220,
                    width: double.infinity, fit: BoxFit.cover)),
              const SizedBox(height: AppSpacing.md),
              Text(photo == null ? 'لم يتم اختيار صورة' : 'تم اختيار الصورة'),
              const SizedBox(height: AppSpacing.between),
              AppButton(label: 'اختيار صورة', icon: Icons.photo_library_outlined,
                onPressed: () => onChoosePhoto(ImageSource.gallery)),
              const SizedBox(height: AppSpacing.sm),
              AppButton(label: 'التقاط صورة', outlined: true,
                icon: Icons.camera_alt_outlined,
                onPressed: () => onChoosePhoto(ImageSource.camera)),
              if (photo != null) TextButton(
                onPressed: onRemove,
                child: const Text('إزالة الصورة')),
            ]));
}
