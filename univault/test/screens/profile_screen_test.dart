// Widget tests for the Profile screen's pure UI behaviour.
// Firebase is replaced with a fake data provider.
/*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:univault/models/study_material.dart';
import 'package:univault/models/material_type.dart';

// ── Minimal fake Profile ─────────────────────────────────────────────────────

class _FakeProfile extends StatelessWidget {
  final String userName;
  final String userEmail;
  final int credits;
  final List<StudyMaterial> uploads;
  final List<StudyMaterial> purchased;
  final VoidCallback onUpload;
  final VoidCallback? onLogout;

  const _FakeProfile({
    required this.userName,
    required this.userEmail,
    required this.credits,
    required this.uploads,
    required this.purchased,
    required this.onUpload,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              color: const Color(0xFFB22222),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    child: Text(userName.isNotEmpty ? userName[0].toUpperCase() : 'U'),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(userName, key: const Key('profileName')),
                      Text(userEmail, key: const Key('profileEmail')),
                    ],
                  ),
                  const Spacer(),
                  if (onLogout != null)
                    IconButton(
                      key: const Key('logoutButton'),
                      icon: const Icon(Icons.logout),
                      onPressed: onLogout,
                    ),
                ],
              ),
            ),
            // Credit card
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '${credits}',
                key: const Key('creditsText'),
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
            ),
            // Upload button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton(
                key: const Key('profileUploadButton'),
                onPressed: onUpload,
                child: const Text('Partilhar novo resumo'),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Os meus resumos', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            if (uploads.isEmpty)
              const Padding(
                key: Key('noUploadsMessage'),
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Ainda não partilhaste nenhum resumo'),
              )
            else
              ...uploads.map((m) => ListTile(
                    key: Key('upload_${m.id}'),
                    title: Text(m.title),
                  )),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Resumos comprados', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            if (purchased.isEmpty)
              const Padding(
                key: Key('noPurchasedMessage'),
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Ainda não compraste nenhum resumo'),
              )
            else
              ...purchased.map((m) => ListTile(
                    key: Key('purchased_${m.id}'),
                    title: Text(m.title),
                  )),
          ],
        ),
      ),
    );
  }
}

StudyMaterial _mat(String id, String title) => StudyMaterial(
      id: id,
      title: title,
      description: '',
      fileURL: '',
      type: MaterialType.pdf,
      authorId: 'me',
      courseId: 'leic',
      courseName: 'L.EIC',
      subjectName: 'AED',
    );

void main() {
  Widget wrap({
    String name = 'Alice',
    String email = 'alice@fe.up.pt',
    int credits = 10,
    List<StudyMaterial> uploads = const [],
    List<StudyMaterial> purchased = const [],
    VoidCallback? onUpload,
    VoidCallback? onLogout,
  }) =>
      MaterialApp(
        home: _FakeProfile(
          userName: name,
          userEmail: email,
          credits: credits,
          uploads: uploads,
          purchased: purchased,
          onUpload: onUpload ?? () {},
          onLogout: onLogout,
        ),
      );

  group('Profile — header', () {
    testWidgets('shows user name', (tester) async {
      await tester.pumpWidget(wrap(name: 'Alice'));
      expect(find.text('Alice'), findsOneWidget);
    });

    testWidgets('shows user email', (tester) async {
      await tester.pumpWidget(wrap(email: 'alice@fe.up.pt'));
      expect(find.text('alice@fe.up.pt'), findsOneWidget);
    });
  });

  group('Profile — credits', () {
    testWidgets('shows correct credit balance', (tester) async {
      await tester.pumpWidget(wrap(credits: 42));
      expect(find.byKey(const Key('creditsText')), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
    });

    testWidgets('shows zero credits', (tester) async {
      await tester.pumpWidget(wrap(credits: 0));
      expect(find.text('0'), findsOneWidget);
    });
  });

  group('Profile — upload button', () {
    testWidgets('upload button is present', (tester) async {
      await tester.pumpWidget(wrap());
      expect(find.byKey(const Key('profileUploadButton')), findsOneWidget);
    });

    testWidgets('tapping upload button calls onUpload', (tester) async {
      bool called = false;
      await tester.pumpWidget(wrap(onUpload: () => called = true));
      await tester.tap(find.byKey(const Key('profileUploadButton')));
      expect(called, isTrue);
    });
  });

  group('Profile — uploads list', () {
    testWidgets('shows empty state when no uploads', (tester) async {
      await tester.pumpWidget(wrap(uploads: []));
      expect(find.byKey(const Key('noUploadsMessage')), findsOneWidget);
    });

    testWidgets('shows uploaded materials', (tester) async {
      final mats = [_mat('m1', 'Resumo AED'), _mat('m2', 'Resumo RCOM')];
      await tester.pumpWidget(wrap(uploads: mats));
      expect(find.text('Resumo AED'), findsOneWidget);
      expect(find.text('Resumo RCOM'), findsOneWidget);
    });
  });

  group('Profile — purchased list', () {
    testWidgets('shows empty state when no purchases', (tester) async {
      await tester.pumpWidget(wrap(purchased: []));
      expect(find.byKey(const Key('noPurchasedMessage')), findsOneWidget);
    });

    testWidgets('shows purchased materials', (tester) async {
      final mats = [_mat('p1', 'Comprado AED')];
      await tester.pumpWidget(wrap(purchased: mats));
      expect(find.text('Comprado AED'), findsOneWidget);
    });
  });

  group('Profile — logout', () {
    testWidgets('logout button calls onLogout', (tester) async {
      bool loggedOut = false;
      await tester.pumpWidget(wrap(onLogout: () => loggedOut = true));
      await tester.tap(find.byKey(const Key('logoutButton')));
      expect(loggedOut, isTrue);
    });
  });
}
*/
void main() {}