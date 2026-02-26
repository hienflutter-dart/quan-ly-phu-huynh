import 'package:dio/dio.dart';
import '../../utils/config.dart';

class MsgLoginService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: Config.baseUrl, // đổi theo server
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
  ));

  static Future<void> insert({
    required int? idPhuHuynh,
    required String tenTaiKhoan,
    required String infoDevice,
    String stateMsg = "Login App", // "Open App" / "Login App"
  }) async {
    try {
      await _dio.post("/msg-login/insert", data: {
        "id_phu_huynh": idPhuHuynh,
        "ten_tai_khoan": tenTaiKhoan,
        "info_device": infoDevice,
        "state_msg": stateMsg,
      });
    } catch (_) {/* im lặng để không chặn login */}
  }

  static Future<void> update({
    required String tenTaiKhoan,
    String stateMsg = "Logout App", // "Close App OR Pause App" / "Logout App"
    String? infoDevice,
  }) async {
    try {
      await _dio.post("/msg-login/update", data: {
        "ten_tai_khoan": tenTaiKhoan,
        "state_msg": stateMsg,
        "info_device": infoDevice,
      });
    } catch (_) {}
  }
}
