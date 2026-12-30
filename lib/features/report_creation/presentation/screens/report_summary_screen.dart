// مراجعة البلاغ حسب Figma، مع بيانات حقيقية من المسودة وتنقل يديره الأب.
import 'dart:io';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/report_draft.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/report_step_scaffold.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/report_summary_item.dart';

class ReportSummaryScreen extends StatelessWidget {
  final ReportDraft draft;
  final VoidCallback onSubmit;
  final VoidCallback onBack;
  final VoidCallback onEdit;
  final VoidCallback onChangePhoto;
  final VoidCallback onCancel;
  final bool sending;

  const ReportSummaryScreen({
    super.key,
    required this.draft,
    required this.onSubmit,
    required this.onBack,
    required this.onEdit,
    required this.onChangePhoto,
    required this.onCancel,
    required this.sending,
  });

  void _previewImage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: AppColors.black,
          appBar: AppBar(title: const Text('معاينة الصورة')),
          body: Center(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: Image.file(File(draft.photo!.path), fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ReportStepScaffold(
      title: 'مراجعة البلاغ',
      onBack: sending ? null : onBack,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        children: [
          const Text(
            'تأكد من صحة التفاصيل التالية قبل إرسال البلاغ.',
            style: AppTextStyles.reportBody,
          ),
          const SizedBox(height: AppSpacing.between),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'تفاصيل البلاغ',
                        style: TextStyle(
                          fontSize: AppFontSizes.bodyCompact,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: sending ? null : onEdit,
                      child: const Text('تعديل'),
                    ),
                  ],
                ),
                const Divider(color: AppColors.border, height: AppSpacing.xs),
                ReportSummaryItem('القسم المختص', draft.organization!.name),
                ReportSummaryItem('نوع المشكلة', draft.issue!.name),
                ReportSummaryItem('موقع البلاغ', '${draft.region}'),
                const Divider(color: AppColors.border),
                ReportSummaryItem(
                  'وصف المشكلة',
                  draft.description.trim().isEmpty
                      ? 'لم يتم إضافة وصف'
                      : draft.description.trim(),
                ),
                const Divider(color: AppColors.border),
                const Text('الصورة المرفقة', style: AppTextStyles.reportLabel),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    InkWell(
                      onTap: sending ? null : () => _previewImage(context),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.radius10),
                        child: Image.file(
                          File(draft.photo!.path),
                          height: AppSizes.reportPhotoThumbnail,
                          width: AppSizes.reportPhotoThumbnail,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextButton(
                            onPressed: sending
                                ? null
                                : () => _previewImage(context),
                            child: const Text('معاينة الصورة'),
                          ),
                          TextButton(
                            onPressed: sending ? null : onChangePhoto,
                            child: const Text('تغيير الصورة'),
                          ),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'تم إرفاق صورة',
                                  style: TextStyle(
                                    color: AppColors.reportPhotoSuccess,
                                    fontSize: AppFontSizes.micro,
                                  ),
                                ),
                              ),
                              SvgPicture.asset(
                                'assets/figma/report_creation/photo_status.svg',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'بإرسالك البلاغ، سيتم تحويله إلى الجهة المختصة لمراجعته.',
            style: AppTextStyles.reportBody,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'إرسال البلاغ',
            isLoading: sending,
            textStyle: AppTextStyles.reportButton,
            onPressed: sending || !draft.isComplete ? null : onSubmit,
          ),
          const SizedBox(height: AppSpacing.between),
          AppButton(
            label: 'العودة إلى الرئيسية',
            height: AppSizes.size48,
            outlined: true,
            backgroundColor: AppColors.surface,
            onPressed: sending ? null : onCancel,
          ),
        ],
      ),
    );
  }
}
