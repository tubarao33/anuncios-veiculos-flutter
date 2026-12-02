import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'https://argo.td.utfpr.edu.br/anuncios/ws';

  final Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // GET - Listar registros
  Future<List<dynamic>> listar(String recurso, {
    Map<String, String>? filtros,
  }) async {
    final uri = Uri.parse('$baseUrl/$recurso')
        .replace(queryParameters: filtros);

    final resposta = await http.get(
      uri,
      headers: headers,
    );

    verificarResposta(resposta);

    return jsonDecode(
      utf8.decode(resposta.bodyBytes),
    ) as List<dynamic>;
  }

  // GET - Consultar pelo ID
  Future<Map<String, dynamic>> consultar(String recurso,
      int id,) async {
    final resposta = await http.get(
      Uri.parse('$baseUrl/$recurso/$id'),
      headers: headers,
    );

    verificarResposta(resposta);

    return jsonDecode(
      utf8.decode(resposta.bodyBytes),
    ) as Map<String, dynamic>;
  }

  // POST - Cadastrar
  Future<void> cadastrar(String recurso,
      Map<String, dynamic> dados,) async {
    final corpo = Map<String, dynamic>.from(dados);
    corpo.remove('id');

    final resposta = await http.post(
      Uri.parse('$baseUrl/$recurso'),
      headers: headers,
      body: jsonEncode(corpo),
    );

    verificarResposta(resposta);
  }

  // PUT - Alterar
  Future<void> alterar(String recurso,
      int id,
      Map<String, dynamic> dados,) async {
    final corpo = Map<String, dynamic>.from(dados);
    corpo['id'] = id;

    final resposta = await http.put(
      Uri.parse('$baseUrl/$recurso/$id'),
      headers: headers,
      body: jsonEncode(corpo),
    );

    verificarResposta(resposta);
  }

  // DELETE - Excluir
  Future<void> excluir(String recurso,
      int id,) async {
    final resposta = await http.delete(
      Uri.parse('$baseUrl/$recurso/$id'),
      headers: headers,
    );

    verificarResposta(resposta);
  }

  void verificarResposta(http.Response resposta) {
    if (resposta.statusCode >= 500) {
      throw Exception(
        'Servidor indisponível ou falha na consulta. Tente novamente.',
      );
    }

    if (resposta.statusCode < 200 ||
        resposta.statusCode >= 300) {
      throw Exception(
        'Não foi possível realizar a operação. '
            'Código: ${resposta.statusCode}',
      );
    }
  }
}