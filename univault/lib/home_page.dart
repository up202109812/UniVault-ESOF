import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// UniVault – Main shell
//
// Structure:
//   • MainShell        – persistent bottom nav (4 tabs)
//   • ExplorePage      – search bar + filter chips + content cards  ← main tab
//   • UnlockedPage     – content the user has already purchased
//   • UploadPage       – let students upload their own notes
//   • ProfilePage      – user info passed from login
//
// Data model:
//   • NoteItem is a plain Dart class. Replace the `_demoNotes` list with a
//     real repository (Firestore, REST API, local SQLite, …) when ready.
// ─────────────────────────────────────────────────────────────────────────────

// ── Data model ───────────────────────────────────────────────────────────────

enum NoteCategory { all, math, programming, physics, economics, other }

extension NoteCategoryLabel on NoteCategory {
  String get label => switch (this) {
    NoteCategory.all => 'Tudo',
    NoteCategory.math => 'Matemática',
    NoteCategory.programming => 'Programação',
    NoteCategory.physics => 'Física',
    NoteCategory.economics => 'Economia',
    NoteCategory.other => 'Outro',
  };
}

class NoteItem {
  final String id;
  final String title;
  final String author;
  final NoteCategory category;
  final int price; // in credits
  final String preview;
  final String fullContent;
  bool unlocked;

  NoteItem({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.price,
    required this.preview,
    required this.fullContent,
    this.unlocked = false,
  });
}

// ── Demo data (replace with real data source) ────────────────────────────────

final List<NoteItem> _demoNotes = [
  NoteItem(
    id: '1',
    title: 'Álgebra Linear – Matrizes e Determinantes',
    author: 'Ana Silva',
    category: NoteCategory.math,
    price: 5,
    preview: 'Resumo completo sobre operações com matrizes...',
    fullContent:
    'Conteúdo completo: matrizes, determinantes, sistemas lineares, decomposição LU...',
  ),
  NoteItem(
    id: '2',
    title: 'Programação – Estruturas de Dados',
    author: 'João Costa',
    category: NoteCategory.programming,
    price: 8,
    preview: 'Arrays, linked lists, stacks, queues...',
    fullContent:
    'Conteúdo completo: arrays, listas ligadas, árvores, grafos, algoritmos de ordenação...',
  ),
  NoteItem(
    id: '3',
    title: 'Física – Mecânica Clássica',
    author: 'Maria Ferreira',
    category: NoteCategory.physics,
    price: 6,
    preview: 'Leis de Newton, energia, momento...',
    fullContent:
    'Conteúdo completo: cinemática, dinâmica, trabalho e energia, colisões...',
  ),
  NoteItem(
    id: '4',
    title: 'Economia – Microeconomia Básica',
    author: 'Pedro Oliveira',
    category: NoteCategory.economics,
    price: 4,
    preview: 'Oferta, procura, equilíbrio de mercado...',
    fullContent: 'Conteúdo completo: elasticidade, teoria do consumidor, produção, custos...',
  ),
  NoteItem(
    id: '5',
    title: 'Cálculo – Integrais',
    author: 'Sofia Mendes',
    category: NoteCategory.math,
    price: 7,
    preview: 'Integrais definidos e indefinidos...',
    fullContent:
    'Conteúdo completo: regras de integração, integração por partes, integrais impróprios...',
  ),
];

// ── App state (lift this into a proper provider / riverpod / bloc later) ─────

class AppState extends ChangeNotifier {
  int credits = 20;
  final List<NoteItem> notes = _demoNotes;

  List<NoteItem> get unlockedNotes => notes.where((n) => n.unlocked).toList();

  void unlock(NoteItem note) {
    if (credits >= note.price && !note.unlocked) {
      credits -= note.price;
      note.unlocked = true;
      notifyListeners();
    }
  }
}

// ── Main shell ────────────────────────────────────────────────────────────────

class MainShell extends StatefulWidget {
  final String username;

  const MainShell({super.key, required this.username});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  final AppState _appState = AppState();

