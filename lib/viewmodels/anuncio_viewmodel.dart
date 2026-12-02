import 'package:flutter/foundation.dart';
import '../models/anuncio.dart';
import '../services/api_service.dart';

class AnuncioViewModel extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Anuncio> anuncios = [];
  bool carregando = false;
  String? erro;

  Future<void> listar({
    int? idModelo,
    int? anoInicial,
    int? anoFinal,
    double? valorMinimo,
    double? valorMaximo,
  }) async {
    carregando = true;
    erro = null;
    notifyListeners();

    try {
      final dados = await _api.listar('anuncios');

      anuncios = dados
          .map((json) => Anuncio.fromJson(json))
          .where((anuncio) {
        return
          (idModelo == null ||
              anuncio.idModelo == idModelo) &&
              (anoInicial == null ||
                  anuncio.ano >= anoInicial) &&
              (anoFinal == null ||
                  anuncio.ano <= anoFinal) &&
              (valorMinimo == null ||
                  anuncio.valor >= valorMinimo) &&
              (valorMaximo == null ||
                  anuncio.valor <= valorMaximo);
      }).toList();

    } catch (e) {
      anuncios = [];
      erro = 'Não foi possível carregar os anúncios.';
    } finally {
      carregando = false;
      notifyListeners();
    }
  }

  Future<void> cadastrar(Anuncio anuncio) async {
    await _api.cadastrar('anuncios', anuncio.toJson());
    await listar();
  }

  Future<void> alterar(Anuncio anuncio) async {
    await _api.alterar(
      'anuncios',
      anuncio.id!,
      anuncio.toJson(),
    );

    await listar();
  }

  Future<void> excluir(int id) async {
    await _api.excluir('anuncios', id);
    await listar();
  }
}