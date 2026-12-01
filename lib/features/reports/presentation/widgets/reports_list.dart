import 'package:material_ui/material_ui.dart';
import 'package:fix_my_city_application/features/reports/data/repositories/report_repository.dart';
import '../../../../core/theme/app_colors.dart';
import 'report_card.dart';
import '../screens/report_details_screen.dart';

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
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      itemCount: reports.length + 1,
      itemBuilder: (context, index) {
        if (index == reports.length) return _footer();
        final item = reports[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ReportCard(onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => ReportDetailsScreen(report: {'id': item.id}),
          )), report: {
            'title': 'بلاغ رقم ${item.trackingNumber}',
            'id': item.trackingNumber,
            'status': item.statusLabel,
            'issueType': 'نوع المشكلة: ${item.issueTypeId}',
            'location': 'الجهة المسؤولة: ${item.organizationId}',
            'date': item.formattedDate,
          }),
        );
      },
    ),
  );

  Widget _footer() {
    if (isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(children: [
          Text(loadMoreError!, textAlign: TextAlign.center),
          TextButton(onPressed: onLoadMore, child: const Text('إعادة المحاولة')),
        ]),
      );
    }
    if (!hasMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('تم عرض جميع البلاغات',
          style: TextStyle(color: AppColors.text))),
      );
    }
    return const SizedBox(height: 24);
  }
}
