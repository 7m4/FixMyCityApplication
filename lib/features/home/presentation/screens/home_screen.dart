// الصفحة الرئيسية للمواطن؛ تعرض ملخص أحدث البلاغات وتفتح قائمة البلاغات.
import 'package:fix_my_city_application/core/widgets/app_card.dart';
import 'package:fix_my_city_application/core/widgets/section_title.dart';
import 'package:fix_my_city_application/features/home/presentation/widgets/report_list_item_row.dart';
import 'package:fix_my_city_application/features/reports/data/models/report_statistics.dart';
import 'package:fix_my_city_application/features/reports/presentation/screens/report_details_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/repositories/auth_repository.dart';
import 'package:fix_my_city_application/repositories/reports_repository.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.onOpenReports,
    this.refreshRevision = 0,
    this.loadRecent,
    super.key,
  });
  final VoidCallback onOpenReports;
  final int refreshRevision;
  final Future<List<UserReportListItem>> Function()? loadRecent;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<UserReportListItem>> _recentReports;
  late Future<ReportStatistics> _statistics;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshRevision != widget.refreshRevision) _load();
  }

  void _loadStatistics() {
    setState(() {
      _statistics = ReportRepository().getStatistics();
    });
  }

  void _load() {
    _recentReports =
        widget.loadRecent?.call() ??
        const ReportRepository().getMyReports(page: 1, size: 3);
    _statistics = const ReportRepository().getStatistics();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppHeader(
      title: 'FixMyCity',
      titleDirection: TextDirection.ltr,
      showBackButton: false,
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.page,
        AppSpacing.page,
        AppSpacing.gap100,
      ),
      children: [
        Text(
          'مرحباً، ${AuthSession.instance.firstName}',
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: AppFontSizes.titleLarge,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.gap5),
        const Text(
          'ساعد في تحسين مدينتك بالإبلاغ عن المشاكل.',
          style: TextStyle(color: AppColors.text),
        ),
        const SizedBox(height: AppSpacing.gap18),
        FutureBuilder<ReportStatistics>(
          future: _statistics,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snapshot.error?.toString() ?? 'تعذر تحميل أنواع البلاغات',
                    ),
                    TextButton(
                      onPressed: () => _loadStatistics(),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            }
            ReportStatistics statisticsData = snapshot.data!;
            return AppCard(
              backgroundColor: AppColors.primary,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "إجمالي البلاغات",
                        style: AppTextStyles.primaryButton,
                      ),
                      Text(
                        "${statisticsData.totalReports}",
                        style: AppTextStyles.primaryButton,
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.gap25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: AppCard(
                          backgroundColor: AppColors.legacyHeaderAccent,

                          child: Text(
                            style: TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight(700),
                            ),
                            "${statisticsData.completedReports + statisticsData.rejectedReports} مُنجز",
                          ),
                        ),
                      ),
                      SizedBox(width: AppSpacing.gap15),
                      Expanded(
                        child: AppCard(
                          backgroundColor: AppColors.legacyHeaderAccent,
                          child: Text(
                            style: TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight(700),
                            ),
                            "${statisticsData.totalReports - statisticsData.completedReports - statisticsData.rejectedReports} قيد المعالجة",
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.gap22),
        const SectionTitle(title: "أحدث البلاغات"),
        FutureBuilder<List<UserReportListItem>>(
          future: _recentReports,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snapshot.error?.toString() ?? 'تعذر تحميل أنواع البلاغات',
                    ),
                    TextButton(
                      onPressed: () => _loadStatistics(),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            }
            List<UserReportListItem> reports = snapshot.data!;
            return Column(
              children: reports.map((r) {
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.gap22),
                  child: FutureBuilder<String>(
                    future: const ReportRepository().getIssueTypeName(
                      r.id,
                      r.issueTypeId,
                    ),
                    builder: (context, labelSnapshot) => ReportListItemRow(
                      issueType: labelSnapshot.data ?? 'نوع المشكلة ${r.issueTypeId}',
                      trackingNumber: r.trackingNumber,
                      dateTime: r.createdAt?.toString() ?? '',
                      status: r.status,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReportDetailsScreen(report: {'id': r.id}),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),

        TextButton(
          onPressed: widget.onOpenReports,
          child: const Text('الانتقال إلى بلاغاتي'),
        ),
      ],
    ),
  );
}
