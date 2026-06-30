// Test de fumée basique : l'application démarre sans crash.
import 'package:flutter_test/flutter_test.dart';

import 'package:badwallet/main.dart';

void main() {
  testWidgets('L\'application démarre sans erreur', (WidgetTester tester) async {
    await tester.pumpWidget(const BadWalletApp());
    expect(find.byType(BadWalletApp), findsOneWidget);
  });
}
