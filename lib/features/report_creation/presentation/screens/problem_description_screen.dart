// الخطوة الخامسة: حفظ النص أثناء الكتابة واسترجاعه عند الرجوع.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/report_step_scaffold.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/report_draft.dart';

class ProblemDescriptionScreen extends StatefulWidget {
  final ReportDraft draft;
  final VoidCallback onNext;
  final VoidCallback onBack;
  const ProblemDescriptionScreen({super.key, required this.draft, required this.onNext, required this.onBack});
  @override
  State<ProblemDescriptionScreen> createState() => _ProblemDescriptionScreenState();
}

class _ProblemDescriptionScreenState extends State<ProblemDescriptionScreen> {
  late final TextEditingController _description;

  @override
  void initState() {
    super.initState();
    // استرجاع النص المحفوظ عند إعادة إنشاء الواجهة.
    _description = TextEditingController(text: widget.draft.description);
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }
  static const int _maxDescriptionLength = 500; // نحافظ على الحد الحالي للحقول.

  @override
  Widget build(BuildContext context) {
    return ReportStepScaffold(
      title: 'وصف البلاغ',
      onBack: widget.onBack,
      step: 5,
      showProgress: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.page, AppSpacing.lg, AppSpacing.xl),
        children: [
          const Text('أخبرنا المزيد عن المشكلة', style: AppTextStyles.reportHeading),
          const SizedBox(height: AppSpacing.between),
          const Text('أضف وصفاً واضحاً يساعد الجهات المختصة على فهم البلاغ والتعامل معه.',
            style: AppTextStyles.reportBody),
          const SizedBox(height: AppSpacing.xl),
          const Text('وصف المشكلة (اختياري)', style: AppTextStyles.reportValue),
          const SizedBox(height: AppSpacing.between),
          AppCard(
            radius: AppRadius.md,
            child: Column(
              children: [
                SizedBox(
                  height: AppSizes.reportDescriptionHeight - AppSpacing.xxl,
                  child: TextField(
                    controller: _description,
                    maxLines: null,
                    expands: true,
                    maxLength: _maxDescriptionLength,
                    buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                    textAlignVertical: TextAlignVertical.top,
                    // نحفظ النص عند كل تغيير.
                    onChanged: (value) {
                      setState(() => widget.draft.description = value);
                    },
                    decoration: const InputDecoration(
                      hintText: 'اكتب وصفاً مختصراً للمشكلة...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text('يرجى ذكر تفاصيل المشكلة ومكان ظهورها إن أمكن.',
                    style: AppTextStyles.reportLabel),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text('${_description.text.length} / $_maxDescriptionLength حرف',
              style: AppTextStyles.reportLabel),
          ),
          const SizedBox(height: AppSpacing.xl),
          const AppCard(
            radius: AppRadius.radius10,
            backgroundColor: AppColors.reportInfo,
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.primary, size: AppSizes.size18),
                SizedBox(width: AppSpacing.between),
                Expanded(child: Text('الحد الأقصى للوصف $_maxDescriptionLength حرف. احرص على كتابة المعلومات الأهم باختصار.',
                  style: TextStyle(color: AppColors.navy, fontSize: AppFontSizes.hint))),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.gap28),
          AppButton(label: 'متابعة', height: AppSizes.buttonHeight,
            textStyle: AppTextStyles.reportButton, onPressed: widget.onNext),
          const SizedBox(height: AppSpacing.md),
          const Text('يمكنك مراجعة تفاصيل البلاغ قبل إرساله.',
            textAlign: TextAlign.center, style: AppTextStyles.reportLabel),
        ],
      ),
    );
  }
}
