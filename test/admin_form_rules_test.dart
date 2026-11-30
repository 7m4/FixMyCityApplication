import 'package:flutter_test/flutter_test.dart';
import 'package:fix_my_city_application/features/admin/logic/admin_form_rules.dart';

void main() {
  test('required fields reject blank values', () {
    expect(AdminFormRules.requiredField(null), isNotNull);
    expect(AdminFormRules.requiredField('  '), isNotNull);
    expect(AdminFormRules.requiredField('Roads'), isNull);
  });
  test('codes are normalized and unique', () {
    expect(AdminFormRules.normalizeCode(' road-1 '), 'ROAD-1');
    expect(AdminFormRules.codeError('ROAD-1', {'road-1'}), isNotNull);
    expect(AdminFormRules.codeError('ROAD 1', {}), isNotNull);
    expect(AdminFormRules.codeError('ROAD-2', {'ROAD-1'}), isNull);
  });
}
