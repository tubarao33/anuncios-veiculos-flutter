import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/marca.dart';
import '../viewmodels/marca_viewmodel.dart';

class MarcasPage extends StatefulWidget {
  const MarcasPage({super.key});

  @override
  State<MarcasPage> createState() => _MarcasPageState();
}

class _MarcasPageState extends State<MarcasPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MarcaViewModel>().listar();
    });
  }

  // Cadastrar ou editar marca
  Future<void> formulario({Marca? marca}) async {
    final vm = context.read<MarcaViewModel>();

    String nomeDigitado = marca?.nome ?? '';

    final nome = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            marca == null
                ? 'Cadastrar Marca'
                : 'Editar Marca',
          ),
          content: TextFormField(
            initialValue: nomeDigitado,
            onChanged: (valor) {
              nomeDigitado = valor;
            },
            decoration: const InputDecoration(
              labelText: 'Nome da marca',
              border: OutlineInputBorder(),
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
                if (nomeDigitado.trim().isEmpty) {
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  nomeDigitado.trim(),
                );
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );

    if (nome == null || !mounted) return;

    try {
      final novaMarca = Marca(
        id: marca?.id,
        nome: nome,
      );

      if (marca == null) {
        await vm.cadastrar(novaMarca);
      } else {
        await vm.alterar(novaMarca);
      }

      mensagem('Marca salva com sucesso!');
    } catch (e) {
      mensagem('Erro ao salvar: $e');
    }
  }

  // Excluir marca
  Future<void> excluir(Marca marca) async {
    final vm = context.read<MarcaViewModel>();

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir marca'),
          content: Text(
            'Deseja excluir ${marca.nome}?',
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
      await vm.excluir(marca.id!);
      mensagem('Marca excluída com sucesso!');
    } catch (e) {
      mensagem('Erro ao excluir: $e');
    }
  }

  // Exibir mensagens
  void mensagem(String texto) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MarcaViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marcas'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => vm.listar(),
          ),
        ],
      ),

      body: vm.carregando
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : vm.erro != null
          ? Center(
        child: Text(vm.erro!),
      )
          : vm.marcas.isEmpty
          ? const Center(
        child: Text(
          'Nenhuma marca cadastrada',
        ),
      )
          : ListView.builder(
        itemCount: vm.marcas.length,
        itemBuilder: (context, index) {
          final marca = vm.marcas[index];

          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              leading: const Icon(
                Icons.directions_car,
                color: Colors.blue,
              ),
              title: Text(marca.nome),
              subtitle: Text(
                'ID: ${marca.id}',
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
                      formulario(marca: marca);
                    },
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                    onPressed: () {
                      excluir(marca);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => formulario(),
        child: const Icon(Icons.add),
      ),
    );
  }
}