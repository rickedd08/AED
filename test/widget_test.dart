import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marcenaria/main.dart';

void main() {
  testWidgets('Cadastra, lista, edita sem duplicar e exclui', (tester) async {
    await tester.pumpWidget(const MarcenariaApp());
    expect(find.text('Nenhum registro cadastrado.'), findsOneWidget);

    await tester.tap(find.text('Novo registro'));
    await tester.pumpAndSettle();
    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'Mesa');
    await tester.enterText(campos.at(1), 'Pinus');
    await tester.enterText(campos.at(2), 'Verniz');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Mesa'), findsOneWidget);
    expect(find.text('Madeira: Pinus\nAcabamento: Verniz'), findsOneWidget);

    await tester.tap(find.text('Mesa'));
    await tester.pumpAndSettle();
    expect(find.text('Editar registro'), findsOneWidget);
    expect(tester.widget<TextFormField>(campos.at(0)).controller!.text, 'Mesa');
    expect(tester.widget<TextFormField>(campos.at(1)).controller!.text, 'Pinus');
    expect(tester.widget<TextFormField>(campos.at(2)).controller!.text, 'Verniz');
    await tester.enterText(campos.at(0), 'Cadeira');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Mesa'), findsNothing);
    expect(find.text('Cadeira'), findsOneWidget);
    expect(find.byType(ListTile), findsOneWidget);

    await tester.tap(find.byTooltip('Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Cadeira'), findsNothing);
    expect(find.text('Nenhum registro cadastrado.'), findsOneWidget);
  });

  testWidgets('Rejeita campos vazios e preenchidos apenas com espaços',
      (tester) async {
    await tester.pumpWidget(const MarcenariaApp());
    await tester.tap(find.text('Novo registro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Campo obrigatório'), findsNWidgets(3));

    final campos = find.byType(TextFormField);
    for (var i = 0; i < 3; i++) {
      await tester.enterText(campos.at(i), '   ');
    }
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Campo obrigatório'), findsNWidgets(3));
    expect(find.byType(Form), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Nenhum registro cadastrado.'), findsOneWidget);
  });
}
