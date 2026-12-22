// هيكل مشترك لشاشات النموذج حسب Figma؛ لا يملك بيانات ولا ينفذ API.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class ReportStepScaffold extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final Widget child;
  final bool whiteHeader;
  final int? step;
  final bool showProgress;

  const ReportStepScaffold({
    super.key,
    required this.title,
    required this.child,
    this.onBack,
    this.whiteHeader = false,
    this.step,
    this.showProgress = false,
  });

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
              // شريط حالة الهاتف الحقيقي؛ لا نرسم الساعة أو الشبكة كتزيين ثابت.
              ColoredBox(
                color: AppColors.primary,
                child: SizedBox(
                  width: double.infinity,
                  height: MediaQuery.paddingOf(context).top,
                ),
              ),
              Material(
                color: whiteHeader ? AppColors.surface : AppColors.background,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: SizedBox(
                    height: AppSizes.reportHeaderHeight,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(title, style: AppTextStyles.reportHeader),
                        ),
                        if (onBack != null)
                          IconButton(
                            tooltip: 'رجوع',
                            onPressed: onBack,
                            icon: const Icon(
                              Icons.chevron_left,
                              color: AppColors.navy,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (step != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'الخطوة $step من 5',
                        style: AppTextStyles.reportStep,
                      ),
                      if (showProgress) ...[
                        const SizedBox(height: AppSpacing.sm),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppSpacing.gap3),
                          child: LinearProgressIndicator(
                            value: step! / 5,
                            minHeight: AppSizes.size5,
                            color: AppColors.primary,
                            backgroundColor: AppColors.border,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              Expanded(child: SafeArea(top: false, child: child)),
            ],
          ),
        ),
      ),
    );
  }
}
