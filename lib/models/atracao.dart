class Atracao {
  final int? id;
  final String nome;
  final String categoria;
  final int alturaMinima;

  Atracao({
    this.id,
    required this.nome,
    required this.categoria,
    required this.alturaMinima,
  });

  // monta uma Atracao a partir do json da api
  factory Atracao.fromJson(Map<String, dynamic> json) {
    return Atracao(
      id: json['id'] == null ? null : int.tryParse(json['id'].toString()),
      nome: json['nome'] as String,
      categoria: json['categoria'] as String,
      alturaMinima: int.tryParse(json['alturaMinima'].toString()) ?? 0,
    );
  }

  // converte pra json sem o id (usado no POST e PUT)
  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'categoria': categoria,
      'alturaMinima': alturaMinima,
    };
  }
}
