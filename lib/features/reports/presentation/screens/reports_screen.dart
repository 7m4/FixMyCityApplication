import 'package:flutter/material.dart';
import '../../logic/reports_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/report_card.dart';
import '../widgets/reports_states.dart';
import '../../../../core/widgets/app_bar.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, this.refreshRevision = 0});

  /// Increment to refresh when returning from creating a report.
  final int refreshRevision;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _controller = ReportsController();
  final _scrollController = ScrollController();
  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _scrollController.addListener(_onScroll);
    _controller.refresh();
  }

  @override
  void didUpdateWidget(covariant ReportsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshRevision != widget.refreshRevision) {
      _controller.refresh();
    }
  }

  void _onChanged() { if (mounted) setState(() {}); }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 300 &&
        !_controller.initialLoading && !_controller.loadingMore && _controller.hasMore &&
        _controller.initialError == null && _controller.loadMoreError == null) {
      _controller.loadMore();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppHeader(title: 'بلاغاتي', showBackButton: false, actions: [
      IconButton(
        tooltip: 'تحديث البلاغات',
        onPressed: _controller.initialLoading ? null : _controller.refresh,
        icon: const Icon(Icons.refresh),
      ),
    ]),
    body: _controller.initialLoading
        ? const Center(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 16),
              Text('جاري تحميل بلاغاتك...'),
            ],
          ))
        : _controller.initialError != null
            ? _messageState(
                Icons.wifi_off_outlined,
                'تعذر تحميل البلاغات',
                _controller.initialError!,
              )
            : _controller.reports.isEmpty
                ? _messageState(
                    Icons.assignment_outlined,
                    'لا توجد بلاغات حتى الآن',
                    'عندما ترسل بلاغاً جديداً سيظهر هنا.',
                  )
                : RefreshIndicator(
                    onRefresh: _controller.refresh,
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                      itemCount: _controller.reports.length + 1,
                      itemBuilder: (context, index) {
                        if (index == _controller.reports.length) {
                          return _footer();
                        }
                        final item = _controller.reports[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ReportCard(
                            report: {
                              'title': 'بلاغ رقم ${item.trackingNumber}',
                              'id': item.trackingNumber,
                              'status': item.statusLabel,
                              'issueType': 'نوع المشكلة: ${item.issueTypeId}',
                              'location': 'الجهة المسؤولة: ${item.organizationId}',
                              'date': item.formattedDate,
                            },
                          ),
                        );
                      },
                    ),
                  ),
  );

  Widget _messageState(IconData icon, String title, String description) =>
      ReportsMessage(icon: icon, title: title, description: description,
        onRefresh: _controller.refresh);

  Widget _footer() => ReportsFooter(loading: _controller.loadingMore,
    hasMore: _controller.hasMore, error: _controller.loadMoreError, onRetry: _controller.loadMore);
}
