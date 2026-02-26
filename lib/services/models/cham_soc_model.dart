import 'package:equatable/equatable.dart';

/// Cảm xúc 1..5
enum CamXuc {
  ratXau(1), xau(2), binhThuong(3), tot(4), ratTot(5);
  final int value;
  const CamXuc(this.value);

  static CamXuc fromInt(int? v) {
    final n = (v ?? 3).clamp(1, 5);
    return CamXuc.values.firstWhere((e) => e.value == n);
  }
}

/// Một bản ghi chăm sóc / điểm danh theo ngày cho 1 trẻ
class ChamSoc {
  final int idTreEm;
  final String? tenDayDu;
  final int idLop;
  final DateTime ngay;
  final int csSang;   // 1..5
  final int csChinh;  // 1..5
  final int csXe;     // 1..5
  final CamXuc camXuc;
  final String? ghiChu;

  ChamSoc({
    required this.idTreEm,
    this.tenDayDu,
    required this.idLop,
    required this.ngay,
    required this.csSang,
    required this.csChinh,
    required this.csXe,
    required this.camXuc,
    this.ghiChu,
  });

  factory ChamSoc.fromJson(Map<String, dynamic> json) {
    return ChamSoc(
      idTreEm: json['id_tre_em'] as int,
      tenDayDu: json['ten_day_du'] as String?,
      idLop: json['id_lop'] as int,
      ngay: DateTime.parse(json['ngay_diem_danh']),
      csSang: json['cs_sang'] ?? 3,
      csChinh: json['cs_chinh'] ?? 3,
      csXe: json['cs_xe'] ?? 3,
      camXuc: CamXuc.fromInt(json['cs_cam_xuc'] ?? 3),
      ghiChu: json['cs_text'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    "id_tre_em": idTreEm,
    "ten_day_du": tenDayDu,
    "id_lop": idLop,
    "ngay_diem_danh": ngay.toIso8601String().substring(0, 10),
    "cs_sang": csSang,
    "cs_chinh": csChinh,
    "cs_xe": csXe,
    "cs_cam_xuc": camXuc.value,
    "cs_text": ghiChu ?? "",
  };
}

