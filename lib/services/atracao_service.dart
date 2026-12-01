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
}
