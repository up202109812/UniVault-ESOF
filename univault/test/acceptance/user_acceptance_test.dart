import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:univault/models/study_material.dart';
import 'package:univault/models/material_type.dart' as mt;

StudyMaterial _m(String id, String title,
        {String subject = 'AED',
        String courseId = 'leic',
        String author = 'other',
        int likeCount = 0,
        List<String> likedBy = const []}) =>
    StudyMaterial(
      id: id,
      title: title,
      description: 'desc',
      fileURL: 'https://example.com/$id.pdf',
      type: mt.MaterialType.pdf,
      authorId: author,
      authorName: author,
      courseId: courseId,
      courseName: 'L.EIC',
      subjectName: subject,
      likeCount: likeCount,
      likedBy: likedBy,
    );

// _FakeApp returns a plain Scaffold (no MaterialApp inside build()).
// MaterialApp is added by the boot() helper so ScaffoldMessenger and
// MaterialLocalizations are always ancestors of every callback context.
class _FakeApp extends StatefulWidget {
  final List<StudyMaterial> initialMaterials;
  final int initialCredits;
  final String userId;
  final String userName;

  const _FakeApp({
    required this.initialMaterials,
    this.initialCredits = 5,
    this.userId = 'user_001',
    this.userName = 'Alice',
  });

  @override
  State<_FakeApp> createState() => _FakeAppState();
}

class _FakeAppState extends State<_FakeApp> {
  late int _credits;
  late List<StudyMaterial> _materials;
  late Set<String> _unlockedIds;
  int _tab = 0;
  String _search = '';
  String? _degreeFilter;
  bool _loggedIn = true;

  @override
  void initState() {
    super.initState();
    _credits = widget.initialCredits;
    _materials = List.from(widget.initialMaterials);
    _unlockedIds = {};
  }

  List<StudyMaterial> get _marketplace => _materials.where((m) {
        if (m.authorId == widget.userId) return false;
        if (_unlockedIds.contains(m.id)) return false;
        if (_search.isNotEmpty &&
            !m.title.toLowerCase().contains(_search.toLowerCase())) return false;
        if (_degreeFilter != null && m.courseId != _degreeFilter) return false;
        return true;
      }).toList();

  List<StudyMaterial> get _myUploads =>
      _materials.where((m) => m.authorId == widget.userId).toList();

  List<StudyMaterial> get _myUnlocked =>
      _materials.where((m) => _unlockedIds.contains(m.id)).toList();

