import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'fake_app.dart';

void main() {
  group('UAT — Profile feature', () {
    testWidgets('US-14: Profile shows user name', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: FakeApp(initialMaterials: defaultMaterials, userName: 'Alice'),
      ));
      await tester.tap(find.byIcon(Icons.person));
      await tester.pump();
      expect(find.text('Alice'), findsOneWidget);
    });

    testWidgets('US-15: Profile shows current credit balance', (tester) async {
      await tester.pumpWidget(boot(credits: 17));
      await tester.tap(find.byIcon(Icons.person));
      await tester.pump();
      expect(find.text('17'), findsOneWidget);
    });
  });
}