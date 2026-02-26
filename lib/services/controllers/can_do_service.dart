// lib/services/api_controllers/cando_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/config.dart';
import '../models/can_do_model.dart';

class CandoService {

  static Future<Map<String, Cando?>> fetchLatestPair(int idTreEm) async {
    final url = Uri.parse("${Config.baseUrl}/cando/sosanh/$idTreEm");
    final resp = await http.get(url);

    if (resp.statusCode != 200) {
      throw Exception("Lỗi tải cân đo: ${resp.statusCode}");
    }

    final data = jsonDecode(resp.body);
    return {
      "latest": data['latest'] != null ? Cando.fromJson(data['latest']) : null,
      "previous": data['previous'] != null ? Cando.fromJson(data['previous']) : null,
    };
  }
  static Future<List<Cando>> fetchHistory(int idTreEm) async {
    final url = Uri.parse('${Config.baseUrl}/cando/$idTreEm');
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    final list = (jsonDecode(res.body) as List)
        .map((e) => Cando.fromJson(e as Map<String, dynamic>))
        .toList();
    return list;
  }
}