  @override
  Widget build(BuildContext context) {
    if (!_loggedIn) {
      return Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('UniVault', key: Key('loginTitle')),
            ElevatedButton(
              key: const Key('loginButton'),
              onPressed: () => setState(() => _loggedIn = true),
              child: const Text('Login'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          // ── Tab 0: Marketplace ──────────────────────────────────────────
          Column(
            children: [
              TextField(
                key: const Key('searchField'),
                onChanged: (v) => setState(() => _search = v),
                decoration:
                    const InputDecoration(hintText: 'Procurar resumos...'),
              ),
              Row(
                children: [
                  DropdownButton<String>(
                    key: const Key('degreeFilter'),
                    value: _degreeFilter,
                    hint: const Text('Curso'),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('Todos')),
                      DropdownMenuItem(value: 'leic', child: Text('L.EIC')),
                      DropdownMenuItem(value: 'lec', child: Text('L.EC')),
                    ],
                    onChanged: (v) => setState(() => _degreeFilter = v),
                  ),
                ],
              ),
              Expanded(
                child: _marketplace.isEmpty
                    ? const Center(
                        child: Text('Nenhum resumo encontrado.',
                            key: Key('emptyResults')))
                    : ListView.builder(
                        itemCount: _marketplace.length,
                        itemBuilder: (_, i) {
                          final m = _marketplace[i];
                          return GestureDetector(
                            key: Key('card_${m.id}'),
                            onTap: () {
                              if (_credits >= m.unlockCost) {
                                setState(() {
                                  _credits -= m.unlockCost;
                                  _unlockedIds.add(m.id);
                                });
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Créditos insuficientes!')),
                                );
                              }
                            },
                            child: ListTile(title: Text(m.title)),
                          );
                        },
                      ),
              ),
            ],
          ),
          // ── Tab 1: Upload ───────────────────────────────────────────────
          Column(
            children: [
              const Text('Partilhar Resumo'),
              ElevatedButton(
                key: const Key('submitUploadButton'),
                onPressed: () {
                  final newMat = _m(
                      'new_${DateTime.now().millisecondsSinceEpoch}',
                      'Novo Resumo',
                      author: widget.userId);
                  setState(() {
                    _materials.add(newMat);
                    _credits += 5;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Resumo submetido com sucesso!')),
                  );
                },
                child: const Text('Partilhar'),
              ),
            ],
          ),
          // ── Tab 2: Profile ──────────────────────────────────────────────
          SingleChildScrollView(
            child: Column(
              children: [
                Text(widget.userName, key: const Key('profileName')),
                Text('$_credits', key: const Key('creditsDisplay')),
                ElevatedButton(
                  key: const Key('logoutButton'),
                  onPressed: () => setState(() => _loggedIn = false),
                  child: const Text('Terminar sessão'),
                ),
                const Text('Os meus resumos'),
                ..._myUploads.map((m) => ListTile(
                      key: Key('myUpload_${m.id}'),
                      title: Text(m.title),
                    )),
                const Text('Resumos comprados'),
                ..._myUnlocked.map((m) => ListTile(
                      key: Key('myUnlocked_${m.id}'),
                      title: Text(m.title),
                    )),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.store), label: 'Marketplace'),
          BottomNavigationBarItem(
              icon: Icon(Icons.upload_file), label: 'Partilhar'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TESTS
// ─────────────────────────────────────────────────────────────────────────────

void main() {
  final materials = [
    _m('m1', 'Resumo AED', subject: 'AED', courseId: 'leic'),
    _m('m2', 'Resumo RCOM', subject: 'RCOM', courseId: 'leic'),
    _m('m3', 'Hidráulica', subject: 'Hidráulica', courseId: 'lec'),
  ];

  // MaterialApp wraps _FakeApp here so ScaffoldMessenger is always an ancestor.
  Widget boot({
    List<StudyMaterial>? mats,
    int credits = 10,
    String userId = 'user_001',
  }) =>
      MaterialApp(
        home: _FakeApp(
          initialMaterials: mats ?? materials,
          initialCredits: credits,
          userId: userId,
        ),
      );

  // ── UAT-1: Search ──────────────────────────────────────────────────────────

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

  // ── UAT-2: Filter ─────────────────────────────────────────────────────────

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

  // ── UAT-3: Unlock content ─────────────────────────────────────────────────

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
      // 10 - 5 = 5
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('US-9: User with insufficient credits cannot unlock',
        (tester) async {
      await tester.pumpWidget(boot(credits: 3));
      await tester.tap(find.byKey(const Key('card_m1'))); // costs 5
      await tester.pump();
      expect(find.text('Créditos insuficientes!'), findsOneWidget);
      expect(find.byKey(const Key('card_m1')), findsOneWidget);
    });
  });

  // ── UAT-4: Share (Upload) content ─────────────────────────────────────────

  group('UAT — Share content feature', () {
    testWidgets('US-10: Uploading adds 5 credits to user balance',
        (tester) async {
      await tester.pumpWidget(boot(credits: 5));
      await tester.tap(find.byIcon(Icons.upload_file));
      await tester.pump();
      await tester.tap(find.byKey(const Key('submitUploadButton')));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.person));
      await tester.pump();
      expect(find.text('10'), findsOneWidget);
    });

    testWidgets('US-11: Uploaded material appears in "Os meus resumos"',
        (tester) async {
      await tester.pumpWidget(boot());
      await tester.tap(find.byIcon(Icons.upload_file));
      await tester.pump();
      await tester.tap(find.byKey(const Key('submitUploadButton')));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.person));
      await tester.pump();
      expect(
          find.byWidgetPredicate(
              (w) => w is ListTile && w.key.toString().contains('myUpload')),
          findsAtLeastNWidgets(1));
    });

    testWidgets('US-12: Upload success shows snackbar', (tester) async {
      await tester.pumpWidget(boot());
      await tester.tap(find.byIcon(Icons.upload_file));
      await tester.pump();
      await tester.tap(find.byKey(const Key('submitUploadButton')));
      await tester.pump();
      expect(find.text('Resumo submetido com sucesso!'), findsOneWidget);
    });

    testWidgets('US-13: Own uploads do not appear in marketplace',
        (tester) async {
      await tester.pumpWidget(boot(userId: 'user_001'));
      await tester.tap(find.byIcon(Icons.upload_file));
      await tester.pump();
      await tester.tap(find.byKey(const Key('submitUploadButton')));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.store));
      await tester.pump();
      final ownCards = find.byWidgetPredicate(
          (w) => w is ListTile && (w.title as Text).data == 'Novo Resumo');
      expect(ownCards, findsNothing);
    });
  });

  // ── UAT-5: Profile ────────────────────────────────────────────────────────

  group('UAT — Profile feature', () {
    testWidgets('US-14: Profile shows user name', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: _FakeApp(initialMaterials: materials, userName: 'Alice'),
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

  // ── UAT-6: Log Out ────────────────────────────────────────────────────────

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

  // ── UAT-7: Navigation ─────────────────────────────────────────────────────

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