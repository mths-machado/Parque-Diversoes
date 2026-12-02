import 'package:material_ui/material_ui.dart';
import '../models/atracao.dart';
import '../services/atracao_service.dart';
import 'form_screen.dart';

class ListaScreen extends StatefulWidget {
  const ListaScreen({super.key});

  @override
  State<ListaScreen> createState() => _ListaScreenState();
}

class _ListaScreenState extends State<ListaScreen> {
  final AtracaoService _service = AtracaoService();
  List<Atracao> _atracoes = [];
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  // busca a lista na api e atualiza a tela
  Future<void> _carregar({bool mostrarLoading = true}) async {
    if (mostrarLoading) {
      setState(() {
        _carregando = true;
        _erro = null;
      });
    }

    try {
      final lista = await _service.listar();
      if (!mounted) return;
      setState(() {
        _atracoes = lista;
        _erro = null;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      final detalhe = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        _erro = 'Não foi possível carregar as atrações.\n$detalhe';
        _carregando = false;
      });
    }
  }

  // abre o formulario de cadastro/edicao e recarrega se houver alteracao
  Future<void> _abrirFormulario([Atracao? atracao]) async {
    if (atracao != null && atracao.apiId == null && atracao.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao editar: atração sem id.')),
      );
      return;
    }

    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => FormScreen(atracao: atracao),
      ),
    );

    if (salvou == true && mounted) {
      await _carregar();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            atracao != null
                ? 'Atração atualizada!'
                : 'Atração cadastrada com sucesso!',
          ),
        ),
      );
    }
  }

  // confirma com o usuario e exclui a atracao na api
  Future<void> _confirmarExclusao(Atracao atracao) async {
    if (atracao.apiId == null && atracao.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao excluir: atração sem id.')),
      );
      return;
    }

    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: Text('Deseja excluir ${atracao.nome}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmou != true || !mounted) return;

    try {
      await _service.excluir(atracao);
      if (!mounted) return;
      await _carregar(mostrarLoading: false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Atração excluída!')),
      );
    } catch (e) {
      if (!mounted) return;
      final detalhe = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao excluir atração: $detalhe')),
      );
    }
  }

  // retorna icone e cor de destaque para cada categoria
  (IconData, Color) _estiloCategoria(
    String categoria,
    ColorScheme colorScheme,
  ) {
    return switch (categoria.trim().toLowerCase()) {
      'radical' => (Icons.local_fire_department, Colors.deepOrange),
      'familia' || 'família' => (Icons.family_restroom, Colors.teal),
      'infantil' => (Icons.child_care, Colors.purple),
      _ => (Icons.attractions, colorScheme.primary),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        title: const Text(
          'Atrações',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nova Atração'),
      ),
    );
  }

  Widget _buildBody() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_outlined,
                size: 48,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(_erro!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _carregar,
                child: const Text('Tentar de novo'),
              ),
            ],
          ),
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: () => _carregar(mostrarLoading: false),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: _atracoes.isEmpty
              ? LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.park_outlined,
                                size: 64,
                                color: colorScheme.primary.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Nenhuma atração cadastrada',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Clique em Nova Atração para cadastrar.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _atracoes.length,
                  itemBuilder: (context, index) {
                    final atracao = _atracoes[index];
                    final (icone, cor) = _estiloCategoria(
                      atracao.categoria,
                      colorScheme,
                    );
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        onTap: () => _abrirFormulario(atracao),
                        leading: CircleAvatar(
                          backgroundColor: cor.withValues(alpha: 0.15),
                          foregroundColor: cor,
                          child: Icon(icone),
                        ),
                        title: Text(
                          atracao.nome,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Chip(
                              avatar: Icon(icone, size: 16, color: cor),
                              label: Text(
                                atracao.categoria,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              backgroundColor: cor.withValues(alpha: 0.12),
                              side: BorderSide(
                                color: cor.withValues(alpha: 0.3),
                              ),
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.height,
                                  size: 16,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'Altura mínima: ${atracao.alturaMinima} cm',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              tooltip: 'Editar',
                              onPressed: () => _abrirFormulario(atracao),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              tooltip: 'Excluir',
                              onPressed: () => _confirmarExclusao(atracao),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
