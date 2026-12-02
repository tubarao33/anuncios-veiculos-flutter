import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/anuncio.dart';
import '../viewmodels/anuncio_viewmodel.dart';
import '../viewmodels/modelo_viewmodel.dart';
import '../viewmodels/cidade_viewmodel.dart';

class AnunciosPage extends StatefulWidget {
  const AnunciosPage({super.key});

  @override
  State<AnunciosPage> createState() => _AnunciosPageState();
}

class _AnunciosPageState extends State<AnunciosPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<AnuncioViewModel>().listar();
      context.read<ModeloViewModel>().listar();
      context.read<CidadeViewModel>().listar();
    });
  }

  // Cadastrar ou editar anúncio
  Future<void> formulario({Anuncio? anuncio}) async {
    final vm = context.read<AnuncioViewModel>();

    final modelos = context.read<ModeloViewModel>().modelos
        .where((m) => m.id != null)
        .toList();

    final cidades = context.read<CidadeViewModel>().cidades
        .where((c) => c.id != null)
        .toList();

    if (modelos.isEmpty || cidades.isEmpty) {
      mensagem('É necessário ter modelos e cidades cadastrados.');
      return;
    }

    int? idModelo = anuncio?.idModelo;
    int? idCidade = anuncio?.idCidade;

    if (!modelos.any((m) => m.id == idModelo)) {
      idModelo = null;
    }

    if (!cidades.any((c) => c.id == idCidade)) {
      idCidade = null;
    }

    String descricao = anuncio?.descricao ?? '';
    String valor = anuncio?.valor.toString() ?? '';
    String ano = anuncio?.ano.toString() ?? '';
    String km = anuncio?.km.toString() ?? '';

    final formKey = GlobalKey<FormState>();

    final resultado = await showDialog<Anuncio>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            anuncio == null
                ? 'Cadastrar Anúncio'
                : 'Editar Anúncio',
          ),

          content: SizedBox(
            width: 350,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: idModelo,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Modelo',
                        border: OutlineInputBorder(),
                      ),
                      items: modelos.map((modelo) {
                        return DropdownMenuItem<int>(
                          value: modelo.id,
                          child: Text(modelo.nome),
                        );
                      }).toList(),
                      onChanged: (v) => idModelo = v,
                      validator: (v) {
                        return v == null
                            ? 'Selecione um modelo'
                            : null;
                      },
                    ),

                    const SizedBox(height: 12),

                    DropdownButtonFormField<int>(
                      initialValue: idCidade,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Cidade',
                        border: OutlineInputBorder(),
                      ),
                      items: cidades.map((cidade) {
                        return DropdownMenuItem<int>(
                          value: cidade.id,
                          child: Text(cidade.nome),
                        );
                      }).toList(),
                      onChanged: (v) => idCidade = v,
                      validator: (v) {
                        return v == null
                            ? 'Selecione uma cidade'
                            : null;
                      },
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      initialValue: descricao,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Descrição',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) => descricao = v,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Informe a descrição';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      initialValue: valor,
                      keyboardType:
                      const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Valor (R\$)',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) => valor = v,
                      validator: (v) {
                        final numero = double.tryParse(
                          (v ?? '').replaceAll(',', '.'),
                        );

                        if (numero == null ||
                            !numero.isFinite ||
                            numero <= 0) {
                          return 'Informe um valor válido';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      initialValue: ano,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Ano',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) => ano = v,
                      validator: (v) {
                        final numero = int.tryParse(v ?? '');

                        if (numero == null ||
                            numero < 1900 ||
                            numero > DateTime.now().year + 1) {
                          return 'Informe um ano válido';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      initialValue: km,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quilometragem',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) => km = v,
                      validator: (v) {
                        final numero = int.tryParse(v ?? '');

                        if (numero == null || numero < 0) {
                          return 'Informe uma quilometragem válida';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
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
                  Anuncio(
                    id: anuncio?.id,
                    idModelo: idModelo!,
                    idCidade: idCidade!,
                    descricao: descricao.trim(),
                    valor: double.parse(
                      valor.replaceAll(',', '.'),
                    ),
                    ano: int.parse(ano),
                    km: int.parse(km),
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
      if (anuncio == null) {
        await vm.cadastrar(resultado);
      } else {
        await vm.alterar(resultado);
      }

      mensagem('Anúncio salvo com sucesso!');
    } catch (e) {
      mensagem('Erro ao salvar: $e');
    }
  }

  // Excluir anúncio
  Future<void> excluir(Anuncio anuncio) async {
    final vm = context.read<AnuncioViewModel>();

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir Anúncio'),
          content: const Text(
            'Deseja realmente excluir este anúncio?',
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
      await vm.excluir(anuncio.id!);
      mensagem('Anúncio excluído com sucesso!');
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
    final vm = context.watch<AnuncioViewModel>();
    final modeloVm = context.watch<ModeloViewModel>();
    final cidadeVm = context.watch<CidadeViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anúncios'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              vm.listar();
              modeloVm.listar();
              cidadeVm.listar();
            },
          ),
        ],
      ),

      body: vm.carregando
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : vm.erro != null
          ? Center(child: Text(vm.erro!))
          : vm.anuncios.isEmpty
          ? const Center(
        child: Text(
          'Nenhum anúncio cadastrado',
        ),
      )
          : ListView.builder(
        itemCount: vm.anuncios.length,
        itemBuilder: (context, index) {
          final anuncio = vm.anuncios[index];

          return Card(
            margin: const EdgeInsets.all(10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.directions_car,
                        size: 35,
                        color: Colors.blue,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          anuncio.modelo?.nome ??
                              'Modelo ${anuncio.idModelo}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Text(anuncio.descricao),

                  Text('Ano: ${anuncio.ano}'),

                  Text('KM: ${anuncio.km}'),

                  Text(
                    'Cidade: ${anuncio.cidade?.nome ?? anuncio.idCidade}',
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'R\$ ${anuncio.valor.toStringAsFixed(2).replaceAll('.', ',')}',
                    style: const TextStyle(
                      fontSize: 22,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit,
                          color: Colors.blue,
                        ),
                        onPressed: () {
                          formulario(anuncio: anuncio);
                        },
                      ),

                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          excluir(anuncio);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: modeloVm.carregando || cidadeVm.carregando
            ? null
            : () => formulario(),
        child: const Icon(Icons.add),
      ),
    );
  }
}