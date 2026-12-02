
import 'modelo.dart';
import 'cidade.dart';

class Anuncio {
  final int? id;
  final int idModelo;
  final int idCidade;
  final String descricao;
  final double valor;
  final int ano;
  final int km;
  final Modelo? modelo;
  final Cidade? cidade;

  Anuncio({
    this.id,
    required this.idModelo,
    required this.idCidade,
    required this.descricao,
    required this.valor,
    required this.ano,
    required this.km,
    this.modelo,
    this.cidade,
  });

  factory Anuncio.fromJson(Map<String, dynamic> json) {
    return Anuncio(
      id: json['id'],
      idModelo: json['idModelo'] ?? json['modelo']?['id'] ?? 0,
      idCidade: json['idCidade'] ?? json['cidade']?['id'] ?? 0,
      descricao: json['descricao']?.toString() ?? '',
      valor: double.tryParse(json['valor'].toString()) ?? 0.0,
      ano: int.tryParse(json['ano'].toString()) ?? 0,
      km: int.tryParse(json['km'].toString()) ?? 0,
      modelo: json['modelo'] != null
          ? Modelo.fromJson(json['modelo'])
          : null,
      cidade: json['cidade'] != null
          ? Cidade.fromJson(json['cidade'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'idModelo': idModelo,
      'idCidade': idCidade,
      'descricao': descricao,
      'valor': valor,
      'ano': ano,
      'km': km,
    };
  }
}
