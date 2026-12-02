import 'marca.dart';

class Modelo {
  final int? id;
  final String nome;
  final int? idMarca;
  final String tipo;
  final Marca? marca;

  Modelo({
    this.id,
    required this.nome,
    required this.idMarca,
    required this.tipo,
    this.marca,
  });

  factory Modelo.fromJson(Map<String, dynamic> json) {
    return Modelo(
      id: json['id'],
      nome: json['nome'] ?? '',
      idMarca: json['idMarca'] ?? json['marca']?['id'],
      tipo: json['tipo'] ?? '',
      marca: json['marca'] != null
          ? Marca.fromJson(json['marca'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nome': nome,
      'idMarca': idMarca,
      'tipo': tipo,
    };
  }
}