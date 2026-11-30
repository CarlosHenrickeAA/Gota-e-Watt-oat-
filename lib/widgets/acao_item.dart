import 'package:flutter/material.dart';

import '../models/acao_sustentavel.dart';

class AcaoItem extends StatelessWidget {
  final AcaoSustentavel acao;
  final VoidCallback onAlternar;
  final VoidCallback onRemover;

  const AcaoItem({
    super.key,
    required this.acao,
    required this.onAlternar,
    required this.onRemover,
  });

  @override
  Widget build(BuildContext context) {
    final cor = acao.tipo == TipoEconomia.agua
        ? const Color(0xFF2386B8)
        : const Color(0xFFCE8A24);
    final icone = acao.tipo == TipoEconomia.agua
        ? Icons.water_drop_outlined
        : Icons.bolt_outlined;
    final categoria = acao.tipo == TipoEconomia.agua ? 'Água' : 'Energia';

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Checkbox(
          value: acao.concluida,
          onChanged: (_) => onAlternar(),
        ),
        title: Text(
          acao.titulo,
          style: TextStyle(
            decoration: acao.concluida
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: acao.concluida
                ? Theme.of(context).colorScheme.onSurfaceVariant
                : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Icon(icone, size: 15, color: cor),
              const SizedBox(width: 4),
              Text('$categoria · ${_formatar(acao.economia)} ${acao.unidade}'),
            ],
          ),
        ),
        trailing: IconButton(
          tooltip: 'Remover ação',
          onPressed: onRemover,
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }

  String _formatar(double valor) {
    final casasDecimais = valor == valor.roundToDouble() ? 0 : 1;
    return valor.toStringAsFixed(casasDecimais).replaceAll('.', ',');
  }
}
