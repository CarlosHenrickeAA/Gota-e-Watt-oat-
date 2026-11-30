import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/acao_sustentavel.dart';

class ArmazenamentoAcoes {
  static const _chave = 'acoes_sustentaveis';
  final SharedPreferencesAsync _preferencias = SharedPreferencesAsync();

  Future<List<AcaoSustentavel>> carregar() async {
    // Quando o app abre, buscamos o texto salvo e reconstruímos cada ação.
    final dadosSalvos = await _preferencias.getString(_chave);
    if (dadosSalvos == null || dadosSalvos.isEmpty) {
      return [];
    }

    final dados = jsonDecode(dadosSalvos);
    if (dados is! List) {
      throw const FormatException('A lista salva não tem o formato esperado.');
    }

    return dados.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Uma ação salva está inválida.');
      }
      return AcaoSustentavel.fromJson(item);
    }).toList();
  }

  Future<void> salvar(List<AcaoSustentavel> acoes) async {
    // Antes de gravar, transformamos as ações em JSON para caber na preferência.
    final dados = jsonEncode(acoes.map((acao) => acao.toJson()).toList());
    await _preferencias.setString(_chave, dados);
  }
}
