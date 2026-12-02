import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/anuncio_viewmodel.dart';
import '../viewmodels/modelo_viewmodel.dart';

class BuscaPage extends StatefulWidget {
  const BuscaPage({super.key});

  @override
  State<BuscaPage> createState() => _BuscaPageState();
}

class _BuscaPageState extends State<BuscaPage> {
  int? idModelo;

  final anoInicial = TextEditingController();
  final anoFinal = TextEditingController();
  final valorMinimo = TextEditingController();
  final valorMaximo = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<ModeloViewModel>().listar();
      context.read<AnuncioViewModel>().listar();
    });
  }

  @override
  void dispose() {
    anoInicial.dispose();
    anoFinal.dispose();
    valorMinimo.dispose();
    valorMaximo.dispose();

    super.dispose();
  }

  // Buscar veículos
  void buscar() {
    final inicio = int.tryParse(anoInicial.text);
    final fim = int.tryParse(anoFinal.text);

    final minimo = double.tryParse(
      valorMinimo.text.replaceAll(',', '.'),
    );

    final maximo = double.tryParse(
      valorMaximo.text.replaceAll(',', '.'),
    );

    if ((anoInicial.text.isNotEmpty && inicio == null) ||
        (anoFinal.text.isNotEmpty && fim == null) ||
        (valorMinimo.text.isNotEmpty && minimo == null) ||
        (valorMaximo.text.isNotEmpty && maximo == null)) {
      mensagem('Informe valores numéricos válidos.');
      return;
    }

    if ((inicio != null && inicio <= 0) ||
        (fim != null && fim <= 0) ||
        (minimo != null && (!minimo.isFinite || minimo < 0)) ||
        (maximo != null && (!maximo.isFinite || maximo < 0))) {
      mensagem('Informe anos e valores válidos.');
      return;
    }

    if (inicio != null && fim != null && inicio > fim) {
      mensagem('O ano inicial não pode superar o final.');
      return;
    }

    if (minimo != null && maximo != null && minimo > maximo) {
      mensagem('O valor mínimo não pode superar o máximo.');
      return;
    }

    FocusScope.of(context).unfocus();

    context.read<AnuncioViewModel>().listar(
      idModelo: idModelo,
      anoInicial: inicio,
      anoFinal: fim,
      valorMinimo: minimo,
      valorMaximo: maximo,
    );
  }

  // Limpar filtros
  void limpar() {
    setState(() {
      idModelo = null;

      anoInicial.clear();
      anoFinal.clear();
      valorMinimo.clear();
      valorMaximo.clear();
    });

    context.read<AnuncioViewModel>().listar();
  }

  void mensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  // Campo numérico
  Widget campo(
      String titulo,
      TextEditingController controller,
      ) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
      ),
      decoration: InputDecoration(
        labelText: titulo,
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AnuncioViewModel>();
    final modeloVm = context.watch<ModeloViewModel>();

    final modelos = modeloVm.modelos
        .where((m) => m.id != null)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar Veículos'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Text(
            'Filtros de pesquisa',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          DropdownButtonFormField<int>(
            key: ValueKey(idModelo),
            initialValue: modelos.any(
                  (m) => m.id == idModelo,
            ) ? idModelo : null,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Modelo do veículo',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem<int>(
                value: null,
                child: Text('Todos os modelos'),
              ),
              ...modelos.map((modelo) {
                return DropdownMenuItem<int>(
                  value: modelo.id,
                  child: Text(modelo.nome),
                );
              }),
            ],
            onChanged: (valor) {
              setState(() {
                idModelo = valor;
              });
            },
          ),

          if (modeloVm.carregando)
            const LinearProgressIndicator(),

          if (modeloVm.erro != null)
            Text(modeloVm.erro!),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: campo('Ano inicial', anoInicial),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: campo('Ano final', anoFinal),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: campo('Valor mínimo', valorMinimo),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: campo('Valor máximo', valorMaximo),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: vm.carregando ? null : buscar,
                  icon: const Icon(Icons.search),
                  label: const Text('Buscar'),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: OutlinedButton.icon(
                  onPressed: vm.carregando ? null : limpar,
                  icon: const Icon(Icons.clear),
                  label: const Text('Limpar'),
                ),
              ),
            ],
          ),

          const Divider(height: 30),

          Text(
            'Resultados: ${vm.anuncios.length}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          if (vm.carregando)
            const Center(
              child: CircularProgressIndicator(),
            )

          else if (vm.erro != null)
            Center(
              child: Text(vm.erro!),
            )

          else if (vm.anuncios.isEmpty)
              const Center(
                child: Text('Nenhum veículo encontrado'),
              )

            else
              ...vm.anuncios.map((anuncio) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.directions_car,
                              color: Colors.blue,
                              size: 35,
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                anuncio.modelo?.nome ??
                                    'Modelo ${anuncio.idModelo}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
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

                        const SizedBox(height: 10),

                        Text(
                          'R\$ ${anuncio.valor.toStringAsFixed(2).replaceAll('.', ',')}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
        ],
      ),
    );
  }
}