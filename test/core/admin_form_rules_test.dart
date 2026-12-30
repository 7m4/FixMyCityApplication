import 'package:flutter_test/flutter_test.dart';
import 'package:fix_my_city_application/features/admin/logic/admin_form_rules.dart';

void main() {
  group('AdminFormRules', () {
    test('requires a non-empty value', () {
      expect(AdminFormRules.requiredField(null), isNotNull);
      expect(AdminFormRules.requiredField('   '), isNotNull);
      expect(AdminFormRules.requiredField('Roads'), isNull);
    });

    test('normalizes issue codes to uppercase', () {
      expect(AdminFormRules.normalizeCode(' road_damage '), 'ROAD_DAMAGE');
    });

    test('rejects invalid and duplicate issue codes', () {
      expect(AdminFormRules.codeError('ROAD DAMAGE', {}), isNotNull);
      expect(AdminFormRules.codeError('ROAD', {'ROAD'}), isNotNull);
      expect(AdminFormRules.codeError('SIDEWALK', {'ROAD'}), isNull);
    });
  });
}
