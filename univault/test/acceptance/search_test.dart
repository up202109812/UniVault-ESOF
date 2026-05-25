import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'fake_app.dart';

void main() {
  group('UAT — Search feature', () {
    testWidgets('US-1: User searches by keyword and sees relevant results',
            (tester) async {
          await tester.pumpWidget(boot());
          await tester.enterText(find.byKey(const Key('searchField')), 'AED');
          await tester.pump();
          expect(find.text('Resumo AED'), findsOneWidget);
          expect(find.text('Resumo RCOM'), findsNothing);
        });

    testWidgets('US-2: User searches unknown keyword and sees empty state',
            (tester) async {
          await tester.pumpWidget(boot());
          await tester.enterText(find.byKey(const Key('searchField')), 'xyzzy');
          await tester.pump();
          expect(find.byKey(const Key('emptyResults')), findsOneWidget);
        });

    testWidgets('US-3: Clearing search restores all results', (tester) async {
      await tester.pumpWidget(boot());
      await tester.enterText(find.byKey(const Key('searchField')), 'AED');
      await tester.pump();
      await tester.enterText(find.byKey(const Key('searchField')), '');
      await tester.pump();
      expect(find.text('Resumo AED'), findsOneWidget);
      expect(find.text('Resumo RCOM'), findsOneWidget);
    });
  });
}