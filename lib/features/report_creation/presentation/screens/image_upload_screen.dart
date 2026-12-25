// الخطوة الرابعة: اختيار صورة وعرضها مع حفظ مرجعها في المسودة.
import 'package:image_picker/image_picker.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/report_step_scaffold.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/report_draft.dart';
import 'package:fix_my_city_application/features/report_creation/logic/controllers/report_photo_controller.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/report_photo_card.dart';

class ImageUploadScreen extends StatefulWidget {
  final ReportDraft draft;
  final VoidCallback onNext;
  final VoidCallback onBack;
  const ImageUploadScreen({
    super.key,
    required this.draft,
    required this.onNext,
    required this.onBack,
  });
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
          const SnackBar(content: Text('تعذر فتح الصور. تحقق من الأذونات.')),
        );
      }
    }
  }

  void _next() {
    if (_photo == null) return;
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return ReportStepScaffold(
      title: 'إرفاق صورة البلاغ',
      onBack: widget.onBack,
      step: 4,
      showProgress: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        children: [
          const Text(
            'أرفق صورة توضّح المشكلة',
            style: AppTextStyles.reportHeading,
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'تساعد الصورة الجهة المختصة على فهم المشكلة والتحقق منها بشكل أسرع.',
            style: AppTextStyles.reportBody,
          ),
          const SizedBox(height: AppSpacing.md),
          ReportPhotoCard(
            photo: _photo,
            onChoosePhoto: _choosePhoto,
            onRemove: () => setState(() => widget.draft.photo = null),
          ),
          const SizedBox(height: AppSpacing.md),
          _photoAction(
            label: 'التقاط صورة بالكاميرا',
            source: ImageSource.camera,
            outlined: true,
            icon: SvgPicture.asset(
              'assets/figma/report_creation/camera_small.svg',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _photoAction(
            label: 'اختيار صورة من المعرض',
            source: ImageSource.gallery,
            icon: const Icon(
              Icons.photo_library_outlined,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            radius: AppRadius.radius10,
            backgroundColor: AppColors.reportInfo,
            child: Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SvgPicture.asset(
                      'assets/figma/report_creation/ai_circle.svg',
                    ),
                    const Text(
                      '!',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: AppFontSizes.subtitle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppSpacing.sm),
                const Expanded(
                  child: Text(
                    'أرفق صورة واضحة للمشكلة\nالصورة الواضحة تساعد الفريق المختص على مراجعة بلاغك ومعالجته بشكل أسرع.',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: AppFontSizes.hint,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // التصميم الأصلي لا يحتوي زر متابعة قبل إرفاق الصورة؛ الخادم يحتاجها.
          if (_photo != null)
            AppButton(
              label: 'متابعة',
              textStyle: AppTextStyles.reportButton,
              onPressed: _next,
            )
          else
            const Text(
              'إرفاق صورة مطلوب لإرسال البلاغ.',
              textAlign: TextAlign.center,
              style: AppTextStyles.reportLabel,
            ),
        ],
      ),
    );
  }

  // عناوين الأزرار على اليمين والأيقونة على اليسار كما في Figma.
  Widget _photoAction({
    required String label,
    required ImageSource source,
    required Widget icon,
    bool outlined = false,
  }) {
    final child = Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppFontSizes.bodySmall,
            ),
          ),
        ),
        icon,
      ],
    );
    return SizedBox(
      height: AppSizes.buttonHeight,
      child: outlined
          ? OutlinedButton(
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surface,
              ),
              onPressed: () => _choosePhoto(source),
              child: child,
            )
          : ElevatedButton(onPressed: () => _choosePhoto(source), child: child),
    );
  }
}
