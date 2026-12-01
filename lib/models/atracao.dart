class Atracao {
  final int? id;
  final String? apiId;
  final String nome;
  final String categoria;
  final int alturaMinima;

  Atracao({
    this.id,
    this.apiId,
    required this.nome,
    required this.categoria,
    required this.alturaMinima,
  });

  String get endpointId => apiId ?? id.toString();

  // monta uma Atracao a partir do json da api
  factory Atracao.fromJson(Map<String, dynamic> json) {
    final rawId = json['id']?.toString();
    return Atracao(
      id: rawId == null ? null : int.tryParse(rawId),
      apiId: rawId,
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
