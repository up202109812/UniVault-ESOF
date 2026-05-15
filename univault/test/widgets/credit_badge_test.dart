import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:univault/widgets/credit_badge.dart';

// CreditBadge widget

void main() {
  Widget wrap(Widget w) => MaterialApp(home: Scaffold(body: w));

  group('CreditBadge widget', () {
    testWidgets('displays the correct credit number', (tester) async {
      await tester.pumpWidget(wrap(const CreditBadge(credits: 42)));
      expect(find.text('42'), findsOneWidget);
    });

    testWidgets('displays zero credits', (tester) async {
      await tester.pumpWidget(wrap(const CreditBadge(credits: 0)));
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('shows coin icon', (tester) async {
      await tester.pumpWidget(wrap(const CreditBadge(credits: 10)));
      expect(find.byIcon(Icons.monetization_on), findsOneWidget);
    });

    testWidgets('uses custom background color when provided', (tester) async {
      await tester.pumpWidget(wrap(
        const CreditBadge(credits: 5, backgroundColor: Colors.green),
      ));
      // Find the container and verify it has the custom color
      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color, Colors.green);
    });

    testWidgets('updates display when credits change', (tester) async {
      await tester.pumpWidget(wrap(const CreditBadge(credits: 5)));
      expect(find.text('5'), findsOneWidget);

      await tester.pumpWidget(wrap(const CreditBadge(credits: 15)));
      expect(find.text('15'), findsOneWidget);
      expect(find.text('5'), findsNothing);
    });
  });
}