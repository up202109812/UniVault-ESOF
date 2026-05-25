import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'fake_app.dart';

void main() {
  group('UAT — Log Out feature', () {
    testWidgets('US-16: Tapping logout returns user to login screen',
            (tester) async {
          await tester.pumpWidget(boot());
          await tester.tap(find.byIcon(Icons.person));
          await tester.pump();
          await tester.tap(find.byKey(const Key('logoutButton')));
          await tester.pump();
          expect(find.byKey(const Key('loginTitle')), findsOneWidget);
        });
  });
}