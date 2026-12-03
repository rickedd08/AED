import 'package:flutter/material.dart';

void main() {
  runApp(const MarcenariaApp());
}

class Registro {
  final String peca;
  final String madeira;
  final String acabamento;

  const Registro({
    required this.peca,
    required this.madeira,
    required this.acabamento,
  });
}

class MarcenariaApp extends StatelessWidget {
  const MarcenariaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Marcenaria',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
        useMaterial3: true,
      ),
      home: const ListaPage(),
    );
  }
}

class ListaPage extends StatefulWidget {
  const ListaPage({super.key});

  @override
  State<ListaPage> createState() => _ListaPageState();
}

class _ListaPageState extends State<ListaPage> {
  final List<Registro> _registros = [];

  Future<void> _abrirFormulario([int? indice]) async {
    final registro = await Navigator.of(context).push<Registro>(
      MaterialPageRoute<Registro>(
        builder: (_) => FormularioPage(
          registro: indice == null ? null : _registros[indice],
        ),
      ),
    );

    if (!mounted || registro == null) return;

    setState(() {
      if (indice == null) {
        _registros.add(registro);
      } else {
        _registros[indice] = registro;
      }
    });
  }

  void _excluir(int indice) {
    setState(() {
      _registros.removeAt(indice);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Marcenaria')),
      body: _registros.isEmpty
          ? const Center(child: Text('Nenhum registro cadastrado.'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _registros.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, indice) {
                final registro = _registros[indice];
                return ListTile(
                  title: Text(registro.peca),
                  subtitle: Text(
                    'Madeira: ${registro.madeira}\n'
                    'Acabamento: ${registro.acabamento}',
                  ),
                  isThreeLine: true,
                  onTap: () => _abrirFormulario(indice),
                  trailing: IconButton(
                    tooltip: 'Excluir',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _excluir(indice),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Novo registro'),
      ),
    );
  }
}

class FormularioPage extends StatefulWidget {
  final Registro? registro;

  const FormularioPage({super.key, this.registro});

  @override
  State<FormularioPage> createState() => _FormularioPageState();
}

class _FormularioPageState extends State<FormularioPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _peca;
  late final TextEditingController _madeira;
  late final TextEditingController _acabamento;

  @override
  void initState() {
    super.initState();
    _peca = TextEditingController(text: widget.registro?.peca ?? '');
    _madeira = TextEditingController(text: widget.registro?.madeira ?? '');
    _acabamento = TextEditingController(text: widget.registro?.acabamento ?? '');
  }

  @override
  void dispose() {
    _peca.dispose();
    _madeira.dispose();
    _acabamento.dispose();
    super.dispose();
  }

  String? _validar(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Campo obrigatório';
    }
    return null;
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      Registro(
        peca: _peca.text.trim(),
        madeira: _madeira.text.trim(),
        acabamento: _acabamento.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.registro == null ? 'Novo registro' : 'Editar registro'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _peca,
              decoration: const InputDecoration(
                labelText: 'Peça',
                border: OutlineInputBorder(),
              ),
              validator: _validar,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _madeira,
              decoration: const InputDecoration(
                labelText: 'Madeira',
                border: OutlineInputBorder(),
              ),
              validator: _validar,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _acabamento,
              decoration: const InputDecoration(
                labelText: 'Acabamento',
                border: OutlineInputBorder(),
              ),
              validator: _validar,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _salvar,
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
