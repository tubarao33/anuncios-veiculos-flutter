import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cidade.dart';
import '../viewmodels/cidade_viewmodel.dart';

class CidadesPage extends StatefulWidget {
  const CidadesPage({super.key});

  @override
  State<CidadesPage> createState() => _CidadesPageState();
}

class _CidadesPageState extends State<CidadesPage> {
  final buscaController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CidadeViewModel>().listar();
    });
  }

  @override
  void dispose() {
    buscaController.dispose();
    super.dispose();
  }


  Future<void> formulario({Cidade? cidade}) async {
    final vm = context.read<CidadeViewModel>();

    String nome = cidade?.nome ?? '';
    String ddd = cidade?.ddd ?? '';

    final formKey = GlobalKey<FormState>();

    final resultado = await showDialog<Cidade>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            cidade == null
                ? 'Cadastrar Cidade'
                : 'Editar Cidade',
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: nome,
                  decoration: const InputDecoration(
                    labelText: 'Nome da cidade',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (valor) => nome = valor,
                  validator: (valor) {
                    if (valor == null ||
                        valor.trim().isEmpty) {
                      return 'Informe o nome';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                TextFormField(
                  initialValue: ddd,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'DDD',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (valor) => ddd = valor,
                  validator: (valor) {
                    if (valor == null ||
                        !RegExp(r'^\d{2}$')
                            .hasMatch(valor.trim())) {
                      return 'Informe um DDD de 2 dígitos';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancelar'),
            ),

            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) {
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  Cidade(
                    id: cidade?.id,
                    nome: nome.trim(),
                    ddd: ddd.trim(),
                  ),
                );
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );

    if (resultado == null || !mounted) return;

    try {
      if (cidade == null) {
        await vm.cadastrar(resultado);
      } else {
        await vm.alterar(resultado);
      }

      if (!mounted) return;

      buscaController.text = resultado.nome;

      await vm.listar(nome: resultado.nome);

      mensagem('Cidade salva com sucesso!');
    } catch (e) {
      mensagem('Erro ao salvar: $e');
    }
  }

  // Excluir cidade
  Future<void> excluir(Cidade cidade) async {
    final vm = context.read<CidadeViewModel>();

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir Cidade'),
          content: Text(
            'Deseja excluir ${cidade.nome}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    try {
      await vm.excluir(cidade.id!);

      if (!mounted) return;

      buscaController.clear();

      mensagem('Cidade excluída com sucesso!');
    } catch (e) {
      mensagem('Erro ao excluir: $e');
    }
  }

  void mensagem(String texto) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CidadeViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cidades'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              buscaController.clear();
              vm.listar();
            },
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: buscaController,
              decoration: InputDecoration(
                labelText: 'Buscar cidade',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    vm.listar(
                      nome: buscaController.text.trim(),
                    );
                  },
                ),
              ),
              onSubmitted: (valor) {
                vm.listar(nome: valor.trim());
              },
            ),
          ),

          Expanded(
            child: vm.carregando
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : vm.erro != null
                ? Center(child: Text(vm.erro!))
                : vm.cidades.isEmpty
                ? const Center(
              child: Text(
                'Nenhuma cidade encontrada',
              ),
            )
                : ListView.builder(
              itemCount: vm.cidades.length,
              itemBuilder: (context, index) {
                final cidade = vm.cidades[index];

                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: const Icon(
                      Icons.location_city,
                      color: Colors.blue,
                    ),
                    title: Text(cidade.nome),
                    subtitle: Text(
                      'DDD: ${cidade.ddd}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.blue,
                          ),
                          onPressed: () {
                            formulario(cidade: cidade);
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            excluir(cidade);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => formulario(),
        child: const Icon(Icons.add),
      ),
    );
  }
}