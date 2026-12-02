import 'package:flutter/foundation.dart';
import '../models/modelo.dart';
import '../services/api_service.dart';

class ModeloViewModel extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Modelo> modelos = [];
  bool carregando = false;
  String? erro;


  Future<void> listar({int? idMarca}) async {
    carregando = true;
    erro = null;
    notifyListeners();

    try {
      final dados = await _api.listar(
        'modelos',
        filtros: {
          if (idMarca != null)
            'marca': idMarca.toString(),
        },
      );

      modelos = dados
          .map((json) => Modelo.fromJson(json))
          .toList();
    } catch (e) {
      erro = e.toString();
    } finally {
      carregando = false;
      notifyListeners();
    }
  }


  Future<void> cadastrar(Modelo modelo) async {
    await _api.cadastrar('modelos', modelo.toJson());
    await listar();
  }


  Future<void> alterar(Modelo modelo) async {
    await _api.alterar(
      'modelos',
      modelo.id!,
      modelo.toJson(),
    );

    await listar();
  }


  Future<void> excluir(int id) async {
    await _api.excluir('modelos', id);
    await listar();
  }
}