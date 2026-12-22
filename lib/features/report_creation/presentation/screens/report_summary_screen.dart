// الخطوة الأخيرة: عرض ملخص المسودة؛ الإرسال يتم في CreateReportScreen.
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/report_draft.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/report_summary_item.dart';

/// تعرض هذه الخطوة البيانات فقط؛ الشاشة الأب مسؤولة عن الإرسال.
class ReportSummaryScreen extends StatelessWidget {
  final ReportDraft draft;
  final VoidCallback onSubmit;
  final VoidCallback onBack;
  final bool sending;
  const ReportSummaryScreen({super.key, required this.draft, required this.onSubmit, required this.onBack, required this.sending});

  void _previewImage(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(title: const Text('معاينة الصورة')),
      body: Center(child: InteractiveViewer(minScale: 1, maxScale: 5,
        child: Image.file(File(draft.photo!.path), fit: BoxFit.contain))),
    )));
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppHeader(title: 'مراجعة البلاغ', onBack: onBack),
      body: Padding(padding: const EdgeInsets.all(AppSpacing.page),
        child: Column(children: [
          Expanded(child: ListView(children: [
            const Text('مراجعة تفاصيل البلاغ', style: AppTextStyles.screenTitle),
            const SizedBox(height: AppSpacing.gap18),
            ReportSummaryItem('القسم المسؤول', draft.organization!.name),
            ReportSummaryItem('نوع المشكلة', draft.issue!.name),
            ReportSummaryItem('الموقع', '${draft.location!.latitude.toStringAsFixed(6)}, '
              '${draft.location!.longitude.toStringAsFixed(6)}'),
            ReportSummaryItem('وصف المشكلة', draft.description.trim().isEmpty
              ? 'لم تتم إضافة وصف' : draft.description.trim()),
            const SizedBox(height: AppSpacing.between),
            const Text('صورة المشكلة', style: TextStyle(
              fontSize: AppFontSizes.subtitle, fontWeight: FontWeight.bold)),
            InkWell(onTap: sending ? null : () => _previewImage(context),
              child: Image.file(File(draft.photo!.path), height: AppSizes.size180,
                width: double.infinity, fit: BoxFit.contain)),
            TextButton.icon(onPressed: sending ? null : () => _previewImage(context),
              icon: const Icon(Icons.zoom_in),
              label: const Text('معاينة الصورة')),
          ])),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'إرسال البلاغ', height: AppSizes.buttonHeight, loading: sending,
            onPressed: sending || !draft.isComplete ? null : onSubmit),
        ]),
      ),
    ),
  );
}
