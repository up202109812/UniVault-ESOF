import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'fake_app.dart';

void main() {
  group('UAT — Share content feature', () {
    testWidgets('US-10: Uploading adds 1 credit to user balance',
            (tester) async {
          await tester.pumpWidget(boot(credits: 5));
          await tester.tap(find.byIcon(Icons.upload_file));
          await tester.pump();
          await tester.tap(find.byKey(const Key('submitUploadButton')));
          await tester.pump();
          await tester.tap(find.byIcon(Icons.person));
          await tester.pump();
          expect(find.text('6'), findsOneWidget);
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
}