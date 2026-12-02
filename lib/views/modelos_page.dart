import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/modelo.dart';
import '../viewmodels/modelo_viewmodel.dart';
import '../viewmodels/marca_viewmodel.dart';

class ModelosPage extends StatefulWidget {
  const ModelosPage({super.key});

  @override
  State<ModelosPage> createState() => _ModelosPageState();
}

class _ModelosPageState extends State<ModelosPage> {
  int? filtroMarca;

  final tipos = [
    'SEDAN',
    'HATCH',
    'SUV',
    'CAMIONETE',
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<MarcaViewModel>().listar();
      context.read<ModeloViewModel>().listar();
    });
  }

  // Cadastrar ou editar modelo
  Future<void> formulario({Modelo? modelo}) async {
    final vm = context.read<ModeloViewModel>();
    final marcas = context.read<MarcaViewModel>().marcas
        .where((m) => m.id != null)
        .toList();

    if (marcas.isEmpty) {
      mensagem('Nenhuma marca disponível. Cadastre ou carregue as marcas.');
      return;
    }

    String nome = modelo?.nome ?? '';

    int? idMarca = modelo?.idMarca;

    if (!marcas.any((m) => m.id == idMarca)) {
      idMarca = null;
    }

    String tipo = tipos.contains(modelo?.tipo)
        ? modelo!.tipo
        : 'SEDAN';

    final formKey = GlobalKey<FormState>();

    final resultado = await showDialog<Modelo>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            modelo == null
                ? 'Cadastrar Modelo'
                : 'Editar Modelo',
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: nome,
                    decoration: const InputDecoration(
                      labelText: 'Nome do modelo',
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

                  DropdownButtonFormField<int>(
                    initialValue: idMarca,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Marca',
                      border: OutlineInputBorder(),
                    ),
                    items: marcas.map((marca) {
                      return DropdownMenuItem<int>(
                        value: marca.id,
                        child: Text(marca.nome),
                      );
                    }).toList(),
                    onChanged: (valor) {
                      idMarca = valor;
                    },
                    validator: (valor) {
                      if (valor == null) {
                        return 'Selecione uma marca';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  DropdownButtonFormField<String>(
                    initialValue: tipo,
                    decoration: const InputDecoration(
                      labelText: 'Tipo de veículo',
                      border: OutlineInputBorder(),
                    ),
                    items: tipos.map((t) {
                      return DropdownMenuItem<String>(
                        value: t,
                        child: Text(t),
                      );
                    }).toList(),
                    onChanged: (valor) {
                      if (valor != null) {
                        tipo = valor;
                      }
                    },
                  ),
                ],
              ),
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
                  Modelo(
                    id: modelo?.id,
                    nome: nome.trim(),
                    idMarca: idMarca!,
                    tipo: tipo,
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
      if (modelo == null) {
        await vm.cadastrar(resultado);
      } else {
        await vm.alterar(resultado);
      }

      await vm.listar(idMarca: filtroMarca);

      mensagem('Modelo salvo com sucesso!');
    } catch (e) {
      mensagem('Erro ao salvar: $e');
    }
  }

  // Excluir modelo
  Future<void> excluir(Modelo modelo) async {
    final vm = context.read<ModeloViewModel>();

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir Modelo'),
          content: Text(
            'Deseja excluir ${modelo.nome}?',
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
      await vm.excluir(modelo.id!);
      await vm.listar(idMarca: filtroMarca);

      mensagem('Modelo excluído com sucesso!');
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
    final vm = context.watch<ModeloViewModel>();
    final marcaVm = context.watch<MarcaViewModel>();

    final marcas = marcaVm.marcas
        .where((m) => m.id != null)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modelos'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              marcaVm.listar();
              vm.listar(idMarca: filtroMarca);
            },
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<int>(
              initialValue: marcas.any(
                    (m) => m.id == filtroMarca,
              ) ? filtroMarca : null,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Filtrar por marca',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<int>(
                  value: null,
                  child: Text('Todas as marcas'),
                ),
                ...marcas.map((marca) {
                  return DropdownMenuItem<int>(
                    value: marca.id,
                    child: Text(marca.nome),
                  );
                }),
              ],
              onChanged: (valor) {
                setState(() {
                  filtroMarca = valor;
                });

                vm.listar(idMarca: valor);
              },
            ),
          ),

          if (marcaVm.erro != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(marcaVm.erro!),
            ),

          Expanded(
            child: vm.carregando
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : vm.erro != null
                ? Center(child: Text(vm.erro!))
                : vm.modelos.isEmpty
                ? const Center(
              child: Text(
                'Nenhum modelo encontrado',
              ),
            )
                : ListView.builder(
              itemCount: vm.modelos.length,
              itemBuilder: (context, index) {
                final modelo = vm.modelos[index];

                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: const Icon(
                      Icons.directions_car,
                      color: Colors.blue,
                    ),
                    title: Text(modelo.nome),
                    subtitle: Text(
                      'Marca: ${modelo.marca?.nome ?? modelo.idMarca}\n'
                          'Tipo: ${modelo.tipo}',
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
                            formulario(modelo: modelo);
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            excluir(modelo);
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
        onPressed: marcaVm.carregando
            ? null
            : () => formulario(),
        child: const Icon(Icons.add),
      ),
    );
  }
}