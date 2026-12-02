import 'package:flutter/foundation.dart';
import '../models/cidade.dart';
import '../services/api_service.dart';

class CidadeViewModel extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Cidade> cidades = [];
  bool carregando = false;
  String? erro;


  Future<void> listar({String? nome}) async {
    carregando = true;
    erro = null;
    notifyListeners();

    try {
      final dados = await _api.listar(
        'cidades',
        filtros: {
          if (nome != null && nome.trim().isNotEmpty)
            'nome': nome.trim().toLowerCase(),
        },
      );

      cidades = dados
          .map((json) => Cidade.fromJson(json))
          .toList();


      cidades.sort(
            (a, b) => (b.id ?? 0).compareTo(a.id ?? 0),
      );

    } catch (e) {
      erro = e.toString();
    } finally {
      carregando = false;
      notifyListeners();
    }
  }


  Future<void> cadastrar(Cidade cidade) async {
    await _api.cadastrar('cidades', cidade.toJson());
    await listar();
  }


  Future<void> alterar(Cidade cidade) async {
    await _api.alterar(
      'cidades',
      cidade.id!,
      cidade.toJson(),
    );

    await listar();
  }


  Future<void> excluir(int id) async {
    await _api.excluir('cidades', id);
    await listar();
  }
}