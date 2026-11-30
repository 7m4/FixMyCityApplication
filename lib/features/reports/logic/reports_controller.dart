import 'package:flutter/foundation.dart';
import '../../../core/network/report_repository.dart';

class ReportsController extends ChangeNotifier {
  bool _disposed = false;
  static const int _pageSize = 10;
  final List<UserReportListItem> reports = [];

  int _nextPage = 1;
  int _requestGeneration = 0;
  bool initialLoading = true;
  bool loadingMore = false;
  bool hasMore = true;
  String? initialError;
  String? loadMoreError;

  Future<void> refresh() async {
    final generation = ++_requestGeneration;
    _update(() {
      initialLoading = true;
      initialError = null;
      loadMoreError = null;
      loadingMore = false;
      hasMore = true;
      _nextPage = 1;
    });
    try {
      final reports = await const ReportRepository()
          .getMyReports(page: 1, size: _pageSize);
      if (_disposed || generation != _requestGeneration) return;
      _update(() {
        reports
          ..clear()
          ..addAll(reports);
        _nextPage = 2;
        hasMore = reports.length == _pageSize;
        initialLoading = false;
      });
    } catch (error) {
      if (_disposed || generation != _requestGeneration) return;
      _update(() {
        initialLoading = false;
        initialError = error.toString();
      });
    }
  }

  Future<void> loadMore() async {
    if (initialLoading || loadingMore || !hasMore) return;
    final generation = _requestGeneration;
    final page = _nextPage;
    _update(() {
      loadingMore = true;
      loadMoreError = null;
    });
    try {
      final reports = await const ReportRepository()
          .getMyReports(page: page, size: _pageSize);
      if (_disposed || generation != _requestGeneration) return;
      _update(() {
        final knownIds = reports.map((r) => r.id).toSet();
        reports.addAll(reports.where((r) => knownIds.add(r.id)));
        _nextPage = page + 1;
        hasMore = reports.length == _pageSize;
        loadingMore = false;
      });
    } catch (error) {
      if (_disposed || generation != _requestGeneration) return;
      _update(() {
        loadingMore = false;
        loadMoreError = error.toString();
      });
    }
  }


  void _update(VoidCallback action) { if (_disposed) return; action(); notifyListeners(); }
  @override
  void dispose() { _disposed = true; _requestGeneration++; super.dispose(); }
}
