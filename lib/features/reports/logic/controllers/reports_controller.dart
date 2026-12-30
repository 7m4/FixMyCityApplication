// إدارة قائمة بلاغات المواطن وحالات التحميل والتحديث والتقسيم إلى صفحات.
import 'package:flutter/foundation.dart';

import 'package:fix_my_city_application/core/repositories/report_repository.dart';
import 'package:fix_my_city_application/core/models/user_report_list_item.dart';

/// Owns pagination, refresh, error and loading state, independently of widgets.
class ReportsController extends ChangeNotifier {
  ReportsController({ReportRepository? repository, this.pageSize = 10})
      : _repository = repository ?? const ReportRepository();

  final ReportRepository _repository;
  final int pageSize;
  final List<UserReportListItem> _reports = [];
  List<UserReportListItem> get reports => List.unmodifiable(_reports);

  int _nextPage = 1;
  int _generation = 0;
  bool _disposed = false;
  bool isInitialLoading = true;
  bool isLoadingMore = false;
  bool hasMore = true;
  String? initialError;
  String? loadMoreError;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> refresh() async {
    final generation = ++_generation;
    isInitialLoading = true;
    initialError = null;
    loadMoreError = null;
    isLoadingMore = false;
    hasMore = true;
    _nextPage = 1;
    _notify();

    try {
      final page = await _repository.getMyReports(page: 1, size: pageSize);
      if (_disposed || generation != _generation) return;
      _reports
        ..clear()
        ..addAll(page);
      _nextPage = 2;
      hasMore = page.length == pageSize;
      isInitialLoading = false;
      _notify();
    } catch (error) {
      if (_disposed || generation != _generation) return;
      isInitialLoading = false;
      initialError = error.toString();
      _notify();
    }
  }

  Future<void> retryLoadMore() async {
    loadMoreError = null;
    await loadMore();
  }

  Future<void> loadMore() async {
    if (_disposed || isInitialLoading || isLoadingMore || !hasMore ||
        initialError != null || loadMoreError != null) {
      return;
    }
    final generation = _generation;
    final pageNumber = _nextPage;
    isLoadingMore = true;
    loadMoreError = null;
    _notify();

    try {
      final page = await _repository.getMyReports(
        page: pageNumber, size: pageSize,
      );
      if (_disposed || generation != _generation) return;
      final knownIds = _reports.map((report) => report.id).toSet();
      _reports.addAll(page.where((report) => knownIds.add(report.id)));
      _nextPage = pageNumber + 1;
      hasMore = page.length == pageSize;
      isLoadingMore = false;
      _notify();
    } catch (error) {
      if (_disposed || generation != _generation) return;
      isLoadingMore = false;
      loadMoreError = error.toString();
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
