import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../services/controllers/msg_login_service.dart';
import '../utils/config.dart';
import 'package:device_info_plus/device_info_plus.dart';

class AuthProvider with ChangeNotifier {
  bool loading = false;
  String? errorMessage;

  Map<String, dynamic>? _profile;
  Map<String, dynamic>? get profile => _profile;




  List<int> treEmIds = [];
  Map<int, int?> lopByTre = {}; // key: id_tre_em -> value: id_lop (có thể null)

  Future<String> collectDeviceInfo() async {
    try {
      final plugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final a = await plugin.androidInfo;
        return '${a.model} (Android ${a.version.release}, SDK ${a.version.sdkInt}, Build ${a.id})';
      } else if (Platform.isIOS) {
        final i = await plugin.iosInfo;
        return '${i.utsname.machine} (iOS ${i.systemVersion})';
      }
    } catch (e) {
      debugPrint("Device info error: $e");
    }
    return 'FlutterApp';
  }


  Future<bool> login({
    required String username,
    required String password,
    required bool rememberMe,
  }) async {
    loading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.parse('${Config.baseUrl}/phuhuynh/login-phu-huynh');
      if (kDebugMode) debugPrint('[LOGIN] POST $url');
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=utf-8'},
        body: jsonEncode({'ten_tai_khoan': username, 'mat_khau': password}),
      );

      if (res.statusCode != 200) {
        final msg = _extractError(res.body) ?? 'HTTP ${res.statusCode}';
        errorMessage = msg;
        loading = false;
        notifyListeners();
        return false;
      }

      final decoded = jsonDecode(res.body);
      if (decoded is! Map || decoded['profile'] is! Map) {
        errorMessage = 'Phản hồi không hợp lệ';
        loading = false;
        notifyListeners();
        return false;
      }

      final profile = Map<String, dynamic>.from(decoded['profile'] as Map);
      _profile = profile;

      final rawIds = profile['list_id_tre_em'];
      final ids = _parseIds(rawIds);
      treEmIds = ids;

      print(treEmIds);
      lopByTre = {};
      await Future.wait(ids.map((id) async {
        final idLop = await _fetchIdLop(id);
        lopByTre[id] = idLop;
      }));

      if (rememberMe) {
        final sp = await SharedPreferences.getInstance();
        await sp.setString('saved_username', username);
      }

      // 👇 GHI LOG ĐĂNG NHẬP (không chặn flow nếu lỗi)
      try {
        final info = await collectDeviceInfo(); // hoặc 'FlutterApp'
        await MsgLoginService.insert(
          idPhuHuynh: _profile?['id_phu_huynh'] as int?,
          tenTaiKhoan: _profile?['ten_tai_khoan']?.toString() ?? username,
          infoDevice: info,
          stateMsg: "Login App",
        );
      } catch (_) {}

      await saveSession(); // lưu phiên

      loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      loading = false;
      notifyListeners();
      return false;
    }
  }


  // ...

  // ===== Lưu sau khi login =====
  Future<void> saveSession() async {
    final sp = await SharedPreferences.getInstance();
    if (_profile != null) {
      sp.setString('profile_json', jsonEncode(_profile));
    }
    sp.setStringList('tre_em_ids', treEmIds.map((e) => e.toString()).toList());
    final lopMap = lopByTre.map((k, v) => MapEntry(k.toString(), v?.toString() ?? ''));
    sp.setString('lop_by_tre_json', jsonEncode(lopMap));

    debugPrint('[SP] Saved profile=${_profile != null}, ids=${treEmIds}, lopByTre=${lopByTre}');

    // 👇 log MsgLogin
    try {
      final info = await collectDeviceInfo();
      await MsgLoginService.insert(
        idPhuHuynh: _profile?['id_phu_huynh'] as int?,
        tenTaiKhoan: _profile?['ten_tai_khoan'] ?? '',
        infoDevice: info,
        stateMsg: "Save Session",
      );
    } catch (_) {}
  }

  Future<void> restoreSession() async {
    final sp = await SharedPreferences.getInstance();

    final profRaw = sp.getString('profile_json');
    if (profRaw != null) {
      _profile = jsonDecode(profRaw);
    }

    final idsRaw = sp.getStringList('tre_em_ids') ?? [];
    treEmIds = idsRaw.map((e) => int.tryParse(e) ?? 0).where((e) => e > 0).toList();

    final mapRaw = sp.getString('lop_by_tre_json');
    if (mapRaw != null) {
      final decoded = jsonDecode(mapRaw);
      if (decoded is Map) {
        lopByTre = decoded.map((k, v) =>
            MapEntry(int.parse(k), v == '' ? null : int.tryParse(v.toString())));
      }
    }

    debugPrint('[SP] Restored profile=${_profile != null}, ids=${treEmIds}, lopByTre=${lopByTre}');
    notifyListeners();

    // 👇 log MsgLogin
    if (_profile != null) {
      try {
        final info = await collectDeviceInfo();
        await MsgLoginService.insert(
          idPhuHuynh: _profile?['id_phu_huynh'] as int?,
          tenTaiKhoan: _profile?['ten_tai_khoan'] ?? '',
          infoDevice: info,
          stateMsg: "Restore Session",
        );
      } catch (_) {}
    }
  }


  Future<void> logout() async {
    // gửi log trước khi xoá profile
    final ten = _profile?['ten_tai_khoan']?.toString();
    if (ten != null && ten.isNotEmpty) {
      try {
        final info = await collectDeviceInfo();
        await MsgLoginService.update(
          tenTaiKhoan: ten,
          stateMsg: "Logout App",
          infoDevice: info,
        );
      } catch (_) {}
    }

    _profile = null;
    treEmIds = [];
    lopByTre = {};
    final sp = await SharedPreferences.getInstance();
    await sp.remove('profile_json');
    await sp.remove('tre_em_ids');
    await sp.remove('lop_by_tre_json');
    await sp.remove('saved_username');
    notifyListeners();
  }



  Future<String?> getSavedUsername() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString('saved_username');
  }

  bool isLoggedIn() {
    return _profile != null;
  }

  String? _extractError(String body) {
    try {
      final m = jsonDecode(body);
      if (m is Map && m['message'] is String) return m['message'];
      if (m is Map && m['error'] is String) return m['error'];
    } catch (_) {}
    return null;
  }

  Future<int?> _fetchIdLop(int idTreEm) async {

    final resp = await http.get(Uri.parse("${Config.baseUrl}/lophoc/getlopbytre/$idTreEm"));
    if (resp.statusCode != 200) {
      throw Exception('HTTP ${resp.statusCode}');
    }

    final body = jsonDecode(resp.body);

    // Hỗ trợ một vài dạng payload phổ biến
    if (body is Map) {
      final raw = body['id_lop'] ?? body['ma_lop'] ?? body['lop']?['id_lop'] ?? body['lop']?['ma_lop'];
      if (raw == null) return null;
      return raw is int ? raw : int.tryParse(raw.toString());
    }
    if (body is List && body.isNotEmpty && body.first is Map) {
      final raw = body.first['id_lop'] ?? body.first['ma_lop'];
      if (raw == null) return null;
      return raw is int ? raw : int.tryParse(raw.toString());
    }

    return null;
  }

  List<int> _parseIds(dynamic raw) {
    if (raw == null) return [];

    // Nếu backend đã trả List -> giữ nguyên
    if (raw is List) {
      return raw
          .map((e) => e is int ? e : int.tryParse(e.toString()))
          .whereType<int>()
          .toSet() // loại trùng
          .toList();
    }

    // Nếu là String
    if (raw is String) {
      final s = raw.trim();
      if (s.isEmpty) return [];

      // Nếu là JSON array dạng "[1,2,3]" -> parse JSON
      if (s.startsWith('[') && s.endsWith(']')) {
        try {
          final v = jsonDecode(s);
          if (v is List) {
            return v
                .map((e) => e is int ? e : int.tryParse(e.toString()))
                .whereType<int>()
                .toSet()
                .toList();
          }
        } catch (_) {
          // nếu JSON hỏng sẽ fallback regex bên dưới
        }
      }

      // Fallback chung: lấy tất cả chuỗi số liên tiếp (hỗ trợ "3|4", "1,2,3", "3 4", "3;4"...)
      final matches = RegExp(r'\d+').allMatches(s);
      return matches
          .map((m) => int.parse(m.group(0)!))
          .toSet()
          .toList();
    }

    // Kiểu khác -> cố gắng ép về String rồi regex
    final s = raw.toString().trim();
    if (s.isEmpty) return [];
    final matches = RegExp(r'\d+').allMatches(s);
    return matches.map((m) => int.parse(m.group(0)!)).toSet().toList();

  }
}
