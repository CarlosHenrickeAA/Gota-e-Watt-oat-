import 'package:flutter/material.dart';

import '../models/acao_sustentavel.dart';
import '../services/armazenamento_acoes.dart';
import '../widgets/acao_item.dart';
import '../widgets/formulario_acao.dart';
import 'painel_impacto.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ArmazenamentoAcoes _armazenamento = ArmazenamentoAcoes();
  List<AcaoSustentavel> _acoes = [];
  bool _carregando = true;
  String? _erroAoCarregar;
  int _paginaSelecionada = 0;

  @override
  void initState() {
    super.initState();
    _carregarAcoes();
  }

  Future<void> _carregarAcoes() async {
    setState(() {
      _carregando = true;
      _erroAoCarregar = null;
    });

    try {
      final acoesSalvas = await _armazenamento.carregar();
      if (!mounted) return;
      setState(() {
        _acoes = acoesSalvas;
        _carregando = false;
      });
    } on Exception catch (erro) {
      if (!mounted) return;
      setState(() {
        _erroAoCarregar = 'Não foi possível carregar suas ações: $erro';
        _carregando = false;
      });
    }
  }

  Future<void> _salvarAlteracoes(List<AcaoSustentavel> novasAcoes) async {
    final acoesAnteriores = _acoes;
    setState(() => _acoes = novasAcoes);

    try {
      await _armazenamento.salvar(novasAcoes);
    } on Exception catch (erro) {
      if (!mounted) return;
      setState(() => _acoes = acoesAnteriores);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar a alteração.'),
        ),
      );
      debugPrint('Falha ao salvar as ações: $erro');
    }
  }

  Future<void> _abrirFormulario() async {
    final acao = await showModalBottomSheet<AcaoSustentavel>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const FormularioAcao(),
    );

    if (acao != null) {
      await _salvarAlteracoes([..._acoes, acao]);
    }
  }

  void _alternarAcao(AcaoSustentavel selecionada) {
    final novasAcoes = _acoes.map((acao) {
      return identical(acao, selecionada)
          ? acao.copyWith(concluida: !acao.concluida)
          : acao;
    }).toList();
    _salvarAlteracoes(novasAcoes);
  }

  void _removerAcao(AcaoSustentavel selecionada) {
    final novasAcoes = _acoes.where((acao) => !identical(acao, selecionada)).toList();
    _salvarAlteracoes(novasAcoes);
  }

  @override
  Widget build(BuildContext context) {
    final concluidas = _acoes.where((acao) => acao.concluida).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gota & Watt'),
        centerTitle: false,
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _erroAoCarregar != null
          ? _TelaDeErro(mensagem: _erroAoCarregar!, aoTentarNovamente: _carregarAcoes)
          : IndexedStack(
              index: _paginaSelecionada,
              children: [
                _construirLista(concluidas),
                PainelImpacto(acoes: _acoes),
              ],
            ),
      floatingActionButton: _paginaSelecionada == 0 && !_carregando
          ? FloatingActionButton.extended(
              onPressed: _abrirFormulario,
              icon: const Icon(Icons.add),
              label: const Text('Nova ação'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _paginaSelecionada,
        onDestinationSelected: (indice) {
          setState(() => _paginaSelecionada = indice);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Ações',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Impacto',
          ),
        ],
      ),
    );
  }

  Widget _construirLista(int concluidas) {
    final pendentes = _acoes.length - concluidas;
    final progresso = _acoes.isEmpty ? 0.0 : concluidas / _acoes.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pequenas mudanças. Grande impacto.',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$concluidas de ${_acoes.length} ações concluídas · '
                    '$pendentes pendentes',
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: progresso),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Suas ações',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _acoes.isEmpty
                ? const _ListaVazia()
                : ListView.separated(
                    itemCount: _acoes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, indice) {
                      final acao = _acoes[indice];
                      return AcaoItem(
                        acao: acao,
                        onAlternar: () => _alternarAcao(acao),
                        onRemover: () => _removerAcao(acao),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ListaVazia extends StatelessWidget {
  const _ListaVazia();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.eco_outlined,
              size: 54,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'Nenhuma ação cadastrada ainda',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            const Text(
              'Toque em “Nova ação” para começar a acompanhar sua economia.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _TelaDeErro extends StatelessWidget {
  final String mensagem;
  final VoidCallback aoTentarNovamente;

  const _TelaDeErro({
    required this.mensagem,
    required this.aoTentarNovamente,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(mensagem, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: aoTentarNovamente,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
