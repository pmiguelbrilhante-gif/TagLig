import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:taglig/configuracoes.dart';
import 'package:taglig/main.dart';

void main() {
  testWidgets('Abre a tela principal do Taglig', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final config = await tester.runAsync(() => Configuracoes.carregar());

    await tester.pumpWidget(TagligApp(config: config!));

    expect(find.text('Taglig'), findsOneWidget);
  });
}