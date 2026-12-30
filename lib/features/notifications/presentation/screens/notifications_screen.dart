// عرض الإشعارات وتمرير تفاعلات المستخدم إلى NotificationsController.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/widgets/section_title.dart';
import 'package:fix_my_city_application/features/notifications/logic/controllers/notifications_controller.dart';
import 'package:fix_my_city_application/features/notifications/presentation/widgets/notification_row.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.organizationMode = false});
  final bool organizationMode;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final NotificationsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = NotificationsController()..addListener(_onChanged);
    _controller.load();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  Future<void> _markAsRead(Map<String, dynamic> item) async {
    try {
      await _controller.markAsRead(item);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      await _controller.markAllAsRead();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = _controller.unread;
    final read = _controller.read;

    return Scaffold(
      appBar: AppHeader(
        title: 'الإشعارات',
        actions: [
          IconButton(
            tooltip: 'قراءة جميع الإشعارات',
            onPressed: _controller.hasUnread ? _markAllAsRead : null,
            icon: const Icon(Icons.done_all),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _controller.load(refresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const SectionTitle(
              title: 'مركز الإشعارات',
              subtitle: 'تابع آخر التحديثات المتعلقة بالبلاغات',
            ),
            const SizedBox(height: AppSpacing.gap10),
            if (!_controller.hasItems &&
                !_controller.isLoading &&
                _controller.error == null)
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
                Text('جديد', style: AppTextStyles.reportHeading),
                const SizedBox(width: AppSpacing.gap10),
                Text(
                  'لديك ${unread.length} غير مقروءة',
                  style: AppTextStyles.fieldHint,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.gap15),
            for (final item in unread)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.gap7),
                child: NotificationRow(
                  item: item,
                  organizationMode: widget.organizationMode,
                  onMarkRead: () => _markAsRead(item),
                ),
              ),
            Text('مقروءة', style: AppTextStyles.reportHeading),
            const SizedBox(height: AppSpacing.gap15),
            if (read.isEmpty &&
                !_controller.isLoading &&
                _controller.error == null)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Text('لا توجد إشعارات مقروءة بعد'),
              ),
            for (final item in read)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.gap7),
                child: NotificationRow(
                  item: item,
                  organizationMode: widget.organizationMode,
                ),
              ),
            if (_controller.isLoading)
              const Center(child: CircularProgressIndicator()),
            if (_controller.error != null) ...[
              Text(_controller.error!, textAlign: TextAlign.center),
              TextButton(
                onPressed: _controller.retry,
                child: const Text('إعادة المحاولة'),
              ),
            ],
            if (!_controller.isLoading &&
                _controller.error == null &&
                _controller.hasMore &&
                _controller.hasItems)
              TextButton(
                onPressed: _controller.load,
                child: const Text('عرض المزيد'),
              ),
          ],
        ),
      ),
    );
  }
}
