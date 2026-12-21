import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../reports/presentation/screens/report_details_screen.dart';
import '../../../employee/data/organization_report_repository.dart';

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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final page = refresh ? 1 : _page;
    try {
      final response = await ApiClient.instance.get(
        '/api/Notifications/list',
        query: {'pageNumber': '$page', 'pageSize': '$_pageSize'},
      );
      final data = response['data'];
      if (data is! List) {
        throw const ApiException('استجابة غير صالحة من الخادم.');
      }
      final items = data
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      if (!mounted) return;
      setState(() {
        if (refresh) _items.clear();
        _items.addAll(items);
        _page = page + 1;
        _hasMore = items.length == _pageSize;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _retryRefresh = refresh;
        _error = error is ApiException
            ? error.message
            : 'تعذر تحميل الإشعارات.';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _hasReportId(Map<String, dynamic> item) {
    final id = item['reportId'];
    return id is String && id.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppHeader(title: 'الإشعارات'),
    body: RefreshIndicator(
      onRefresh: () => _load(refresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (_items.isEmpty && !_loading && _error == null)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 56,
                    color: AppColors.primary,
                  ),
                  SizedBox(height: 16),
                  Text('لا توجد إشعارات'),
                ],
              ),
            ),
          for (final item in _items)
            Card(
              child: ListTile(
                leading: Icon(
                  item['isRead'] == true
                      ? Icons.notifications_none
                      : Icons.notifications,
                  color: AppColors.primary,
                ),
                title: Text(item['title']?.toString() ?? ''),
                onTap: _hasReportId(item)
                    ? () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => ReportDetailsScreen(
                            report: {'id': item['reportId']},
                            loadDetails: widget.organizationMode ? const OrganizationReportRepository().details : null,
                            loadHistory: widget.organizationMode ? const OrganizationReportRepository().history : null,
                          ),
                        ),
                      )
                    : null,
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['message']?.toString() ?? ''),
                    Text(item['createdAt']?.toString() ?? ''),
                  ],
                ),
              ),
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
