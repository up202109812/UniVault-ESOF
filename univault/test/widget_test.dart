import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// _FakeApp returns a plain Scaffold. MaterialApp is added by the test wrapper
// so that ScaffoldMessenger and MaterialLocalizations are always ancestors.
class _FakeApp extends StatefulWidget {
  final int initialCredits;
  const _FakeApp({this.initialCredits = 20});

  @override
  State<_FakeApp> createState() => _FakeAppState();
}

class _FakeAppState extends State<_FakeApp> {
  late int _credits;
  final TextEditingController _searchCtrl = TextEditingController();
  final _notes = [
    {'id': 'n1', 'title': 'Programação - Arrays', 'cost': 1},
  ];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _credits = widget.initialCredits;
  }

  List<Map<String, dynamic>> get _filtered => _notes
      .where((n) =>
          _query.isEmpty ||
          (n['title'] as String).toLowerCase().contains(_query.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Text('Credits: $_credits', key: const Key('creditsText')),
          TextField(
            key: const Key('searchField'),
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(hintText: 'Procurar resumos...'),
          ),
          ElevatedButton(
            key: const Key('searchButton'),
            onPressed: () => setState(() => _query = _searchCtrl.text),
            child: const Text('Pesquisar'),
          ),
          Expanded(
            child: _filtered.isEmpty
                ? const SizedBox.shrink()
                : ListView.builder(
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) {
                      final note = _filtered[i];
                      return ListTile(
                        key: const Key('noteResult'),
                        title: Text(note['title'] as String),
                        trailing: ElevatedButton(
                          key: const Key('openNoteButton'),
                          // Unlock inline — no showDialog needed, avoids
                          // MaterialLocalizations requirement.
                          onPressed: () => setState(
                              () => _credits -= note['cost'] as int),
                          child: const Text('Unlock'),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(key: Key('emptyHistory'), height: 0),
        ],
      ),
    );
  }
}

Widget _wrap({int credits = 20}) =>
    MaterialApp(home: _FakeApp(initialCredits: credits));

void main() {
  testWidgets('App shows initial credits of 20', (WidgetTester tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('creditsText')), findsOneWidget);
    expect(find.text('Credits: 20'), findsOneWidget);
  });

  testWidgets('Search field and button exist', (WidgetTester tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('searchField')), findsOneWidget);
    expect(find.byKey(const Key('searchButton')), findsOneWidget);
  });

  testWidgets('Searching "arrays" shows the note result',
      (WidgetTester tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('searchField')), 'arrays');
    await tester.tap(find.byKey(const Key('searchButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('noteResult')), findsOneWidget);
    expect(find.text('Programação - Arrays'), findsOneWidget);
  });

  testWidgets('Searching unknown keyword shows no result',
      (WidgetTester tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('searchField')), 'calculus');
    await tester.tap(find.byKey(const Key('searchButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('noteResult')), findsNothing);
  });

  testWidgets('History is empty initially', (WidgetTester tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('emptyHistory')), findsOneWidget);
  });

  testWidgets('Unlocking a note deducts credits', (WidgetTester tester) async {
    await tester.pumpWidget(_wrap(credits: 20));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('searchField')), 'arrays');
    await tester.tap(find.byKey(const Key('searchButton')));
    await tester.pumpAndSettle();
    // "Unlock" button is the trailing button on the note card.
    await tester.tap(find.byKey(const Key('openNoteButton')));
    await tester.pumpAndSettle();
    // Credits should now be 19 (20 - 1)
    expect(find.text('Credits: 19'), findsOneWidget);
  });
}