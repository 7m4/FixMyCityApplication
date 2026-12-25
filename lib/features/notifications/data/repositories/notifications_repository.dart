// بيانات إشعارات محلية للعرض دون الاتصال بالخادم.
import 'package:fix_my_city_application/core/testing/test_data_loader.dart';

class NotificationsRepository {
  const NotificationsRepository();

  Future<List<Map<String, dynamic>>> getNotifications({
    required int page,
    required int size,
  }) async {
    final items = await TestDataLoader.loadList('notifications.json');
    final normalized = items.map((item) => {
      ...item,
      'createdAt': item['createdAt'] ?? item['date'] ?? '',
    }).toList();
    final start = (page - 1) * size;
    if (start >= normalized.length) return [];
    return normalized.skip(start).take(size).toList();
  }
}
