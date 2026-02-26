// lib/services/controllers/tre_em_service.dart
import 'package:dio/dio.dart';

import '../../utils/config.dart';

class TreEmService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: Config.baseUrl, // đổi đúng server của bạn
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 20),
  ));

  /// Thêm trẻ (gửi JSON, có thể kèm base64 ảnh giấy khai sinh)
  static Future<bool> insert(Map<String, dynamic> data) async {
    try {
      final resp = await _dio.post("/treem/insert", data: data);
      return resp.statusCode == 200;
    } catch (e) {
      print("TreEmService.insert error: $e");
      return false;
    }
  }

  /// Lấy danh sách trẻ
  static Future<List<dynamic>> fetchAll() async {
    try {
      final resp = await _dio.get("/treem");
      if (resp.statusCode == 200) {
        return resp.data as List<dynamic>;
      }
    } catch (e) {
      print("TreEmService.fetchAll error: $e");
    }
    return [];
  }

  /// Lấy chi tiết 1 trẻ theo id
  static Future<Map<String, dynamic>?> fetchById(int id) async {
    try {
      final resp = await _dio.get("/treem/$id");
      if (resp.statusCode == 200) {
        return resp.data as Map<String, dynamic>;
      }
    } catch (e) {
      print("TreEmService.fetchById error: $e");
    }
    return null;
  }

  /// Xoá trẻ
  static Future<bool> delete(int id) async {
    try {
      final resp = await _dio.delete("/treem/$id");
      return resp.statusCode == 200;
    } catch (e) {
      print("TreEmService.delete error: $e");
      return false;
    }
  }
}
