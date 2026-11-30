import 'package:flutter/material.dart';
import '../../../../core/network/report_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/report_card.dart';
import '../../../../core/widgets/app_bar.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, this.refreshRevision = 0});

  /// Increment to refresh when returning from creating a report.
  final int refreshRevision;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  static const int _pageSize = 10;
  final ScrollController _scrollController = ScrollController();
  final List<UserReportListItem> _reports = [];

  int _nextPage = 1;
  int _requestGeneration = 0;
  bool _initialLoading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _initialError;
  String? _loadMoreError;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _refresh();
  }

  @override
  void didUpdateWidget(covariant ReportsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshRevision != widget.refreshRevision) {
      _refresh();
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 300 &&
        !_initialLoading && !_loadingMore && _hasMore &&
        _initialError == null && _loadMoreError == null) {
      _loadMore();
    }
  }

  Future<void> _refresh() async {
    final generation = ++_requestGeneration;
    setState(() {
      _initialLoading = true;
      _initialError = null;
      _loadMoreError = null;
      _loadingMore = false;
      _hasMore = true;
      _nextPage = 1;
    });
    try {
      final reports = await const ReportRepository()
          .getMyReports(page: 1, size: _pageSize);
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _reports
          ..clear()
          ..addAll(reports);
        _nextPage = 2;
        _hasMore = reports.length == _pageSize;
        _initialLoading = false;
      });
    } catch (error) {
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _initialLoading = false;
        _initialError = error.toString();
      });
    }
  }

  Future<void> _loadMore() async {
    if (_initialLoading || _loadingMore || !_hasMore) return;
    final generation = _requestGeneration;
    final page = _nextPage;
    setState(() {
      _loadingMore = true;
      _loadMoreError = null;
    });
    try {
      final reports = await const ReportRepository()
          .getMyReports(page: page, size: _pageSize);
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        final knownIds = _reports.map((r) => r.id).toSet();
        _reports.addAll(reports.where((r) => knownIds.add(r.id)));
        _nextPage = page + 1;
        _hasMore = reports.length == _pageSize;
        _loadingMore = false;
      });
    } catch (error) {
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _loadingMore = false;
        _loadMoreError = error.toString();
      });
    }
  }

  @override
  void dispose() {
    _requestGeneration++;
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppHeader(title: 'بلاغاتي', showBackButton: false, actions: [
      IconButton(
        tooltip: 'تحديث البلاغات',
        onPressed: _initialLoading ? null : _refresh,
        icon: const Icon(Icons.refresh),
      ),
    ]),
    body: _initialLoading
        ? const Center(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 16),
              Text('جاري تحميل بلاغاتك...'),
            ],
          ))
        : _initialError != null
            ? _messageState(
                Icons.wifi_off_outlined,
                'تعذر تحميل البلاغات',
                _initialError!,
              )
            : _reports.isEmpty
                ? _messageState(
                    Icons.assignment_outlined,
                    'لا توجد بلاغات حتى الآن',
                    'عندما ترسل بلاغاً جديداً سيظهر هنا.',
                  )
                : RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                      itemCount: _reports.length + 1,
                      itemBuilder: (context, index) {
                        if (index == _reports.length) {
                          return _footer();
                        }
                        final item = _reports[index];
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

  Widget _messageState(IconData icon, String title, String description) {
    return Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: AppColors.primary, size: 58),
        const SizedBox(height: 16),
        Text(title, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold,
            color: AppColors.navy)),
        const SizedBox(height: 8),
        Text(description, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _refresh,
          icon: const Icon(Icons.refresh),
          label: const Text('إعادة المحاولة / تحديث'),
        ),
      ]),
    ));
  }

  Widget _footer() {
    if (_loadingMore) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    if (_loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(children: [
          Text(_loadMoreError!, textAlign: TextAlign.center),
          TextButton(onPressed: _loadMore, child: const Text('إعادة المحاولة')),
        ]),
      );
    }
    if (!_hasMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('تم عرض جميع البلاغات',
          style: TextStyle(color: AppColors.text))),
      );
    }
    return const SizedBox(height: 24);
  }
}
