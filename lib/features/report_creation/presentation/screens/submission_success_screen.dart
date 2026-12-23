// شاشة النجاح: رقم التتبع الفعلي من API مع الرسم الأصلي والتصميم من Figma.
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';

class SubmissionSuccessScreen extends StatelessWidget {
  final String reportNumber;
  const SubmissionSuccessScreen({super.key, required this.reportNumber});

  Future<void> _copyNumber(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: reportNumber));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ رقم التتبع')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              ColoredBox(
                color: AppColors.primary,
                child: SizedBox(width: double.infinity,
                  height: MediaQuery.paddingOf(context).top),
              ),
              Expanded(
                child: SafeArea(
                  top: false,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
                    children: [
                      const Text('تأكيد إرسال البلاغ', textAlign: TextAlign.center,
                        style: AppTextStyles.reportHeading),
                      const SizedBox(height: AppSpacing.lg),
                      Center(child: SvgPicture.asset(
                        'assets/figma/report_creation/success.svg',
                        width: AppSizes.reportSuccessIcon, height: AppSizes.reportSuccessIcon,
                      )),
                      const SizedBox(height: AppSpacing.lg),
                      const Text('تم إرسال بلاغك بنجاح!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: AppFontSizes.titleLarge,
                          fontWeight: FontWeight.bold, color: AppColors.navy)),
                      const SizedBox(height: AppSpacing.between),
                      const Text('شكراً لمساهمتك، تم استلام البلاغ وسيتم تحويله إلى الجهة المختصة لمراجعته.',
                        textAlign: TextAlign.center, style: AppTextStyles.reportBody),
                      const SizedBox(height: AppSpacing.gap28),
                      AppCard(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: AppSizes.reportTrackingHeight - 2 * AppSpacing.md),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('رقم تتبع البلاغ', style: AppTextStyles.reportLabel),
                              const SizedBox(height: AppSpacing.between),
                              SelectableText(reportNumber, textDirection: TextDirection.ltr,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.primary, fontSize: AppFontSizes.heading23,
                                  fontWeight: FontWeight.bold)),
                              const SizedBox(height: AppSpacing.sm),
                              const Text('احتفظ بهذا الرقم لمتابعة حالة البلاغ.',
                                style: AppTextStyles.reportLabel, textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.page),
                      Center(
                        child: SizedBox(
                          width: AppSizes.reportCopyWidth,
                          child: AppButton(
                            label: 'نسخ رقم التتبع', outlined: true,
                            icon: Icons.copy, height: AppSizes.size42,
                            radius: AppRadius.radius10, backgroundColor: AppColors.surface,
                            textStyle: const TextStyle(fontSize: AppFontSizes.hint,
                              fontWeight: FontWeight.w600),
                            onPressed: () => _copyNumber(context),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.page),
                      const AppCard(
                        radius: AppRadius.radius10,
                        backgroundColor: AppColors.reportInfo,
                        child: Text('يمكنك متابعة حالة البلاغ وتحديثاته من صفحة «بلاغاتي».',
                          textAlign: TextAlign.center, style: AppTextStyles.reportBody),
                      ),
                      const SizedBox(height: AppSpacing.page),
                      AppButton(label: 'العودة للصفحة الرئيسية',
                        height: AppSizes.buttonHeight, textStyle: AppTextStyles.reportButton,
                        onPressed: () => Navigator.pop(context)),
                    ],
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
