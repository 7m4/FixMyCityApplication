// اختيار نوع المشكلة من نتائج API المطابقة للمؤسسة المحددة.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/report_draft.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/department_option_tile.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/report_step_scaffold.dart';

class IssueTypeScreen extends StatefulWidget {
  const IssueTypeScreen({super.key, required this.draft, required this.onNext, required this.onBack});
  final ReportDraft draft;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  State<IssueTypeScreen> createState() => _IssueTypeScreenState();
}

class _IssueTypeScreenState extends State<IssueTypeScreen> {
  // اختيار رمز Figma حسب الاسم؛ لا نعتمد على IDs قد تختلف من خادم لآخر.
  String _symbol(String name) {
    final value = name.toLowerCase();
    if (value.contains('نفا') || value.contains('waste') || value.contains('trash')) return '♧';
    if (value.contains('كهرب') || value.contains('power')) return 'ϟ';
    if (value.contains('ماء') || value.contains('صرف') || value.contains('water')) return '≈';
    if (value.contains('رصيف') || value.contains('أرصفة') || value.contains('sidewalk')) return '▤';
    return '◉';
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final organization = draft.organization!;
    final issues = draft.options!.issues.where((issue) => issue.organizationId == organization.id).toList();

    return ReportStepScaffold(
      title: 'تحديد فئة المشكلة',
      onBack: widget.onBack,
      whiteHeader: true,
      step: 3,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ما نوع المشكلة؟', style: AppTextStyles.reportHeading),
            const SizedBox(height: AppSpacing.sm),
            const Text('اختر الفئة التي تصف المشكلة بدقة لتوجيه بلاغك إلى الجهة المختصة.',
              style: AppTextStyles.reportBody),
            const SizedBox(height: AppSpacing.between),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppRadius.sm)),
              child: Text('القسم المحدد: ${organization.name}', style: AppTextStyles.reportStep),
            ),
            const SizedBox(height: AppSpacing.between),
            Expanded(
              child: issues.isEmpty
                ? const Center(child: Text('لا توجد أنواع مشاكل متاحة لهذه الجهة.'))
                : ListView.builder(
                  itemCount: issues.length,
                  itemBuilder: (context, index) {
                    final issue = issues[index];
                    return ReportOptionTile(
                      title: issue.name,
                      subtitle: issue.description,
                      selected: issue.id == draft.issue?.id,
                      onTap: () => setState(() => draft.issue = issue),
                      height: AppSizes.issueCardHeight,
                      iconAsset: 'assets/figma/report_creation/category_icon.svg',
                      symbol: _symbol(issue.name),
                    );
                  },
                ),
            ),
            AppButton(
              label: 'متابعة', height: AppSizes.size50,
              radius: AppRadius.radius10, textStyle: AppTextStyles.reportButton,
              onPressed: draft.issue == null ? null : widget.onNext,
            ),
          ],
        ),
      ),
    );
  }
}
