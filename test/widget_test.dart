import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:tarefas_app/main.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  tearDown(() {
    SharedPreferencesAsyncPlatform.instance = null;
  });

  testWidgets('registra uma ação, soma o impacto e mantém os dados salvos', (
    tester,
  ) async {
    await tester.pumpWidget(const MeuApp());
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma ação cadastrada ainda'), findsOneWidget);

    await tester.tap(find.text('Nova ação'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('titulo-acao')),
      'Reduzir o tempo do banho',
    );
    await tester.enterText(
      find.byKey(const ValueKey('valor-economia')),
      '12,5',
    );
    await tester.tap(find.text('Salvar ação'));
    await tester.pumpAndSettle();

    expect(find.text('Reduzir o tempo do banho'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Impacto'));
    await tester.pumpAndSettle();

    expect(find.text('12,5 L'), findsOneWidget);
    expect(find.text('1 ação concluída'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MeuApp());
    await tester.pumpAndSettle();

    expect(find.text('Reduzir o tempo do banho'), findsOneWidget);
    await tester.tap(find.text('Impacto'));
    await tester.pumpAndSettle();
    expect(find.text('12,5 L'), findsOneWidget);
  });

  testWidgets('remove uma ação da lista', (tester) async {
    await tester.pumpWidget(const MeuApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nova ação'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('titulo-acao')),
      'Desligar luzes',
    );
    await tester.enterText(find.byKey(const ValueKey('valor-economia')), '0,5');
    await tester.tap(find.text('Salvar ação'));
    await tester.pumpAndSettle();

    expect(find.text('Desligar luzes'), findsOneWidget);
    await tester.tap(find.byTooltip('Remover ação'));
    await tester.pumpAndSettle();
    expect(find.text('Desligar luzes'), findsNothing);
  });

  testWidgets('contabiliza a economia de energia em kWh', (tester) async {
    await tester.pumpWidget(const MeuApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nova ação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Água'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Energia').last);
    await tester.enterText(
      find.byKey(const ValueKey('titulo-acao')),
      'Desligar aparelhos sem uso',
    );
    await tester.enterText(find.byKey(const ValueKey('valor-economia')), '0,8');
    await tester.tap(find.text('Salvar ação'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Impacto'));
    await tester.pumpAndSettle();

    expect(find.text('0,8 kWh'), findsOneWidget);
  });
}
