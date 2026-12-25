// عرض تفاصيل البلاغ وبياناته وصورته وإتاحة الانتقال إلى السجل أو الإجراءات بحسب البوابة.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/core/widgets/portal_header.dart';
import 'package:fix_my_city_application/core/widgets/status_chip.dart';
import 'package:fix_my_city_application/features/employee/data/employee_reports_data.dart';
import 'package:fix_my_city_application/features/employee/presentation/widgets/employee_report_sections.dart';
import 'package:fix_my_city_application/features/reports/presentation/widgets/report_details_map.dart';
import 'package:fix_my_city_application/features/reports/presentation/widgets/report_details_photo.dart';

class ReportDetailsScreen extends StatelessWidget {
  const ReportDetailsScreen({
    super.key,
    required this.report,
    required this.reportData,
    required this.onBack,
    required this.onEditStatus,
    required this.onTransferReport,
    required this.onReviewDuplicates,
    this.potentialCount,
  });

  final SampleReport report;
  final Map<String, dynamic> reportData;
  final VoidCallback onBack;
  final VoidCallback? onEditStatus;
  final VoidCallback? onTransferReport;
  final VoidCallback? onReviewDuplicates;
  final int? potentialCount;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildHeader(),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.page,
            AppSpacing.md,
            AppSpacing.page,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'تفاصيل البلاغ',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: AppFontSizes.heading25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.gap5),
              Text(
                report.department,
                textAlign: TextAlign.right,
                style: TextStyle(color: AppColors.text),
              ),
              const SizedBox(height: AppSpacing.gap18),
              reportSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'رقم البلاغ',
                      style: TextStyle(color: AppColors.hint),
                    ),
                    const SizedBox(height: AppSpacing.gap5),
                    Text(
                      report.trackingNumber ?? report.id,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.bold,
                        fontSize: AppFontSizes.bodyLarge,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.between),
                    _statusChip(report.status),
                    const SizedBox(height: AppSpacing.between),
                    Text(
                      'تاريخ البلاغ: ${report.date}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: AppColors.text),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.gap14),
              ReportDetailsPhoto(report: reportData),
              const SizedBox(height: AppSpacing.gap14),
              reportSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    reportSectionTitle('وصف البلاغ'),
                    const SizedBox(height: AppSpacing.between),
                    Text(
                      report.description,
                      textAlign: TextAlign.right,
                      style: TextStyle(color: AppColors.navy, height: 1.6),
                    ),
                    const Divider(height: AppSizes.size24),
                    reportDetailRow('نوع المشكلة', report.category),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.gap14),
              reportSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    reportSectionTitle('موقع البلاغ'),
                    const SizedBox(height: AppSpacing.between),
                    ReportDetailsMap(report: reportData),
                    const SizedBox(height: AppSpacing.gap10),
                    reportDetailRow('الموقع', report.location),
                    const SizedBox(height: AppSpacing.sm),
                    reportDetailRow('معلم قريب', report.landmark),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.gap14),
              reportSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    reportDetailRow('القسم المسؤول', report.department),
                    const SizedBox(height: AppSpacing.gap10),
                    reportDetailRow(
                      'آخر تحديث',
                      report.lastUpdated.isEmpty
                          ? report.date
                          : report.lastUpdated,
                    ),
                    if (report.actionHistory.isNotEmpty) ...[
                      const Divider(height: AppSizes.size24),
                      reportSectionTitle('سجل الإجراءات'),
                      const SizedBox(height: AppSpacing.sm),
                      ...report.actionHistory.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.gap7,
                          ),
                          child: Text(
                            entry,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: AppFontSizes.caption,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _actionButton(
                context,
                'تعديل حالة البلاغ',
                filled: true,
                onPressed: onEditStatus,
              ),
              const SizedBox(height: AppSpacing.gap10),
              _actionButton(
                context,
                'تحويل إلى قسم آخر',
                onPressed: onTransferReport,
              ),
              const SizedBox(height: AppSpacing.gap10),
              _actionButton(
                context,
                potentialCount == null
                    ? 'إدارة البلاغات المكررة والمرتبطة'
                    : 'مراجعة التكرار ($potentialCount)',
                onPressed: onReviewDuplicates,
              ),
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: onBack,
                child: const Text(
                  '‹ العودة إلى لوحة القسم',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() => const PortalHeader(subtitle: 'بوابة مدير القسم');

  Widget _statusChip(String status) => StatusChip(status: status);

  Widget _actionButton(
    BuildContext context,
    String title, {
    required VoidCallback? onPressed,
    bool filled = false,
  }) => AppButton(label: title, outlined: !filled, onPressed: onPressed);
}
