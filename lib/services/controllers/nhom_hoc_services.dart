import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/config.dart';
import '../models/nhom_hoc_model.dart';

class NhomHocService {

  static Future<List<NhomHoc>> fetchByLopId(int idLop) async {
    print('Gọi API: ${Config.baseUrl}/nhomhoc/lop/$idLop');
    final response = await http.get(Uri.parse('${Config.baseUrl}/nhomhoc/by-lop/$idLop'));
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      print('Số nhóm học nhận được: ${data.length}');
      if (data.isEmpty) {
        throw Exception('Không tìm thấy nhóm học cho lớp này');
      }
      return data.map((json) => NhomHoc.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load nhom hoc: ${response.body}');
    }
  }

}