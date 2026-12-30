// عنصر عرض قابل لإعادة الاستخدام ضمن بلاغات المواطن؛ يستقبل مدخلاته عبر Constructor.
import 'package:fix_my_city_application/features/home/presentation/widgets/report_list_item_row.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/repositories/report_repository.dart';
import 'package:fix_my_city_application/core/models/user_report_list_item.dart';
import 'package:fix_my_city_application/features/reports/presentation/screens/report_details_screen.dart';
import 'package:fix_my_city_application/features/reports/presentation/widgets/report_card.dart';

class ReportsList extends StatelessWidget {
  const ReportsList({
    super.key,
    required this.reports,
    required this.controller,
    required this.onRefresh,
    required this.isLoadingMore,
    required this.hasMore,
    required this.loadMoreError,
    required this.onLoadMore,
  });

  final List<UserReportListItem> reports;
  final ScrollController controller;
  final Future<void> Function() onRefresh;
  final bool isLoadingMore;
  final bool hasMore;
  final String? loadMoreError;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView.builder(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        AppSpacing.gap100,
      ),
      itemCount: reports.length + 1,
      itemBuilder: (context, index) {
        if (index == reports.length) return _footer();
        final item = reports[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.between),
          // child: ReportCard(onTap: () => Navigator.push(context, MaterialPageRoute(
          //   builder: (_) => ReportDetailsScreen(report: {'id': item.id}),
          // )), report: {
          //   'location': 'الجهة المسؤولة: ${item.organizationId}',

          // }),
          child: ReportListItemRow(
            issueType: "${item.issueTypeId}",
            trackingNumber: item.trackingNumber,
            status: item.status,
            dateTime: item.formattedDate,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReportDetailsScreen(report: {'id': item.id}),
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _footer() {
    if (isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.page),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.between),
        child: Column(
          children: [
            Text(loadMoreError!, textAlign: TextAlign.center),
            TextButton(
              onPressed: onLoadMore,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }
    if (!hasMore) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: Text(
            'تم عرض جميع البلاغات',
            style: TextStyle(color: AppColors.text),
          ),
        ),
      );
    }
    return const SizedBox(height: AppSpacing.lg);
  }
}
