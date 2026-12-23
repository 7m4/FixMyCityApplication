// خانة إرفاق الصورة حسب Figma؛ الصورة الفعلية ديناميكية من الكاميرا أو المعرض.
import 'dart:io';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';

class ReportPhotoCard extends StatelessWidget {
  const ReportPhotoCard({super.key, required this.photo,
    required this.onChoosePhoto, required this.onRemove});

  final XFile? photo;
  final ValueChanged<ImageSource> onChoosePhoto;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.reportUploadHeight - 2 * AppSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (photo == null) ...[
              InkWell(
                onTap: () => onChoosePhoto(ImageSource.gallery),
                child: const Column(
                  children: [
                    _CameraIllustration(),
                    SizedBox(height: AppSpacing.md),
                    Text('اختر صورة من جهازك', style: TextStyle(
                      color: AppColors.navy, fontSize: AppFontSizes.bodyCompact,
                      fontWeight: FontWeight.w600,
                    )),
                    SizedBox(height: AppSpacing.xs),
                    Text('أو التقط صورة بالكاميرا', style: AppTextStyles.reportBody),
                    SizedBox(height: AppSpacing.md),
                    Text('JPG أو PNG', style: AppTextStyles.reportLabel),
                  ],
                ),
              ),
            ] else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Image.file(File(photo!.path), height: AppSizes.size190,
                  width: double.infinity, fit: BoxFit.cover),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text('تم اختيار الصورة', style: AppTextStyles.reportValue),
              TextButton(onPressed: onRemove, child: const Text('إزالة الصورة')),
            ],
          ],
        ),
      ),
    );
  }
}

// الرسم مركب من أشكال Figma الأصلية وعدستي الكاميرا المصدرتين منه.
class _CameraIllustration extends StatelessWidget {
  const _CameraIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.reportCameraWidth,
      height: AppSizes.reportCameraHeight,
      decoration: BoxDecoration(
        color: AppColors.reportCameraBackdrop,
        borderRadius: BorderRadius.circular(AppRadius.radius18),
      ),
      child: Center(
        child: SizedBox(
          width: AppSizes.reportCameraBodyWidth,
          height: AppSizes.reportCameraBodyHeight + AppSpacing.sm,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 0, left: AppSpacing.gap18,
                child: Container(
                  width: AppSizes.reportCameraTopWidth,
                  height: AppSizes.reportCameraTopHeight,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppSpacing.xs),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                child: Container(
                  width: AppSizes.reportCameraBodyWidth,
                  height: AppSizes.reportCameraBodyHeight,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.radius10),
                  ),
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SvgPicture.asset('assets/figma/report_creation/camera_lens_outer.svg'),
                        SvgPicture.asset('assets/figma/report_creation/camera_lens_inner.svg'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
