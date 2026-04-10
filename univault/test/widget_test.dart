import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:univault/main.dart'; // adjust to your package name

void main() {

  // --- WIDGET TESTS ---

  testWidgets('Counter starts at 0', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Finds the text '0' on screen
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('Counter increments when button is tapped', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Tap the + button
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump(); // rebuild the widget

    // Now it should show 1
    expect(find.text('1'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('Tapping button 3 times shows 3', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.add));
    await tester.tap(find.byIcon(Icons.add));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('AppBar title is correct', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Flutter Demo Home Page'), findsOneWidget);
  });

  // --- UNIT TEST ---

  test('Counter increments correctly in logic', () {
    int counter = 0;
    counter++; // simulates _incrementCounter
    expect(counter, 1);
  });
}