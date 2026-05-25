import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'fake_app.dart';

void main() {
  group('UAT — Bottom navigation', () {
    testWidgets('US-17: User can navigate between all three tabs',
            (tester) async {
          await tester.pumpWidget(boot());
          expect(find.byKey(const Key('searchField')), findsOneWidget);
          await tester.tap(find.byIcon(Icons.upload_file));
          await tester.pump();
          expect(find.text('Partilhar Resumo'), findsOneWidget);
          await tester.tap(find.byIcon(Icons.person));
          await tester.pump();
          expect(find.byKey(const Key('creditsDisplay')), findsOneWidget);
          await tester.tap(find.byIcon(Icons.store));
          await tester.pump();
          expect(find.byKey(const Key('searchField')), findsOneWidget);
        });
  });
}