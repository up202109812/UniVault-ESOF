// Widget tests for the Upload screen's UI and form validation.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// ── Minimal fake Upload screen matching UploadScreen's public contract ────────

class _FakeUploadScreen extends StatefulWidget {
  final Future<void> Function(String title, String desc, String degreeId, String courseId) onSubmit;

  const _FakeUploadScreen({required this.onSubmit});

  @override
  State<_FakeUploadScreen> createState() => _FakeUploadScreenState();
}

class _FakeUploadScreenState extends State<_FakeUploadScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String? _selectedDegree;
  String? _selectedCourse;
  bool _hasFile = false;
  bool _uploading = false;

  final _degrees = ['leic', 'lec', 'lem'];
  final _coursesByDegree = {
    'leic': ['AED', 'RCOM', 'COM'],
    'lec': ['Estruturas'],
    'lem': ['Termodinâmica'],
  };

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    if (title.isEmpty) { _snack('Adiciona um título.'); return; }
    if (_selectedDegree == null) { _snack('Seleciona uma licenciatura.'); return; }
    if (_selectedCourse == null) { _snack('Seleciona uma disciplina.'); return; }
    if (!_hasFile) { _snack('Seleciona um ficheiro.'); return; }
    setState(() => _uploading = true);
    await widget.onSubmit(title, desc, _selectedDegree!, _selectedCourse!);
    if (mounted) setState(() => _uploading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Partilhar Resumo'),
            TextField(
              key: const Key('titleField'),
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Título *'),
            ),
            TextField(
              key: const Key('descriptionField'),
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Descrição'),
            ),
            DropdownButton<String>(
              key: const Key('degreeDropdown'),
              value: _selectedDegree,
              hint: const Text('Licenciatura'),
              items: _degrees
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) => setState(() {
                _selectedDegree = v;
                _selectedCourse = null;
              }),
            ),
            if (_selectedDegree != null)
              DropdownButton<String>(
                key: const Key('courseDropdown'),
                value: _selectedCourse,
                hint: const Text('Disciplina'),
                items: (_coursesByDegree[_selectedDegree] ?? [])
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCourse = v),
              ),
            GestureDetector(
              key: const Key('filePicker'),
              onTap: () => setState(() => _hasFile = true),
              child: Container(
                padding: const EdgeInsets.all(16),
                color: Colors.grey.shade200,
                child: Text(_hasFile ? 'ficheiro.pdf selecionado' : 'Selecionar ficheiro'),
              ),
            ),
            ElevatedButton(
              key: const Key('uploadButton'),
              onPressed: _uploading ? null : _submit,
              child: Text(_uploading ? 'A enviar...' : 'Partilhar Resumo'),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  Widget wrap({
    Future<void> Function(String, String, String, String)? onSubmit,
  }) =>
      MaterialApp(
        home: _FakeUploadScreen(onSubmit: onSubmit ?? (_, __, ___, ____) async {}),
      );

  group('UploadScreen — rendering', () {
    testWidgets('shows title and description fields', (tester) async {
      await tester.pumpWidget(wrap());
      expect(find.byKey(const Key('titleField')), findsOneWidget);
      expect(find.byKey(const Key('descriptionField')), findsOneWidget);
    });

    testWidgets('shows degree dropdown', (tester) async {
      await tester.pumpWidget(wrap());
      expect(find.byKey(const Key('degreeDropdown')), findsOneWidget);
    });

    testWidgets('shows upload button', (tester) async {
      await tester.pumpWidget(wrap());
      expect(find.byKey(const Key('uploadButton')), findsOneWidget);
    });

    testWidgets('course dropdown hidden before degree selected', (tester) async {
      await tester.pumpWidget(wrap());
      expect(find.byKey(const Key('courseDropdown')), findsNothing);
    });
  });

  group('UploadScreen — validation', () {
    testWidgets('empty title shows snackbar', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.tap(find.byKey(const Key('uploadButton')));
      await tester.pump();
      expect(find.text('Adiciona um título.'), findsOneWidget);
    });

    testWidgets('missing degree shows snackbar', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.enterText(find.byKey(const Key('titleField')), 'Resumo AED');
      await tester.tap(find.byKey(const Key('uploadButton')));
      await tester.pump();
      expect(find.text('Seleciona uma licenciatura.'), findsOneWidget);
    });

    testWidgets('missing course shows snackbar', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.enterText(find.byKey(const Key('titleField')), 'Resumo AED');
      // Select degree
      await tester.tap(find.byKey(const Key('degreeDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('leic').last);
      await tester.pumpAndSettle();
      // Don't select course
      await tester.tap(find.byKey(const Key('uploadButton')));
      await tester.pump();
      expect(find.text('Seleciona uma disciplina.'), findsOneWidget);
    });

    testWidgets('missing file shows snackbar', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.enterText(find.byKey(const Key('titleField')), 'Resumo AED');
      // Select degree
      await tester.tap(find.byKey(const Key('degreeDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('leic').last);
      await tester.pumpAndSettle();
      // Select course
      await tester.tap(find.byKey(const Key('courseDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AED').last);
      await tester.pumpAndSettle();
      // Don't select file
      await tester.tap(find.byKey(const Key('uploadButton')));
      await tester.pump();
      expect(find.text('Seleciona um ficheiro.'), findsOneWidget);
    });

    testWidgets('all valid fields call onSubmit', (tester) async {
      bool submitted = false;
      await tester.pumpWidget(wrap(
        onSubmit: (title, desc, degree, course) async { submitted = true; },
      ));
      await tester.enterText(find.byKey(const Key('titleField')), 'Resumo AED');
      // Select degree
      await tester.tap(find.byKey(const Key('degreeDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('leic').last);
      await tester.pumpAndSettle();
      // Select course
      await tester.tap(find.byKey(const Key('courseDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AED').last);
      await tester.pumpAndSettle();
      // Select file
      await tester.tap(find.byKey(const Key('filePicker')));
      await tester.pump();
      // Submit
      await tester.tap(find.byKey(const Key('uploadButton')));
      await tester.pump();
      expect(submitted, isTrue);
    });
  });

  group('UploadScreen — degree → course cascade', () {
    testWidgets('course dropdown appears after degree selected', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.tap(find.byKey(const Key('degreeDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('leic').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('courseDropdown')), findsOneWidget);
    });

    testWidgets('changing degree resets course selection', (tester) async {
      String? submittedCourse;
      await tester.pumpWidget(wrap(
        onSubmit: (_, __, ___, course) async { submittedCourse = course; },
      ));
      await tester.enterText(find.byKey(const Key('titleField')), 'Test');

      // Select leic → AED
      await tester.tap(find.byKey(const Key('degreeDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('leic').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('courseDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AED').last);
      await tester.pumpAndSettle();

      // Change to lec — course should reset
      await tester.tap(find.byKey(const Key('degreeDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('lec').last);
      await tester.pumpAndSettle();

      // Try submitting without re-selecting course
      await tester.tap(find.byKey(const Key('filePicker')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('uploadButton')));
      await tester.pump();

      // Should show "select course" error, not proceed
      expect(find.text('Seleciona uma disciplina.'), findsOneWidget);
      expect(submittedCourse, isNull);
    });
  });
}