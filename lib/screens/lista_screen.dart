import 'package:material_ui/material_ui.dart';
import '../models/atracao.dart';
import '../services/atracao_service.dart';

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
      setState(() {
        _erro = 'Nao foi possivel carregar as atracoes: $e';
        _carregando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Atracoes')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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

    return RefreshIndicator(
      onRefresh: () => _carregar(mostrarLoading: false),
      child: _atracoes.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 200),
                Center(child: Text('Nenhuma atracao cadastrada')),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: _atracoes.length,
              itemBuilder: (context, index) {
                final atracao = _atracoes[index];
                return ListTile(
                  title: Text(atracao.nome),
                  subtitle: Text(
                    '${atracao.categoria}\nAltura minima: ${atracao.alturaMinima} cm',
                  ),
                );
              },
            ),
    );
  }
}
