// طبقة البيانات ضمن الإشعارات؛ تحويل واسترجاع بيانات الميزة.
import 'package:fix_my_city_application/core/network/api_client.dart';

/// مسؤول عن الاتصال بالخادم فقط. الشاشة هي التي تعرض القائمة وحالة التحميل.
class NotificationsRepository {
  const NotificationsRepository();

  Future<List<Map<String, dynamic>>> getNotifications({
    required int page,
    required int size,
  }) async {
    final response = await ApiClient.instance.get(
      '/api/Notifications/list',
      query: {
        'pageNumber': '$page',
        'pageSize': '$size',
      },
    );

    final data = response['data'];
    if (data is! List) {
      throw const ApiException('استجابة غير صالحة من الخادم.');
    }
    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }
}
