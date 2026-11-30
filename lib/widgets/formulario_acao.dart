import 'package:flutter/material.dart';

import '../models/acao_sustentavel.dart';

class FormularioAcao extends StatefulWidget {
  const FormularioAcao({super.key});

  @override
  State<FormularioAcao> createState() => _FormularioAcaoState();
}

class _FormularioAcaoState extends State<FormularioAcao> {
  final _tituloController = TextEditingController();
  final _economiaController = TextEditingController();
  TipoEconomia _tipoSelecionado = TipoEconomia.agua;
  String? _mensagemErro;

  @override
  void dispose() {
    _tituloController.dispose();
    _economiaController.dispose();
    super.dispose();
  }

  void _salvar() {
    final titulo = _tituloController.text.trim();
    final economia = double.tryParse(
      _economiaController.text.trim().replaceAll(',', '.'),
    );

    if (titulo.isEmpty) {
      setState(() => _mensagemErro = 'Escreva o nome da ação.');
      return;
    }
    if (economia == null || !economia.isFinite || economia <= 0) {
      setState(() => _mensagemErro = 'Informe uma economia maior que zero.');
      return;
    }

    Navigator.of(context).pop(
      AcaoSustentavel(
        titulo: titulo,
        tipo: _tipoSelecionado,
        economia: economia,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unidade = _tipoSelecionado == TipoEconomia.agua ? 'litros' : 'kWh';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Registrar ação',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Descreva uma atitude e estime quanto ela economiza.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              TextField(
                key: const ValueKey('titulo-acao'),
                controller: _tituloController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Qual ação você vai fazer?',
                  hintText: 'Ex.: tomar um banho mais curto',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) {
                  if (_mensagemErro != null) {
                    setState(() => _mensagemErro = null);
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<TipoEconomia>(
                initialValue: _tipoSelecionado,
                decoration: const InputDecoration(
                  labelText: 'O que você vai economizar?',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: TipoEconomia.agua,
                    child: Text('Água'),
                  ),
                  DropdownMenuItem(
                    value: TipoEconomia.energia,
                    child: Text('Energia'),
                  ),
                ],
                onChanged: (tipo) {
                  if (tipo != null) {
                    setState(() => _tipoSelecionado = tipo);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('valor-economia'),
                controller: _economiaController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Economia estimada por vez',
                  suffixText: unidade,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) {
                  if (_mensagemErro != null) {
                    setState(() => _mensagemErro = null);
                  }
                },
              ),
              if (_mensagemErro != null) ...[
                const SizedBox(height: 8),
                Text(
                  _mensagemErro!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _salvar,
                icon: const Icon(Icons.check),
                label: const Text('Salvar ação'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
