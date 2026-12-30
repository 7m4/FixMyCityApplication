// إدارة بيانات الإشعارات والتحميل والترقيم وحالة القراءة.
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import 'package:fix_my_city_application/core/network/api_exception.dart';
import 'package:fix_my_city_application/core/repositories/notifications_repository.dart';

class NotificationsController extends ChangeNotifier {
  NotificationsController({NotificationsRepository? repository})
      : _repository = repository ?? const NotificationsRepository();

  static const pageSize = 20;
  final NotificationsRepository _repository;
  final List<Map<String, dynamic>> _items = [];

  List<Map<String, dynamic>> get unread =>
      _items.where((item) => item['isRead'] != true).toList();
  List<Map<String, dynamic>> get read =>
      _items.where((item) => item['isRead'] == true).toList();
  bool get isLoading => _loading;
  bool get hasMore => _hasMore;
  bool get hasItems => _items.isNotEmpty;
  bool get hasUnread => unread.isNotEmpty;
  String? get error => _error;

  int _nextPage = 1;
  bool _loading = false;
  bool _hasMore = true;
  String? _error;
  bool _retryRefresh = false;

  Future<void> load({bool refresh = false}) async {
    if (_loading || (!refresh && !_hasMore)) return;
    _loading = true;
    _error = null;
    notifyListeners();

    final page = refresh ? 1 : _nextPage;
    try {
      final rows = await _repository.getNotifications(
        page: page,
        size: pageSize,
      );
      if (refresh) _items.clear();
      for (final row in rows) {
        final id = row['id']?.toString();
        if (!_items.any((item) => item['id']?.toString() == id)) {
          _items.add(row);
        }
      }
      _nextPage = page + 1;
      _hasMore = rows.length == pageSize;
    } catch (error) {
      _retryRefresh = refresh;
      final cause = error is DioException ? error.error : error;
      _error = cause is ApiException
          ? cause.message
          : 'تعذر تحميل الإشعارات.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> retry() => load(refresh: _retryRefresh);

  Future<void> markAsRead(Map<String, dynamic> item) async {
    final id = int.tryParse(item['id']?.toString() ?? '');
    if (id == null || item['isRead'] == true) return;
    await _repository.markAsRead(id);
    item['isRead'] = true;
    notifyListeners();
  }

  Future<void> markAllAsRead() async {
    if (!hasUnread) return;
    await _repository.markAllAsRead();
    for (final item in unread) {
      item['isRead'] = true;
    }
    notifyListeners();
  }
}
