// الخطوة الخامسة: حفظ النص أثناء الكتابة واسترجاعه عند الرجوع.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(title: 'وصف المشكلة', onBack: widget.onBack),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('إضافة وصف للمشكلة', style: AppTextStyles.screenTitle),
            const SizedBox(height: AppSpacing.sm),
            const Text('يمكنك إضافة تفاصيل تساعد الجهة المسؤولة على فهم المشكلة.'),
            const SizedBox(height: AppSpacing.sm),
            const Text('هذا الحقل اختياري', style: TextStyle(color: AppColors.grey)),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _description,
              maxLines: 6,
              maxLength: 500,
              // نحفظ كل تغيير حتى عند الضغط على رجوع بدلاً من التالي.
              onChanged: (value) => widget.draft.description = value,
              decoration: const InputDecoration(hintText: 'صف المشكلة هنا...'),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight,
              child: ElevatedButton(
                onPressed: widget.onNext,
                child: const Text('التالي'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
