import 'package:flutter/foundation.dart';
import '../models/marca.dart';
import '../services/api_service.dart';

class MarcaViewModel extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Marca> marcas = [];
  bool carregando = false;
  String? erro;


  Future<void> listar() async {
    carregando = true;
    erro = null;
    notifyListeners();

    try {
      final dados = await _api.listar('marcas');

      marcas = dados
          .map((json) => Marca.fromJson(json))
          .toList();
    } catch (e) {
      erro = e.toString();
    } finally {
      carregando = false;
      notifyListeners();
    }
  }


  Future<void> cadastrar(Marca marca) async {
    await _api.cadastrar('marcas', marca.toJson());
    await listar();
  }


  Future<void> alterar(Marca marca) async {
    await _api.alterar(
      'marcas',
      marca.id!,
      marca.toJson(),
    );

    await listar();
  }


  Future<void> excluir(int id) async {
    await _api.excluir('marcas', id);
    await listar();
  }
}