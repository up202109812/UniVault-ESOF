import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

//Resumo no Marketplace
class Note {
  final String title;
  final String keyword;
  final int price;
  final String preview;
  final String fullContent;
  bool unlocked;

  Note({
    required this.title,
    required this.keyword,
    required this.price,
    required this.preview,
    required this.fullContent,
    this.unlocked = false,
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int credits = 20; //saldo inicial
  final List<String> history = []; //histórico de resumos desbloqueados
  final TextEditingController searchController = TextEditingController();

  final Note note = Note( //resumo usado na simulação/teste
    title: 'Programação - Arrays',
    keyword: 'arrays',
    price: 5,
    preview: 'Resumo sobre arrays...',
    fullContent: 'Conteúdo completo: arrays na programação.',
  );

  bool searchPerformed = false; //se alguma pesquisa já foi ou não feita

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Builder( //ATENÇÃO QUE AQUI TEM DE SER BUILDER PARA SIMULAR
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Student Marketplace')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                //saldo atual, a key valida o valor
                Text('Credits: $credits', key: const Key('creditsText')),
                const SizedBox(height: 16),

                //barra de pesquisa da palavra-chave
                TextField(
                  key: const Key('searchField'),
                  controller: searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search subject or keyword',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                //botão que pesquisa
                ElevatedButton(
                  key: const Key('searchButton'),
                  onPressed: () {
                    setState(() {
                      searchPerformed = true;
                    });
                  },
                  child: const Text('Search'),
                ),

                const SizedBox(height: 24),

                //mostra o resultado se a pesquisa tiver sido feita corretamente
                //no caso é se a pesquisa for igual à keyword arrays
                if (searchPerformed &&
                    searchController.text.toLowerCase().contains(note.keyword))
                  Card(
                    child: ListTile(
                      key: const Key('noteResult'),
                      title: Text(note.title),
                      subtitle: Text('Price: ${note.price} credits'),
                      trailing: ElevatedButton(
                        key: const Key('openNoteButton'),
                        onPressed: () {
                          Navigator.push( //preview do resumo
                            context,
                            MaterialPageRoute(
                              builder: (_) => NoteDetailScreen(
                                note: note,
                                credits: credits,
                                onUnlock: () { //ao desblquear
                                  setState(() { 
                                    credits -= note.price; //nmr crédtios baixa
                                    note.unlocked = true; //nota fica como desbloqueada
                                    history.add('${note.title} unlocked');
                                  });
                                },
                              ),
                            ),
                          );
                        },
                        child: const Text('Open'),
                      ),
                    ),
                  ),

                const SizedBox(height: 24),
                const Divider(),
                //histórico
                const Text('History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),

                if (history.isEmpty)
                  const Text('No unlocks yet', key: Key('emptyHistory'))
                else
                  ...history.map(
                    (item) => Text(item, key: Key('historyItem_$item')),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//detalhes do resumo: preview, preço, desbloqueamento total

class NoteDetailScreen extends StatefulWidget {
  final Note note;
  final int credits;
  final VoidCallback onUnlock;

  const NoteDetailScreen({
    super.key,
    required this.note,
    required this.credits,
    required this.onUnlock,
  });

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

//aqui controla se o resumo já está completamente acessível
class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late bool unlocked;

  @override
  void initState() {
    super.initState();
    unlocked = widget.note.unlocked;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.note.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //preço em créditos
            Text('Price: ${widget.note.price} credits', key: const Key('priceText')),
            const SizedBox(height: 8),
            //preview
            Text('Preview: ${widget.note.preview}', key: const Key('previewText')),
            const SizedBox(height: 16),

            if (!unlocked) //enquanto estiver bloqueada mostra o butão unlock
              ElevatedButton(
                key: const Key('unlockButton'),
                onPressed: () {
                  if (widget.credits >= widget.note.price) {
                    widget.onUnlock(); //só pode desbloquear se tiver número de créditos suficiente
                    setState(() {
                      unlocked = true;
                    });
                  }
                },
                child: const Text('Unlock'),
              ),

            const SizedBox(height: 16),

            if (unlocked) //depois do unlock, acesso total ao resumo
              Text(
                widget.note.fullContent,
                key: const Key('fullContentText'),
              )
            else
              const Text(
                'Full content locked',
                key: Key('lockedText'),
              ),
          ],
        ),
      ),
    );
  }
}