import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/atracao.dart';

class AtracaoService {
  // no emulador Android, use: http://10.0.2.2:3000/atracoes
  static const String baseUrl = 'http://localhost:3000/atracoes';

  // busca todas as atracoes na api
  Future<List<Atracao>> listar() async {
    final res = await http.get(Uri.parse(baseUrl));

    if (res.statusCode != 200) {
      throw Exception('Erro ao carregar atracoes (${res.statusCode})');
    }

    final List<dynamic> dados = jsonDecode(res.body);
    return dados
        .map((item) => Atracao.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // cria uma nova atracao na api
  Future<Atracao> criar(Atracao a) async {
    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(a.toJson()),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Erro ao criar atracao (${res.statusCode})');
    }

    return Atracao.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  // atualiza uma atracao existente na api
  Future<Atracao> atualizar(Atracao a) async {
    if (a.apiId == null && a.id == null) {
      throw Exception('Atracao sem id para atualizar');
    }

    final res = await http.put(
      Uri.parse('$baseUrl/${a.endpointId}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(a.toJson()),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Erro ao atualizar atracao (${res.statusCode})');
    }

    return Atracao.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  // exclui uma atracao na api
  Future<void> excluir(Atracao a) async {
    if (a.apiId == null && a.id == null) {
      throw Exception('Atracao sem id para excluir');
    }

    final res = await http.delete(Uri.parse('$baseUrl/${a.endpointId}'));

    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Erro ao excluir atracao (${res.statusCode})');
    }
  }
}
