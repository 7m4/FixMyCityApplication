import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fix_my_city_application/main.dart';

void main() {
  testWidgets('app configures the server before opening the welcome screen',
      (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    await tester.pumpWidget(const FixMyCityApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Server Configuration'), findsOneWidget);
    expect(find.text('Base URL'), findsOneWidget);
    await tester.tap(find.text('Connect'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('FixMyCity'), findsOneWidget);
    expect(find.text('صوتك خطوة نحو مدينة أفضل'), findsOneWidget);
  });
}
