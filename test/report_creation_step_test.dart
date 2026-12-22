import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fix_my_city_application/features/report_creation/data/models/report_draft.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/screens/problem_description_screen.dart';

void main() {
  testWidgets('description survives disposing and recreating the step', (tester) async {
    final draft = ReportDraft();
    int nextCalls = 0;

    Widget page() => MaterialApp(
      home: ProblemDescriptionScreen(
        draft: draft,
        onBack: () {},
        onNext: () => nextCalls++,
      ),
    );

    await tester.pumpWidget(page());
    await tester.enterText(find.byType(TextField), 'Detailed report');
    expect(draft.description, 'Detailed report');

    // PageView may dispose the off-screen widget; the parent still owns the draft.
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pumpWidget(page());
    expect(find.text('Detailed report'), findsOneWidget);

    // التصميم الجديد قابل للتمرير؛ يجب التمرير حتى يظهر الزر فعلياً.
    await tester.scrollUntilVisible(
      find.text('متابعة'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة'));
    expect(nextCalls, 1);
  });
}
