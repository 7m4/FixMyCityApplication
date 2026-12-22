// بعد نجاح API تعرض هذه الشاشة رقم التتبع القابل للنسخ.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';

class SubmissionSuccessScreen extends StatelessWidget {
  final String reportNumber;
  const SubmissionSuccessScreen({super.key, required this.reportNumber});

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.gap36, AppSpacing.lg, AppSpacing.lg),
        children: [
          const Center(child: Icon(Icons.check_circle,
            color: AppColors.success, size: AppSizes.size112)),
          const SizedBox(height: AppSpacing.lg),
          const Text('تم إرسال بلاغك بنجاح!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.navy,
              fontSize: AppFontSizes.heading23, fontWeight: FontWeight.bold)),
          const SizedBox(height: AppSpacing.gap10),
          const Text('تم تسجيل البلاغ في الخادم.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.text, height: 1.7)),
          const SizedBox(height: AppSpacing.gap28),
          Container(padding: const EdgeInsets.all(AppSpacing.page),
            decoration: BoxDecoration(color: AppColors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppRadius.radius14)),
            child: Column(children: [
              const Text('رقم تتبع البلاغ',
                style: TextStyle(color: AppColors.text)),
              const SizedBox(height: AppSpacing.between),
              SelectableText(reportNumber,
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: AppColors.primary,
                  fontSize: AppFontSizes.titleLarge, fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.sm),
              const Text('احتفظ بهذا الرقم لمتابعة حالة البلاغ.',
                style: TextStyle(color: AppColors.text, fontSize: AppFontSizes.caption)),
            ])),
          const SizedBox(height: AppSpacing.gap14),
          AppButton(label: 'نسخ رقم التتبع', outlined: true,
            icon: Icons.copy,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: reportNumber));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم نسخ رقم التتبع')));
            }),
          const SizedBox(height: AppSpacing.between),
          const Text('يمكنك متابعة تفاصيل البلاغ وحالته من قائمة بلاغاتي.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.text)),
          const SizedBox(height: AppSpacing.gap10),
          TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('العودة')),
        ],
      )),
    );
}
