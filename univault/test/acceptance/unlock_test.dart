import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'fake_app.dart';

void main() {
  group('UAT — Unlock content feature', () {
    testWidgets(
        'US-6: User unlocks a material and it disappears from marketplace',
            (tester) async {
          await tester.pumpWidget(boot(credits: 10));
          expect(find.byKey(const Key('card_m1')), findsOneWidget);
          await tester.tap(find.byKey(const Key('card_m1')));
          await tester.pump();
          expect(find.byKey(const Key('card_m1')), findsNothing);
        });

    testWidgets('US-7: Unlocked material appears in profile', (tester) async {
      await tester.pumpWidget(boot(credits: 10));
      await tester.tap(find.byKey(const Key('card_m1')));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.person));
      await tester.pump();
      expect(find.byKey(const Key('myUnlocked_m1')), findsOneWidget);
    });

    testWidgets('US-8: Credits are deducted after unlock', (tester) async {
      await tester.pumpWidget(boot(credits: 10));
      await tester.tap(find.byKey(const Key('card_m1')));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.person));
      await tester.pump();
      expect(find.text('9'), findsOneWidget);
    });

    testWidgets('US-9: User with insufficient credits cannot unlock',
            (tester) async {
          await tester.pumpWidget(boot(credits: 0));
          await tester.tap(find.byKey(const Key('card_m1')));
          await tester.pump();
          expect(find.text('Créditos insuficientes!'), findsOneWidget);
          expect(find.byKey(const Key('card_m1')), findsOneWidget);
        });
  });
}