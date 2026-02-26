import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/config.dart';
import '../models/lop_nang_khieu_model.dart';

class LopNangKhieuService {
  static Future<List<LopNangKhieu>> fetchAll() async {
    final response = await http.get(Uri.parse("${Config.baseUrl}/tc_lopnk"));
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => LopNangKhieu.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load lớp năng khiếu");
    }
  }
}
