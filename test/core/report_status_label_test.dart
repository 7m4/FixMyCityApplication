import 'package:flutter_test/flutter_test.dart';
import 'package:fix_my_city_application/core/repositories/report_repository.dart';

void main() {
  group('reportStatusLabel', () {
    test('maps supported numeric statuses to Arabic labels', () {
      expect(reportStatusLabel(0), 'بانتظار الموافقة');
      expect(reportStatusLabel(1), 'جديد');
      expect(reportStatusLabel(3), 'قيد التنفيذ');
      expect(reportStatusLabel(4), 'تم الحل');
      expect(reportStatusLabel(5), 'مرفوض');
    });

    test('handles unknown statuses safely', () {
      expect(reportStatusLabel(99), 'غير معروف');
    });
  });
}
