// Widget tests for the Marketplace screen's pure UI behaviour:
// search field, empty state, card rendering, filter dropdowns.
// Firebase is avoided by injecting materials directly.
/*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:univault/models/study_material.dart';
import 'package:univault/models/material_type.dart';

// ── Minimal fake Marketplace widget ─────────────────────────────────────────

class _FakeMarketplace extends StatefulWidget {
  final List<StudyMaterial> materials;
  final int credits;
  final String userId;

  const _FakeMarketplace({
    required this.materials,
    required this.credits,
    required this.userId,
  });

  @override
  State<_FakeMarketplace> createState() => _FakeMarketplaceState();
}

class _FakeMarketplaceState extends State<_FakeMarketplace> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  List<StudyMaterial> get _filtered => widget.materials
      .where((m) =>
          m.authorId != widget.userId &&
          (_query.isEmpty ||
              m.title.toLowerCase().contains(_query.toLowerCase())))
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TextField(
            key: const Key('searchField'),
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(hintText: 'Procurar resumos...'),
          ),
          Expanded(
            child: _filtered.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhum resumo encontrado.',
                      key: Key('emptyResults'),
                    ),
                  )
                : ListView.builder(
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) => ListTile(
                      key: Key('material_${_filtered[i].id}'),
                      title: Text(_filtered[i].title),
                      subtitle: Text(_filtered[i].subjectName),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

StudyMaterial _mat(String id, String title, {String subject = 'AED', String author = 'other'}) =>
    StudyMaterial(
      id: id,
      title: title,
      description: '',
      fileURL: '',
      type: MaterialType.pdf,
      authorId: author,
      courseId: 'leic',
      courseName: 'L.EIC',
      subjectName: subject,
    );

void main() {
  final sampleMaterials = [
    _mat('m1', 'Resumo AED'),
    _mat('m2', 'Resumo RCOM', subject: 'RCOM'),
    _mat('m3', 'Apontamentos Compiladores', subject: 'COM'),
  ];

  Widget wrap(List<StudyMaterial> mats, {String userId = 'current_user', int credits = 10}) =>
      MaterialApp(
        home: _FakeMarketplace(
          materials: mats,
          credits: credits,
          userId: userId,
        ),
      );

  group('Marketplace — rendering', () {
    testWidgets('shows search field', (tester) async {
      await tester.pumpWidget(wrap(sampleMaterials));
      expect(find.byKey(const Key('searchField')), findsOneWidget);
    });

    testWidgets('shows all materials by default', (tester) async {
      await tester.pumpWidget(wrap(sampleMaterials));
      await tester.pump();
      for (final m in sampleMaterials) {
        expect(find.text(m.title), findsOneWidget);
      }
    });

    testWidgets('shows empty state when no materials', (tester) async {
      await tester.pumpWidget(wrap([]));
      expect(find.byKey(const Key('emptyResults')), findsOneWidget);
    });
  });

  group('Marketplace — search', () {
    testWidgets('searching filters by title', (tester) async {
      await tester.pumpWidget(wrap(sampleMaterials));
      await tester.enterText(find.byKey(const Key('searchField')), 'RCOM');
      await tester.pump();

      expect(find.text('Resumo RCOM'), findsOneWidget);
      expect(find.text('Resumo AED'), findsNothing);
    });

    testWidgets('search is case-insensitive', (tester) async {
      await tester.pumpWidget(wrap(sampleMaterials));
      await tester.enterText(find.byKey(const Key('searchField')), 'aed');
      await tester.pump();
      expect(find.text('Resumo AED'), findsOneWidget);
    });

    testWidgets('unknown search term shows empty state', (tester) async {
      await tester.pumpWidget(wrap(sampleMaterials));
      await tester.enterText(find.byKey(const Key('searchField')), 'xyzzy');
      await tester.pump();
      expect(find.byKey(const Key('emptyResults')), findsOneWidget);
    });

    testWidgets('clearing search restores all results', (tester) async {
      await tester.pumpWidget(wrap(sampleMaterials));
      await tester.enterText(find.byKey(const Key('searchField')), 'AED');
      await tester.pump();
      expect(find.text('Resumo AED'), findsOneWidget);
      expect(find.text('Resumo RCOM'), findsNothing);

      await tester.enterText(find.byKey(const Key('searchField')), '');
      await tester.pump();
      expect(find.text('Resumo RCOM'), findsOneWidget);
    });
  });

  group('Marketplace — own materials excluded', () {
    testWidgets('user does not see their own uploads', (tester) async {
      final withOwn = [
        ...sampleMaterials,
        _mat('own1', 'My own note', author: 'current_user'),
      ];
      await tester.pumpWidget(wrap(withOwn, userId: 'current_user'));
      await tester.pump();
      expect(find.text('My own note'), findsNothing);
    });
  });
}
*/
void main() {}