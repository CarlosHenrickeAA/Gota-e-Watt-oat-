import 'package:flutter/material.dart';

import '../models/acao_sustentavel.dart';

class PainelImpacto extends StatelessWidget {
  final List<AcaoSustentavel> acoes;

  const PainelImpacto({super.key, required this.acoes});

  @override
  Widget build(BuildContext context) {
    final concluidas = acoes.where((acao) => acao.concluida).toList();
    final agua = _totalPorTipo(concluidas, TipoEconomia.agua);
    final energia = _totalPorTipo(concluidas, TipoEconomia.energia);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Seu impacto',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Cada ação concluída soma uma economia estimada.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 20),
        _CartaoImpacto(
          titulo: 'Água economizada',
          valor: agua,
          unidade: 'L',
          icone: Icons.water_drop_outlined,
          cor: const Color(0xFF2386B8),
        ),
        const SizedBox(height: 12),
        _CartaoImpacto(
          titulo: 'Energia economizada',
          valor: energia,
          unidade: 'kWh',
          icone: Icons.bolt_outlined,
          cor: const Color(0xFFCE8A24),
        ),
        const SizedBox(height: 16),
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(
                  Icons.task_alt,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  size: 30,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    '${concluidas.length} '
                    '${concluidas.length == 1 ? 'ação concluída' : 'ações concluídas'}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Os valores são estimativas informadas por você ao registrar cada ação.',
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  double _totalPorTipo(List<AcaoSustentavel> concluidas, TipoEconomia tipo) {
    return concluidas
        .where((acao) => acao.tipo == tipo)
        .fold(0, (total, acao) => total + acao.economia);
  }
}

class _CartaoImpacto extends StatelessWidget {
  final String titulo;
  final double valor;
  final String unidade;
  final IconData icone;
  final Color cor;

  const _CartaoImpacto({
    required this.titulo,
    required this.valor,
    required this.unidade,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    final casasDecimais = valor == valor.roundToDouble() ? 0 : 1;
    final valorFormatado = valor
        .toStringAsFixed(casasDecimais)
        .replaceAll('.', ',');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: cor.withValues(alpha: 0.12),
              child: Icon(icone, color: cor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    '$valorFormatado $unidade',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: cor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
