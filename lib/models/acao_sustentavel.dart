enum TipoEconomia { agua, energia }

class AcaoSustentavel {
  final String titulo;
  final TipoEconomia tipo;
  final double economia;
  final bool concluida;

  const AcaoSustentavel({
    required this.titulo,
    required this.tipo,
    required this.economia,
    this.concluida = false,
  });

  String get unidade => tipo == TipoEconomia.agua ? 'L' : 'kWh';

  AcaoSustentavel copyWith({bool? concluida}) {
    return AcaoSustentavel(
      titulo: titulo,
      tipo: tipo,
      economia: economia,
      concluida: concluida ?? this.concluida,
    );
  }

  Map<String, Object> toJson() => {
    'titulo': titulo,
    'tipo': tipo.name,
    'economia': economia,
    'concluida': concluida,
  };

  factory AcaoSustentavel.fromJson(Map<String, dynamic> json) {
    final titulo = json['titulo'];
    final nomeTipo = json['tipo'];
    final economia = json['economia'];
    final concluida = json['concluida'];

    if (titulo is! String ||
        nomeTipo is! String ||
        economia is! num ||
        concluida is! bool) {
      throw const FormatException('Registro de ação inválido.');
    }

    final tipo = TipoEconomia.values.where(
      (item) => item.name == nomeTipo,
    );
    if (tipo.isEmpty) {
      throw const FormatException('Categoria de economia inválida.');
    }

    return AcaoSustentavel(
      titulo: titulo,
      tipo: tipo.first,
      economia: economia.toDouble(),
      concluida: concluida,
    );
  }
}
