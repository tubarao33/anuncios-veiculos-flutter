class Cidade {
  final int? id;
  final String nome;
  final String ddd;

  Cidade({
    this.id,
    required this.nome,
    required this.ddd,
  });

  factory Cidade.fromJson(Map<String, dynamic> json) {
    return Cidade(
      id: json['id'],
      nome: json['nome'],
      ddd: json['ddd'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nome': nome,
      'ddd': ddd,
    };
  }
}