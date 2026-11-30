import 'package:flutter_test/flutter_test.dart';
import 'package:fix_my_city_application/features/employee/logic/controllers/report_action_rules.dart';

void main() {
  test('rejection requires a nonblank reason', () {
    expect(ReportActionRules.validStatusReason('مرفوض', '  '), isFalse);
    expect(ReportActionRules.validStatusReason('مرفوض', 'سبب الرفض'), isTrue);
    expect(ReportActionRules.validStatusReason('تم الحل', ''), isTrue);
  });
  test('transfer requires a nonblank reason', () {
    expect(ReportActionRules.validTransferReason(' '), isFalse);
    expect(ReportActionRules.validTransferReason('سبب التحويل'), isTrue);
  });
}