  @override
  Widget build(BuildContext context) {
    final pages = [
      ExplorePage(appState: _appState),
      UnlockedPage(appState: _appState),
      UploadPage(),
      ProfilePage(username: widget.username, appState: _appState),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: pages[_currentIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.lock_open_outlined),
            selectedIcon: Icon(Icons.lock_open),
            label: 'Desbloqueados',
          ),
          NavigationDestination(
            icon: Icon(Icons.upload_file_outlined),
            selectedIcon: Icon(Icons.upload_file),
            label: 'Upload',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

// ── Explore page (search + filter + cards) ────────────────────────────────────

class ExplorePage extends StatefulWidget {
  final AppState appState;
  const ExplorePage({super.key, required this.appState});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _searchController = TextEditingController();
  NoteCategory _selectedCategory = NoteCategory.all;
  String _query = '';

  List<NoteItem> get _filtered {
    return widget.appState.notes.where((note) {
      final matchesQuery = _query.isEmpty ||
          note.title.toLowerCase().contains(_query.toLowerCase()) ||
          note.author.toLowerCase().contains(_query.toLowerCase());
      final matchesCategory =
          _selectedCategory == NoteCategory.all || note.category == _selectedCategory;
      return matchesQuery && matchesCategory;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UniVault'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              avatar: const Icon(Icons.monetization_on, size: 16),
              label: Text('${widget.appState.credits} créditos'),
              backgroundColor:
              Theme.of(context).colorScheme.primaryContainer,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Pesquisar resumos, disciplinas...',
              leading: const Icon(Icons.search),
              trailing: [
                if (_query.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  ),
              ],
              onChanged: (v) => setState(() => _query = v),
            ),
          ),

          // ── Category filter chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: NoteCategory.values.map((cat) {
                final selected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(cat.label),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 8),

          // ── Results
          Expanded(
            child: _filtered.isEmpty
                ? const Center(child: Text('Nenhum resultado encontrado.'))
                : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final note = _filtered[i];
                return _NoteCard(
                  note: note,
                  appState: widget.appState,
                  onStateChanged: () => setState(() {}),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Note card widget ──────────────────────────────────────────────────────────

class _NoteCard extends StatelessWidget {
  final NoteItem note;
  final AppState appState;
  final VoidCallback onStateChanged;

  const _NoteCard({
    required this.note,
    required this.appState,
    required this.onStateChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NoteDetailPage(note: note, appState: appState),
            ),
          );
          onStateChanged();
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Category badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      note.category.label,
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (note.unlocked)
                    const Icon(Icons.lock_open, size: 16, color: Colors.green),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                note.title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'por ${note.author}',
                style: TextStyle(fontSize: 13, color: colorScheme.outline),
              ),
              const SizedBox(height: 8),
              Text(
                note.preview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.monetization_on, size: 16, color: colorScheme.primary),
                  const SizedBox(width: 4),
                  Text(
                    note.unlocked ? 'Desbloqueado' : '${note.price} créditos',
                    style: TextStyle(
                      color: note.unlocked ? Colors.green : colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  FilledButton.tonal(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              NoteDetailPage(note: note, appState: appState),
                        ),
                      );
                      onStateChanged();
                    },
                    child: const Text('Ver'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Note detail page ──────────────────────────────────────────────────────────

class NoteDetailPage extends StatefulWidget {
  final NoteItem note;
  final AppState appState;

  const NoteDetailPage({super.key, required this.note, required this.appState});

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends State<NoteDetailPage> {
  void _tryUnlock() {
    if (widget.appState.credits < widget.note.price) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Créditos insuficientes.')),
      );
      return;
    }
    widget.appState.unlock(widget.note);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    return Scaffold(
      appBar: AppBar(title: Text(note.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Autor: ${note.author}',
                style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text('Categoria: ${note.category.label}'),
            const SizedBox(height: 4),
            Text('Preço: ${note.price} créditos'),
            const Divider(height: 32),
            const Text('Pré-visualização:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(note.preview),
            const SizedBox(height: 24),
            if (!note.unlocked)
              Center(
                child: FilledButton.icon(
                  key: const Key('unlockButton'),
                  onPressed: _tryUnlock,
                  icon: const Icon(Icons.lock_open),
                  label: Text('Desbloquear por ${note.price} créditos'),
                ),
              ),
            if (note.unlocked) ...[
              const Text('Conteúdo completo:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(note.fullContent, key: const Key('fullContentText')),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Unlocked page ─────────────────────────────────────────────────────────────

class UnlockedPage extends StatelessWidget {
  final AppState appState;
  const UnlockedPage({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final unlocked = appState.unlockedNotes;
    return Scaffold(
      appBar: AppBar(title: Text('Desbloqueados')),
      body: unlocked.isEmpty
          ? const Center(
        child: Text('Ainda não desbloqueaste nenhum resumo.'),
      )
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: unlocked.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final note = unlocked[i];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.description),
              title: Text(note.title),
              subtitle: Text(note.author),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      NoteDetailPage(note: note, appState: appState),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Upload page (placeholder) ─────────────────────────────────────────────────

class UploadPage extends StatelessWidget {
  const UploadPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Fazer Upload')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.upload_file, size: 72, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Upload de resumos — em breve!'),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: null, // TODO: implement file picker + upload
              icon: const Icon(Icons.add),
              label: const Text('Selecionar ficheiro'),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Profile page ──────────────────────────────────────────────────────────────

class ProfilePage extends StatelessWidget {
  final String username;
  final AppState appState;

  const ProfilePage({super.key, required this.username, required this.appState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Perfil')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              username.isNotEmpty ? username[0].toUpperCase() : '?',
              style: const TextStyle(fontSize: 40),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              username,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              '${appState.credits} créditos disponíveis',
              style: const TextStyle(fontSize: 16),
            ),
          ),
          const Divider(height: 48),
          ListTile(
            leading: const Icon(Icons.lock_open),
            title: const Text('Resumos desbloqueados'),
            trailing: Text('${appState.unlockedNotes.length}'),
          ),
          ListTile(
            leading: const Icon(Icons.school),
            title: const Text('Universidade'),
            trailing: const Text('UP – via Sigarra'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Sair', style: TextStyle(color: Colors.red)),
            onTap: () =>
                Navigator.pushReplacementNamed(context, '/'),
          ),
        ],
      ),
    );
  }
}