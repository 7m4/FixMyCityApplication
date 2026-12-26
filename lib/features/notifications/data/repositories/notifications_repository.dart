// Repository الإشعارات: جميع العمليات هنا مرتبطة بمسارات موجودة في Backend.
import 'package:fix_my_city_application/core/network/api_client.dart';

class NotificationsRepository {
  const NotificationsRepository();

  Future<List<Map<String, dynamic>>> getNotifications({
    required int page,
    required int size,
  }) async {
    final response = await ApiClient.instance.get(
      '/api/Notifications/list',
      query: {'pageNumber': '$page', 'pageSize': '$size'},
    );

    final data = response['data'];
    if (data is! List || data.any((item) => item is! Map)) {
      throw const ApiException('استجابة غير صالحة من الخادم.');
    }
    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<void> markAsRead(int notificationId) async {
    await ApiClient.instance.patch('/api/Notifications/$notificationId/read');
  }

  Future<void> markAllAsRead() async {
    await ApiClient.instance.patch('/api/Notifications/read-all');
  }
}
