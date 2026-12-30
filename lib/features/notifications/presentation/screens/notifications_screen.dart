// إدارة تحميل الإشعارات وعرضها والانتقال إلى تفاصيل البلاغ.
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/section_title.dart';
import 'package:fix_my_city_application/features/notifications/presentation/widgets/notification_row.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dio/dio.dart';
import 'package:fix_my_city_application/core/network/api_exception.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/repositories/notifications_repository.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.organizationMode = false});
  final bool organizationMode;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _pageSize = 20;
  final _items = <Map<String, dynamic>>[];
  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;
  String? _error;
  bool _retryRefresh = false;
  final List _unreadNotifications = [];
  final List _readNotifications = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  final _repository = const NotificationsRepository();

  Future<void> _load({bool refresh = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final page = refresh ? 1 : _page;
    try {
      // تستدعي الشاشة Repository؛ تفاصيل URL وJSON موجودة في طبقة data.
      final items = await _repository.getNotifications(
        page: page,
        size: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        if (refresh) {
          _items.clear();
          _unreadNotifications.clear();
          _readNotifications.clear();
        }
        _items.addAll(items);
        for (final item in items) {
          final isRead = item['isRead'] == true;
          if (isRead) {
            _readNotifications.add(item);
          } else {
            _unreadNotifications.add(item);
          }
        }
        _page = page + 1;
        _hasMore = items.length == _pageSize;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _retryRefresh = refresh;
        final cause = error is DioException ? error.error : error;
        _error = cause is ApiException
            ? cause.message
            : 'تعذر تحميل الإشعارات.';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markAsRead(Map<String, dynamic> item) async {
    final id = int.tryParse(item['id']?.toString() ?? '');
    if (id == null || item['isRead'] == true) return;

    try {
      await _repository.markAsRead(id);
      if (!mounted) return;
      setState(() {
        item['isRead'] = true;
        _unreadNotifications.remove(item);
        _readNotifications.insert(0, item);
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  Future<void> _markAllAsRead() async {
    if (_unreadNotifications.isEmpty) return;

    try {
      await _repository.markAllAsRead();
      if (!mounted) return;
      setState(() {
        for (final item in _unreadNotifications) {
          item['isRead'] = true;
        }
        _readNotifications.insertAll(0, _unreadNotifications);
        _unreadNotifications.clear();
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppHeader(
      title: 'الإشعارات',
      actions: [
        IconButton(
          tooltip: 'قراءة جميع الإشعارات',
          onPressed: _unreadNotifications.isEmpty ? null : _markAllAsRead,
          icon: const Icon(Icons.done_all),
        ),
      ],
    ),
    body: RefreshIndicator(
      onRefresh: () => _load(refresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          SectionTitle(
            title: "مركز الإشعارات",
            subtitle: "تابع اخر التحديثات المتعلقة بالبلاغات",
          ),
          SizedBox(height: AppSpacing.gap10),
          if (_unreadNotifications.isEmpty && !_loading && _error == null)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: AppSizes.largeButtonHeight,
                    color: AppColors.primary,
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text('لا توجد إشعارات'),
                ],
              ),
            ),
          Row(
            children: [
              Text("جديد", style: AppTextStyles.reportHeading),
              SizedBox(width: AppSpacing.gap10),
              Text(
                "لديك ${_unreadNotifications.length} غير مقروءة",
                style: AppTextStyles.fieldHint,
              ),
            ],
          ),
          SizedBox(height: AppSpacing.gap15),

          for (final item in _unreadNotifications)
            Column(
              children: [
                NotificationRow(
                  item: item,
                  organizationMode: widget.organizationMode,
                  onMarkRead: () => _markAsRead(item),
                ),
                SizedBox(height: AppSpacing.gap7),
              ],
            ),
          Row(
            children: [
              Text("مقروءة", style: AppTextStyles.reportHeading),
              SizedBox(width: AppSpacing.gap10),
            ],
          ),
          SizedBox(height: AppSpacing.gap35),

          if (_readNotifications.isEmpty && !_loading && _error == null)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  SizedBox(height: AppSpacing.md),
                  Text('لا يوجد اشعارات مقروءة بعد'),
                ],
              ),
            ),

          for (final item in _readNotifications)
            Column(
              children: [
                NotificationRow(
                  item: item,
                  organizationMode: widget.organizationMode,
                ),
                SizedBox(height: AppSpacing.gap7),
              ],
            ),

          if (_loading) const Center(child: CircularProgressIndicator()),
          if (_error != null) ...[
            Text(_error!, textAlign: TextAlign.center),
            TextButton(
              onPressed: () => _load(refresh: _retryRefresh),
              child: const Text('إعادة المحاولة'),
            ),
          ],
          if (!_loading && _error == null && _hasMore && _items.isNotEmpty)
            TextButton(
              onPressed: () => _load(),
              child: const Text('عرض المزيد'),
            ),
        ],
      ),
    ),
  );
}
