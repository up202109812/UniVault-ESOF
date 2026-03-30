import 'package:flutter_test/flutter_test.dart';
import 'package:univault/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const UniVaultApp());
    expect(find.text('UniVault Login'), findsOneWidget);
  });
}