import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:parque_diversoes/main.dart';
import 'package:parque_diversoes/models/atracao.dart';

void main() {
  testWidgets('Exibe tela inicial e trata erro de API amigavelmente', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Atrações'), findsOneWidget);
    expect(find.text('Nova Atração'), findsOneWidget);

    await tester.pumpAndSettle();

    expect(
      find.textContaining('Não foi possível carregar as atrações'),
      findsOneWidget,
    );
    expect(find.text('Tentar de novo'), findsOneWidget);
  });

  testWidgets('Valida campos vazios e altura mínima <= 0 no formulário', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nova Atração'));
    await tester.pumpAndSettle();

    expect(find.text('Nova Atração'), findsOneWidget);

    await tester.tap(find.text('Salvar'));
    await tester.pump();

    expect(find.text('Informe o nome'), findsOneWidget);
    expect(find.text('Informe a categoria'), findsOneWidget);
    expect(find.text('Informe a altura mínima'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Montanha-Russa');
    await tester.enterText(find.byType(TextFormField).at(1), 'Radical');
    await tester.enterText(find.byType(TextFormField).at(2), '0');

    await tester.tap(find.text('Salvar'));
    await tester.pump();

    expect(find.text('Informe um número inteiro maior que 0'), findsOneWidget);
  });

  test('Serializa e desserializa Atracao corretamente', () {
    final atracao = Atracao.fromJson({
      'id': '42',
      'nome': 'Roda-Gigante',
      'categoria': 'Família',
      'alturaMinima': 90,
    });

    expect(atracao.id, 42);
    expect(atracao.apiId, '42');
    expect(atracao.endpointId, '42');
    expect(atracao.toJson(), {
      'nome': 'Roda-Gigante',
      'categoria': 'Família',
      'alturaMinima': 90,
    });
  });
}
