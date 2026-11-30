import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/status_chip.dart';
import '../widgets/employee_report_sections.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/portal_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/employee_reports_data.dart';

class ReportDetailsScreen extends StatelessWidget {
  const ReportDetailsScreen({
    super.key,
    required this.report,
    required this.onBack,
    required this.onEditStatus,
    required this.onTransferReport,
    required this.onReviewDuplicates,
  });

  final SampleReport report;
  final VoidCallback onBack;
  final VoidCallback onEditStatus;
  final VoidCallback onTransferReport;
  final VoidCallback onReviewDuplicates;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildHeader(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'تفاصيل البلاغ',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                report.department,
                textAlign: TextAlign.right,
                style: TextStyle(color: AppColors.text),
              ),
              const SizedBox(height: 18),
              reportSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'رقم البلاغ',
                      style: TextStyle(color: AppColors.hint),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      report.id,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _statusChip(report.status),
                    const SizedBox(height: 12),
                    Text(
                      'تاريخ البلاغ: ${report.date}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: AppColors.text),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image_outlined,
                      size: 42,
                      color: AppColors.primary,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'موضع صورة البلاغ الأصلية',
                      style: TextStyle(color: AppColors.text),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              reportSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    reportSectionTitle('وصف البلاغ'),
                    const SizedBox(height: 12),
                    Text(
                      report.description,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: AppColors.navy,
                        height: 1.6,
                      ),
                    ),
                    const Divider(height: 24),
                    reportDetailRow('نوع المشكلة', report.category),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              reportSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    reportSectionTitle('موقع البلاغ'),
                    const SizedBox(height: 12),
                    Container(
                      height: 95,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.location_on,
                        color: AppColors.primary,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 10),
                    reportDetailRow('الموقع', report.location),
                    const SizedBox(height: 8),
                    reportDetailRow('معلم قريب', report.landmark),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              reportSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    reportDetailRow('القسم المسؤول', report.department),
                    const SizedBox(height: 10),
                    reportDetailRow(
                      'آخر تحديث',
                      report.lastUpdated.isEmpty ? report.date : report.lastUpdated,
                    ),
                    if (report.actionHistory.isNotEmpty) ...[
                      const Divider(height: 24),
                      reportSectionTitle('سجل الإجراءات'),
                      const SizedBox(height: 8),
                      ...report.actionHistory.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Text(
                            entry,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _actionButton(
                context,
                'تعديل حالة البلاغ',
                filled: true,
                onPressed: onEditStatus,
              ),
              const SizedBox(height: 10),
              _actionButton(
                context,
                'تحويل إلى قسم آخر',
                onPressed: onTransferReport,
              ),
              const SizedBox(height: 10),
              _actionButton(
                context,
                'مراجعة البلاغات المتكررة - ${report.possibleDuplicateIds.length}',
                onPressed: onReviewDuplicates,
              ),
              const SizedBox(height: 16),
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
              const Center(
                child: Text(
                  'نموذج تجريبي · بيانات افتراضية',
                  style: TextStyle(
                    color: AppColors.hint,
                    fontSize: 12,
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

  Widget _actionButton(BuildContext context, String title, {
    required VoidCallback onPressed, bool filled = false,
  }) => AppButton(label: title, outlined: !filled, onPressed: onPressed);
}
