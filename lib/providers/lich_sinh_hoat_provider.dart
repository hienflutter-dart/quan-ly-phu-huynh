import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../services/models/lich_sinh_hoat_model.dart';
import '../utils/config.dart';

class LichSinhHoatProvider with ChangeNotifier {
  bool loading = false;
  String? error;
  List<LichItem> lichs = [];

  // ====== CẤU HÌNH SERVER ======


  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  bool _sameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Tải lịch theo lớp. Controller backend hiện trả LIST phẳng:
  /// [{ lsh_ngay, gio_bat_dau, gio_ket_thuc, ten_hoat_dong, id_bai_giang, ten_bai_giang, tom_tat, ten_chu_de }, ...]
  /// Gợi ý: backend chưa lọc theo ngày, nên bên dưới có lọc cục bộ nếu truyền tham số.
  Future<void> loadLichByLop(
      int idLop, {
        DateTime? ngay,        // lọc đúng 1 ngày (client-side)
        DateTime? from,        // lọc khoảng (client-side)
        DateTime? to,
      }) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      // (Controller hiện không cần query, nhưng giữ lại để tương thích tương lai)
      Map<String, String>? q;
      if (ngay != null) q = {'ngay': _fmtDate(ngay)};
      if (from != null && to != null) q = {'from': _fmtDate(from), 'to': _fmtDate(to)};

      final resp = await await http.get(Uri.parse("${Config.baseUrl}/lichsinhhoat/lop/$idLop"));
      if (resp.statusCode != 200) {
        error = 'Lỗi máy chủ: ${resp.statusCode}';
        lichs = [];
        notifyListeners();
        return;
      }

      final decoded = jsonDecode(resp.body);
      final List rows = decoded is List ? decoded : (decoded['items'] ?? []);

      final List<LichItem> tmp = [];
      for (final r in rows) {
        final String ngayStr = (r['lsh_ngay'] ?? r['ngay'] ?? '').toString();
        if (ngayStr.isEmpty) continue;

        DateTime d;
        try {
          d = DateTime.parse(ngayStr);
        } catch (_) {
          continue;
        }

        // Lọc cục bộ (nếu có tham số)
        if (ngay != null && !_sameDate(d, ngay)) continue;
        if (from != null && to != null) {
          final start = DateTime(from.year, from.month, from.day);
          final end = DateTime(to.year, to.month, to.day, 23, 59, 59, 999);
          if (d.isBefore(start) || d.isAfter(end)) continue;
        }

        final gioBatDau   = (r['gio_bat_dau'] ?? '').toString();
        final gioKetThuc  = (r['gio_ket_thuc'] ?? '').toString();
        final tenHoatDong = (r['ten_hoat_dong'] ?? 'Khác').toString();

        // Chú ý: có nơi trả 'ki_hieu', có nơi trả 'ky_hieu' → lấy cả hai
        final kyHieu = (r['ki_hieu'] ?? r['ky_hieu'])?.toString();

        // Bài giảng (HT)
        final int? idBaiGiang = r['id_bai_giang'] is int ? r['id_bai_giang'] as int
            : (r['id_bai_giang'] != null ? int.tryParse(r['id_bai_giang'].toString()) : null);
        final tenBaiGiang = (r['ten_bai_giang']?.toString().trim().isEmpty ?? true) ? null : r['ten_bai_giang'].toString();
        final tomTat      = (r['tom_tat']?.toString().trim().isEmpty ?? true) ? null : r['tom_tat'].toString();
        final tenChuDe    = (r['ten_chu_de']?.toString().trim().isEmpty ?? true) ? null : r['ten_chu_de'].toString();

        // id_sinh_hoat (HT: id_bai_giang; AS/AT/TM/AC: id_td)
        final int? idSinhHoat = r['id_sinh_hoat'] is int ? r['id_sinh_hoat'] as int
            : (r['id_sinh_hoat'] != null ? int.tryParse(r['id_sinh_hoat'].toString()) : null);

        // Món ăn
        int? toIntOrNull(v) => v == null ? null : (v is int ? v : int.tryParse(v.toString()));
        final idMon1   = toIntOrNull(r['id_mon_1']);
        final idMon2   = toIntOrNull(r['id_mon_2']);
        final tenMon1  = (r['ten_mon_1']?.toString().trim().isEmpty ?? true) ? null : r['ten_mon_1'].toString();
        final tenMon2  = (r['ten_mon_2']?.toString().trim().isEmpty ?? true) ? null : r['ten_mon_2'].toString();

        tmp.add(LichItem(
          ngay: d,
          gioBatDau: gioBatDau,
          gioKetThuc: gioKetThuc,
          tenHoatDong: tenHoatDong,
          kyHieu: kyHieu,
          idSinhHoat: idSinhHoat,
          idBaiGiang: idBaiGiang,
          tenBaiGiang: tenBaiGiang,
          tomTat: tomTat,
          tenChuDe: tenChuDe,
          idMon1: idMon1,
          idMon2: idMon2,
          tenMon1: tenMon1,
          tenMon2: tenMon2,
        ));
      }

      tmp.sort((a, b) {
        final c = a.ngay.compareTo(b.ngay);
        if (c != 0) return c;
        return a.gioBatDau.compareTo(b.gioBatDau);
      });

      lichs = tmp;
    } catch (e) {
      error = 'Lỗi kết nối: $e';
      lichs = [];
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}


