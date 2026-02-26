import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/config.dart';
import '../models/lop_hoc_model.dart';

class LopHocService {
  static Future<List<LopHoc>> fetchAll() async {
    final res = await http.get(Uri.parse("${Config.baseUrl}/lophoc"));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }

    final decoded = jsonDecode(res.body);

    // API trả về mảng JSON
    if (decoded is! List) {
      throw Exception('Dữ liệu không đúng định dạng List');
    }

    return decoded
        .map((e) => LopHoc.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
