// الخطوة الثالثة: تصفية الأنواع بحسب الجهة وحفظ النوع المختار في المسودة.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/report_draft.dart';

class IssueTypeScreen extends StatefulWidget {
  const IssueTypeScreen({super.key, required this.draft, required this.onNext, required this.onBack});

  final ReportDraft draft;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  State<IssueTypeScreen> createState() => _IssueTypeScreenState();
}

class _IssueTypeScreenState extends State<IssueTypeScreen> {
  @override
  Widget build(BuildContext context) {
    // ترشيح الأنواع: مثل Where في LINQ، نعرض أنواع الجهة المختارة فقط.
    final draft = widget.draft;
    final organization = draft.organization!;
    final issues = draft.options!.issues
        .where((issue) => issue.organizationId == organization.id)
        .toList();

    return Scaffold(
      appBar: AppHeader(title: 'نوع المشكلة', onBack: widget.onBack),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('اختيار نوع المشكلة', style: AppTextStyles.screenTitle),
            const SizedBox(height: AppSpacing.sm),
            Text('القسم: ${organization.name}'),
            const SizedBox(height: AppSpacing.page),
            Expanded(
              child: issues.isEmpty
                  ? const Center(child: Text('لا توجد أنواع مشاكل متاحة لهذه الجهة.'))
                  : ListView.builder(
                      itemCount: issues.length,
                      itemBuilder: (context, index) {
                        final issue = issues[index];
                        final selected = issue.id == draft.issue?.id;
                        return Card(
                          color: AppColors.white,
                          child: ListTile(
                            title: Text(issue.name),
                            trailing: Icon(
                              selected ? Icons.check_circle : Icons.circle_outlined,
                              color: selected ? AppColors.primary : AppColors.grey,
                            ),
                            // setState يحدّث العلامة المرئية، والبيانات تحفظ في draft.
                            onTap: () => setState(() => draft.issue = issue),
                          ),
                        );
                      },
                    ),
            ),
            SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight,
              child: ElevatedButton(
                // null يعطّل الزر إلى أن يختار المستخدم نوع المشكلة.
                onPressed: draft.issue == null ? null : widget.onNext,
                child: const Text('التالي'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
