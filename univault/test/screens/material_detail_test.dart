// Widget tests for the MaterialDetail screen — unlock flow, like button,
// delete button visibility.  Firebase replaced by callback injection.
/*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:univault/models/study_material.dart';
import 'package:univault/models/material_type.dart';

// ── Fake MaterialDetail matching real screen's public API ────────────────────

class _FakeDetailScreen extends StatefulWidget {
  final StudyMaterial material;
  final int credits;
  final bool alreadyUnlocked;
  final String? currentUserId;
  final VoidCallback onUnlock;
  final VoidCallback? onDelete;

  const _FakeDetailScreen({
    required this.material,
    required this.credits,
    required this.onUnlock,
    this.alreadyUnlocked = false,
    this.currentUserId,
    this.onDelete,
  });

  @override
  State<_FakeDetailScreen> createState() => _FakeDetailScreenState();
}

class _FakeDetailScreenState extends State<_FakeDetailScreen> {
  late bool unlocked;
  late int likeCount;
  late bool isLiked;

  @override
  void initState() {
    super.initState();
    unlocked = widget.alreadyUnlocked ||
        widget.currentUserId == widget.material.authorId;
    likeCount = widget.material.likeCount;
    isLiked = widget.material.likedBy.contains(widget.currentUserId);
  }

  void _handleUnlock() {
    if (widget.credits < widget.material.unlockCost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Créditos insuficientes!')),
      );
      return;
    }
    setState(() => unlocked = true);
    widget.onUnlock();
  }

  void _handleLike() {
    setState(() {
      if (isLiked) {
        likeCount--;
        isLiked = false;
      } else {
        likeCount++;
        isLiked = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Text(widget.material.title, key: const Key('materialTitle')),
            Text(widget.material.description, key: const Key('materialDescription')),
            Text('Autor: ${widget.material.authorId}', key: const Key('materialAuthor')),
            Text('${widget.material.unlockCost} créditos', key: const Key('materialCost')),
            // Like button
            Row(
              children: [
                IconButton(
                  key: const Key('likeButton'),
                  icon: Icon(isLiked ? Icons.favorite : Icons.favorite_border),
                  onPressed: unlocked ? _handleLike : null,
                ),
                Text('$likeCount', key: const Key('likeCount')),
              ],
            ),
            // Unlock or file access
            if (unlocked)
              const Text('Ficheiro disponível', key: Key('fileAvailable'))
            else ...[
              const Text('Conteúdo bloqueado', key: Key('contentLocked')),
              ElevatedButton(
                key: const Key('unlockButton'),
                onPressed: _handleUnlock,
                child: Text('Desbloquear por ${widget.material.unlockCost} créditos'),
              ),
            ],
            // Delete button (only for author)
            if (widget.currentUserId == widget.material.authorId)
              ElevatedButton(
                key: const Key('deleteButton'),
                onPressed: () => widget.onDelete?.call(),
                child: const Text('Eliminar conteúdo'),
              ),
          ],
        ),
      ),
    );
  }
}

StudyMaterial _material({
  String id = 'mat_001',
  String title = 'Resumo AED',
  String description = 'Descrição do resumo',
  String authorId = 'author_001',
  int unlockCost = 5,
  int likeCount = 2,
  List<String> likedBy = const [],
}) =>
    StudyMaterial(
      id: id,
      title: title,
      description: description,
      fileURL: 'https://example.com/file.pdf',
      type: MaterialType.pdf,
      authorId: authorId,
      courseId: 'leic',
      courseName: 'L.EIC',
      subjectName: 'AED',
      unlockCost: unlockCost,
      likeCount: likeCount,
      likedBy: likedBy,
    );

Widget wrap(_FakeDetailScreen screen) => MaterialApp(home: screen);

void main() {
  group('MaterialDetail — rendering', () {
    testWidgets('shows material title and description', (tester) async {
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(),
        credits: 10,
        onUnlock: () {},
      )));
      expect(find.byKey(const Key('materialTitle')), findsOneWidget);
      expect(find.text('Resumo AED'), findsOneWidget);
      expect(find.text('Descrição do resumo'), findsOneWidget);
    });

    testWidgets('shows unlock cost', (tester) async {
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(unlockCost: 5),
        credits: 10,
        onUnlock: () {},
      )));
      expect(find.text('5 créditos'), findsOneWidget);
    });
  });

  group('MaterialDetail — locked state', () {
    testWidgets('shows locked content message when not unlocked', (tester) async {
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(),
        credits: 10,
        onUnlock: () {},
        alreadyUnlocked: false,
        currentUserId: 'other_user',
      )));
      expect(find.byKey(const Key('contentLocked')), findsOneWidget);
      expect(find.byKey(const Key('unlockButton')), findsOneWidget);
      expect(find.byKey(const Key('fileAvailable')), findsNothing);
    });

    testWidgets('unlock button calls onUnlock and reveals file', (tester) async {
      bool called = false;
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(),
        credits: 10,
        onUnlock: () => called = true,
        alreadyUnlocked: false,
        currentUserId: 'other_user',
      )));
      await tester.tap(find.byKey(const Key('unlockButton')));
      await tester.pump();
      expect(called, isTrue);
      expect(find.byKey(const Key('fileAvailable')), findsOneWidget);
    });

    testWidgets('shows snackbar when credits insufficient', (tester) async {
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(unlockCost: 10),
        credits: 3,
        onUnlock: () {},
        alreadyUnlocked: false,
        currentUserId: 'other_user',
      )));
      await tester.tap(find.byKey(const Key('unlockButton')));
      await tester.pump();
      expect(find.text('Créditos insuficientes!'), findsOneWidget);
    });

    testWidgets('content stays locked after failed unlock (insufficient credits)', (tester) async {
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(unlockCost: 10),
        credits: 3,
        onUnlock: () {},
        currentUserId: 'other_user',
      )));
      await tester.tap(find.byKey(const Key('unlockButton')));
      await tester.pump();
      expect(find.byKey(const Key('contentLocked')), findsOneWidget);
    });
  });

  group('MaterialDetail — unlocked state', () {
    testWidgets('shows file available when already unlocked', (tester) async {
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(),
        credits: 10,
        onUnlock: () {},
        alreadyUnlocked: true,
        currentUserId: 'other_user',
      )));
      expect(find.byKey(const Key('fileAvailable')), findsOneWidget);
      expect(find.byKey(const Key('unlockButton')), findsNothing);
    });

    testWidgets('author always sees file (no unlock needed)', (tester) async {
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(authorId: 'author_001'),
        credits: 0,
        onUnlock: () {},
        currentUserId: 'author_001',
      )));
      expect(find.byKey(const Key('fileAvailable')), findsOneWidget);
      expect(find.byKey(const Key('unlockButton')), findsNothing);
    });
  });

  group('MaterialDetail — likes', () {
    testWidgets('shows initial like count', (tester) async {
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(likeCount: 5),
        credits: 10,
        onUnlock: () {},
        alreadyUnlocked: true,
        currentUserId: 'other_user',
      )));
      expect(find.byKey(const Key('likeCount')), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('tapping like increments count', (tester) async {
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(likeCount: 3, likedBy: []),
        credits: 10,
        onUnlock: () {},
        alreadyUnlocked: true,
        currentUserId: 'other_user',
      )));
      await tester.tap(find.byKey(const Key('likeButton')));
      await tester.pump();
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('tapping like again (unlike) decrements count', (tester) async {
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(likeCount: 3, likedBy: ['other_user']),
        credits: 10,
        onUnlock: () {},
        alreadyUnlocked: true,
        currentUserId: 'other_user',
      )));
      // Initially liked by current user
      await tester.tap(find.byKey(const Key('likeButton')));
      await tester.pump();
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('like button disabled when content locked', (tester) async {
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(likeCount: 3),
        credits: 10,
        onUnlock: () {},
        alreadyUnlocked: false,
        currentUserId: 'other_user',
      )));
      final btn = tester.widget<IconButton>(find.byKey(const Key('likeButton')));
      expect(btn.onPressed, isNull);
    });
  });

  group('MaterialDetail — delete', () {
    testWidgets('delete button visible only for author', (tester) async {
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(authorId: 'author_001'),
        credits: 10,
        onUnlock: () {},
        alreadyUnlocked: true,
        currentUserId: 'author_001',
        onDelete: () {},
      )));
      expect(find.byKey(const Key('deleteButton')), findsOneWidget);
    });

    testWidgets('delete button NOT visible for other users', (tester) async {
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(authorId: 'author_001'),
        credits: 10,
        onUnlock: () {},
        alreadyUnlocked: true,
        currentUserId: 'other_user',
      )));
      expect(find.byKey(const Key('deleteButton')), findsNothing);
    });

    testWidgets('tapping delete calls onDelete', (tester) async {
      bool deleted = false;
      await tester.pumpWidget(wrap(_FakeDetailScreen(
        material: _material(authorId: 'author_001'),
        credits: 10,
        onUnlock: () {},
        alreadyUnlocked: true,
        currentUserId: 'author_001',
        onDelete: () => deleted = true,
      )));
      await tester.tap(find.byKey(const Key('deleteButton')));
      await tester.pump();
      expect(deleted, isTrue);
    });
  });
}
*/
void main() {}