import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'fake_app.dart';

void main() {
  group('UAT — Filter feature', () {
    testWidgets('US-4: User filters by degree and sees only that degree',
            (tester) async {
          await tester.pumpWidget(boot());
          await tester.tap(find.byKey(const Key('degreeFilter')));
          await tester.pumpAndSettle();
          await tester.tap(find.text('L.EC'));
          await tester.pumpAndSettle();
          expect(find.text('Hidráulica'), findsOneWidget);
          expect(find.text('Resumo AED'), findsNothing);
        });

    testWidgets('US-5: User resets degree filter to see all', (tester) async {
      await tester.pumpWidget(boot());
      await tester.tap(find.byKey(const Key('degreeFilter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('L.EC'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('degreeFilter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Todos'));
      await tester.pumpAndSettle();
      expect(find.text('Resumo AED'), findsOneWidget);
      expect(find.text('Hidráulica'), findsOneWidget);
    });
  });
}