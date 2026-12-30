// Repository الإشعارات المشترك بين أجزاء التطبيق.
import 'package:fix_my_city_application/core/network/api_client.dart';
import 'package:fix_my_city_application/core/network/api_exception.dart';

class NotificationsRepository {
  const NotificationsRepository();

  Future<List<Map<String, dynamic>>> getNotifications({
    required int page,
    required int size,
  }) async {
    final response = await ApiClient.instance.dio.get(
      '/api/Notifications/list',
      queryParameters: {'pageNumber': page, 'pageSize': size},
    );

    final body = response.data;
    final data = body is Map ? body['data'] : null;
    if (data is! List || data.any((item) => item is! Map)) {
      throw const ApiException('استجابة غير صالحة من الخادم.');
    }

    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<void> markAsRead(int notificationId) async {
    await ApiClient.instance.dio.patch(
      '/api/Notifications/$notificationId/read',
    );
  }

  Future<void> markAllAsRead() async {
    await ApiClient.instance.dio.patch('/api/Notifications/read-all');
  }
}
