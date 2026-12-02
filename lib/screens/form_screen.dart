import 'package:material_ui/material_ui.dart';
import '../models/atracao.dart';
import '../services/atracao_service.dart';

class FormScreen extends StatefulWidget {
  final Atracao? atracao;

  const FormScreen({super.key, this.atracao});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final AtracaoService _service = AtracaoService();

  late final TextEditingController _nomeController;
  late final TextEditingController _categoriaController;
  late final TextEditingController _alturaMinimaController;

  bool _salvando = false;

  bool get _isEdicao => widget.atracao != null;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.atracao?.nome ?? '');
    _categoriaController = TextEditingController(
      text: widget.atracao?.categoria ?? '',
    );
    _alturaMinimaController = TextEditingController(
      text: widget.atracao != null
          ? widget.atracao!.alturaMinima.toString()
          : '',
    );
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _categoriaController.dispose();
    _alturaMinimaController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);

    final atracao = Atracao(
      id: widget.atracao?.id,
      apiId: widget.atracao?.apiId,
      nome: _nomeController.text.trim(),
      categoria: _categoriaController.text.trim(),
      alturaMinima: int.parse(_alturaMinimaController.text.trim()),
    );

    try {
      if (_isEdicao) {
        await _service.atualizar(atracao);
      } else {
        await _service.criar(atracao);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      final detalhe = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar atração: $detalhe')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        title: Text(
          _isEdicao ? 'Editar Atração' : 'Nova Atração',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nomeController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  prefixIcon: Icon(Icons.attractions),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe o nome';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _categoriaController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe a categoria';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _alturaMinimaController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Altura mínima (cm)',
                  prefixIcon: Icon(Icons.height),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe a altura mínima';
                  }
                  final altura = int.tryParse(value.trim());
                  if (altura == null || altura <= 0) {
                    return 'Informe um número inteiro maior que 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _salvando ? null : _salvar,
                  child: _salvando
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Salvar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
