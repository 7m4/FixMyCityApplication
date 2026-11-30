import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/portal_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/employee_reports_data.dart';
import '../../logic/employee_report_queries.dart';
import '../widgets/duplicate_report_cards.dart';

class DuplicateReportsScreen extends StatelessWidget {
  const DuplicateReportsScreen({
    super.key,
    required this.reports,
    required this.onReviewReport,
    this.primaryReportId = 'FMC-2026-1042',
    this.onBack,
  });

  final List<SampleReport> reports;
  final String primaryReportId;
  final ValueChanged<SampleReport> onReviewReport;
  final VoidCallback? onBack;


  @override
  Widget build(BuildContext context) {
    if (reports.isEmpty) {
      return const Center(child: Text('لا توجد بلاغات للمراجعة.'));
    }
    final primaryReport = EmployeeReportQueries.primary(reports, primaryReportId);
    final duplicateReports = EmployeeReportQueries.duplicates(reports, primaryReport);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _header(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'البلاغات المكررة',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'راجع البلاغات المتشابهة قبل ربطها',
                textAlign: TextAlign.right,
                style: TextStyle(color: AppColors.text, fontSize: 13),
              ),
              if (onBack != null) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_forward, size: 17),
                    label: const Text('العودة إلى تفاصيل البلاغ'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
              ],
              const SizedBox(height: 16),
              _sectionHeading('البلاغ الأساسي', Icons.assignment_outlined),
              const SizedBox(height: 10),
              PrimaryDuplicateReportCard(primaryReport: primaryReport),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'بلاغات محتمل تكرارها',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${duplicateReports.length} بلاغات',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...duplicateReports.map((report) => CandidateDuplicateReportCard(
                report: report, onReviewReport: onReviewReport)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7E8),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: const Color(0xFFF1D9A8)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: AppColors.warning, size: 20),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'لن يتم ربط أي بلاغ قبل مراجعته وتأكيدك. يمكنك مراجعة تفاصيل كل بلاغ قبل اتخاذ القرار.',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: AppColors.navy,
                          fontSize: 12,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'نموذج تجريبي · بيانات افتراضية',
                  style: TextStyle(color: AppColors.hint, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _header() => const PortalHeader(subtitle: 'بوابة مدير القسم');

  Widget _sectionHeading(String title, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 8),
        Icon(icon, color: AppColors.primary, size: 20),
      ],
    );
  }

}
