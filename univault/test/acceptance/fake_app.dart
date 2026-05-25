import 'package:flutter/material.dart';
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

final defaultMaterials = [
  _m('m1', 'Resumo AED', subject: 'AED', courseId: 'leic'),
  _m('m2', 'Resumo RCOM', subject: 'RCOM', courseId: 'leic'),
  _m('m3', 'Hidráulica', subject: 'Hidráulica', courseId: 'lec'),
];

class FakeApp extends StatefulWidget {
  final List<StudyMaterial> initialMaterials;
  final int initialCredits;
  final String userId;
  final String userName;

  const FakeApp({
    super.key,
    required this.initialMaterials,
    this.initialCredits = 5,
    this.userId = 'user_001',
    this.userName = 'Alice',
  });

  @override
  State<FakeApp> createState() => _FakeAppState();
}

class _FakeAppState extends State<FakeApp> {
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
          Column(
            children: [
              TextField(
                key: const Key('searchField'),
                onChanged: (v) => setState(() => _search = v),
                decoration: const InputDecoration(hintText: 'Procurar resumos...'),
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
                    _credits += 1;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Resumo submetido com sucesso!')),
                  );
                },
                child: const Text('Partilhar'),
              ),
            ],
          ),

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
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Marketplace'),
          BottomNavigationBarItem(icon: Icon(Icons.upload_file), label: 'Partilhar'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

Widget boot({
  List<StudyMaterial>? mats,
  int credits = 10,
  String userId = 'user_001',
  String userName = 'Alice',
}) {
  return MaterialApp(
    home: FakeApp(
      initialMaterials: mats ?? defaultMaterials,
      initialCredits: credits,
      userId: userId,
      userName: userName,
    ),
  );
}