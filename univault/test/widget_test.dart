import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:univault/main.dart'; // adjust to your package name

void main() {

  testWidgets('App shows initial credits of 20', (WidgetTester tester) async {
    await tester.pumpWidget(const UniVaultApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('creditsText')), findsOneWidget);
    expect(find.text('Credits: 20'), findsOneWidget);
  });

  testWidgets('Search field and button exist', (WidgetTester tester) async {
    await tester.pumpWidget(const UniVaultApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('searchField')), findsOneWidget);
    expect(find.byKey(const Key('searchButton')), findsOneWidget);
  });

  testWidgets('Searching "arrays" shows the note result', (WidgetTester tester) async {
    await tester.pumpWidget(const UniVaultApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('searchField')), 'arrays');
    await tester.tap(find.byKey(const Key('searchButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('noteResult')), findsOneWidget);
    expect(find.text('Programação - Arrays'), findsOneWidget);
  });

  testWidgets('Searching unknown keyword shows no result', (WidgetTester tester) async {
    await tester.pumpWidget(const UniVaultApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('searchField')), 'calculus');
    await tester.tap(find.byKey(const Key('searchButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('noteResult')), findsNothing);
  });

  testWidgets('History is empty initially', (WidgetTester tester) async {
    await tester.pumpWidget(const UniVaultApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('emptyHistory')), findsOneWidget);
  });

  testWidgets('Unlocking a note deducts credits', (WidgetTester tester) async {
    await tester.pumpWidget(const UniVaultApp());
    await tester.pumpAndSettle();

    // Search for the note
    await tester.enterText(find.byKey(const Key('searchField')), 'arrays');
    await tester.tap(find.byKey(const Key('searchButton')));
    await tester.pumpAndSettle();

    // Open the note
    await tester.tap(find.byKey(const Key('openNoteButton')));
    await tester.pumpAndSettle();

    // Unlock it
    await tester.tap(find.byKey(const Key('unlockButton')));
    await tester.pumpAndSettle();

    // Go back
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();

    // Credits should now be 15 (20 - 5)
    expect(find.text('Credits: 15'), findsOneWidget);
  });
}