import 'package:dio/dio.dart';
import '../../utils/config.dart';
import '../models/cham_soc_model.dart';

class ChamSocService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: Config.baseUrl,
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 20),
    headers: {'Content-Type': 'application/json; charset=utf-8'},
    responseType: ResponseType.json,                 // ✅ luôn parse JSON
    validateStatus: (s) => s != null && s < 500,     // ✅ 404 không throw
  ));

  static String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

  // Danh sách (tùy chọn lọc)
  static Future<List<ChamSoc>> list({
    int? lop,
    int? tre,
    DateTime? date,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 200,
  }) async {
    final q = <String, dynamic>{'page': page, 'limit': limit};
    if (lop != null) q['lop'] = lop;
    if (tre != null) q['tre'] = tre;
    if (date != null) q['date'] = _fmt(date);
    if (from != null && to != null) {
      q['from'] = _fmt(from);
      q['to'] = _fmt(to);
    }

    final resp = await _dio.get('/chamsoc', queryParameters: q);

    if (resp.statusCode == 404) return [];

    final data = resp.data;
    if (data is List) {
      return data
          .map((e) => ChamSoc.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    if (data is Map && data['items'] is List) {
      return (data['items'] as List)
          .map((e) => ChamSoc.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }

  /// Lấy 1 bản ghi theo (id_tre_em + date)
  static Future<ChamSoc?> getOneByChildDate({
    required int idTreEm,
    required DateTime date,
  }) async {
    final fmt = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final resp = await _dio.get(
      '/chamsoc', // hoặc '/chamsoc/' nếu router của bạn yêu cầu
      queryParameters: {'tre': idTreEm, 'date': fmt},
    );

    // Debug để kiểm tra nhanh
    // ignore: avoid_print
    print('[ChamSoc] status=${resp.statusCode} type=${resp.data.runtimeType} data=${resp.data}');

    if (resp.statusCode == 404) return null;
    if (resp.statusCode != 200) return null;

    final d = resp.data;

    // API trả object
    if (d is Map<String, dynamic>) {
      return ChamSoc.fromJson(d);
    }
    if (d is Map) {
      return ChamSoc.fromJson(Map<String, dynamic>.from(d));
    }

    // API trả mảng 1 phần tử  ✅ trường hợp của bạn
    if (d is List && d.isNotEmpty) {
      final first = d.first;
      if (first is Map<String, dynamic>) {
        return ChamSoc.fromJson(first);
      }
      if (first is Map) {
        return ChamSoc.fromJson(Map<String, dynamic>.from(first));
      }
    }

    // API trả {items:[...]}
    if (d is Map && d['items'] is List && (d['items'] as List).isNotEmpty) {
      final first = (d['items'] as List).first;
      return ChamSoc.fromJson(Map<String, dynamic>.from(first));
    }

    return null;
  }


  // Upsert 1 bản ghi
  static Future<bool> upsert(ChamSoc record) async {
    final resp = await _dio.post('/chamsoc/upsert', data: record.toJson());
    return resp.statusCode == 200 &&
        resp.data is Map &&
        (resp.data['ok'] == true || resp.data['affectedRows'] != null);
  }

  // Upsert nhiều bản ghi
  static Future<bool> bulkUpsert(List<ChamSoc> items) async {
    final payload = {'items': items.map((e) => e.toJson()).toList()};
    final resp = await _dio.post('/chamsoc/bulk', data: payload);
    return resp.statusCode == 200 &&
        resp.data is Map &&
        (resp.data['ok'] == true);
  }
}
