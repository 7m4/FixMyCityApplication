// الصفحة الرئيسية للمواطن؛ تعرض ملخص أحدث البلاغات وتفتح قائمة البلاغات.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';
import 'package:fix_my_city_application/features/authentication/data/repositories/auth_repository.dart';
import 'package:fix_my_city_application/features/reports/data/repositories/report_repository.dart';
import 'package:fix_my_city_application/features/reports/presentation/screens/report_details_screen.dart';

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
  late Future<List<UserReportListItem>> _recent;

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

  void _load() {
    _recent =
        widget.loadRecent?.call() ??
        const ReportRepository().getMyReports(page: 1, size: 3);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppHeader(
      title: 'FixMyCity',
      titleDirection: TextDirection.ltr,
      showBackButton: false,
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.page, AppSpacing.page, AppSpacing.gap100),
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
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ملخص البلاغات',
                style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.bold,
                  fontSize: AppFontSizes.subtitleLarge,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FutureBuilder<List<UserReportListItem>>(
                future: _recent,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const LinearProgressIndicator();
                  }
                  if (snapshot.hasError) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('تعذر تحميل آخر البلاغات.'),
                        TextButton(
                          onPressed: () => setState(_load),
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    );
                  }
                  final reports = snapshot.data ?? const [];
                  if (reports.isEmpty) return const Text('لا توجد بلاغات بعد.');
                  return Column(
                    children: [
                      for (final item in reports.take(3))
                        Material(
                          type: MaterialType.transparency,
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              item.trackingNumber,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.start,
                            ),
                            subtitle: Text(item.statusLabel),
                            onTap: item.id.isEmpty
                                ? null
                                : () => Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) => ReportDetailsScreen(
                                        report: {'id': item.id},
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.gap22),
        TextButton(
          onPressed: widget.onOpenReports,
          child: const Text('الانتقال إلى بلاغاتي'),
        ),
      ],
    ),
  );
}
