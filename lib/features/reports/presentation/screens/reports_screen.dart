// شاشة ضمن بلاغات المواطن؛ تعرض البيانات وتستقبل أحداث المستخدم.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/widgets/app_message_state.dart';
import 'package:fix_my_city_application/features/reports/logic/controllers/reports_controller.dart';
import 'package:fix_my_city_application/features/reports/presentation/widgets/reports_list.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, this.refreshRevision = 0});
  final int refreshRevision;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final ScrollController _scrollController = ScrollController();
  final ReportsController _controller = ReportsController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onStateChanged);
    _scrollController.addListener(_onScroll);
    _controller.refresh();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.extentAfter < 300) {
      _controller.loadMore();
    }
  }

  @override
  void didUpdateWidget(covariant ReportsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshRevision != widget.refreshRevision) {
      _controller.refresh();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppHeader(title: 'بلاغاتي', showBackButton: false, actions: [
      IconButton(
        tooltip: 'تحديث البلاغات',
        onPressed: _controller.isInitialLoading ? null : _controller.refresh,
        icon: const Icon(Icons.refresh),
      ),
    ]),
    body: _controller.isInitialLoading
        ? const Center(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: AppSpacing.md),
              Text('جاري تحميل بلاغاتك...'),
            ],
          ))
        : _controller.initialError != null
            ? AppMessageState(
                icon: Icons.wifi_off_outlined,
                title: 'تعذر تحميل البلاغات',
                description: _controller.initialError!,
                actionLabel: 'إعادة المحاولة / تحديث',
                onAction: _controller.refresh,
              )
            : _controller.reports.isEmpty
                ? AppMessageState(
                    icon: Icons.assignment_outlined,
                    title: 'لا توجد بلاغات حتى الآن',
                    description: 'عندما ترسل بلاغاً جديداً سيظهر هنا.',
                    actionLabel: 'تحديث',
                    onAction: _controller.refresh,
                  )
                : ReportsList(
                    reports: _controller.reports,
                    controller: _scrollController,
                    onRefresh: _controller.refresh,
                    isLoadingMore: _controller.isLoadingMore,
                    hasMore: _controller.hasMore,
                    loadMoreError: _controller.loadMoreError,
                    onLoadMore: _controller.retryLoadMore,
                  ),
  );
}
