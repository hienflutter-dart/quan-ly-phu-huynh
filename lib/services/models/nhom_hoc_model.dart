class NhomHoc {
  final int? idNhom;
  final String tenNhom;
  final String ghiChu;
  final int? idLop;

  NhomHoc({
    required this.idNhom,
    required this.tenNhom,
    required this.ghiChu,
    required this.idLop,
  });

  factory NhomHoc.fromJson(Map<String, dynamic> json) {
    return NhomHoc(
      idNhom: json['id_nhom_hoc'] as int,
      tenNhom: json['ten_nhom_hoc'] as String,
      ghiChu: json['ghi_chu'] as String,
      idLop: json['id_lop'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_nhom_hoc': idNhom,
      'ten_nhom_hoc': tenNhom,
      'ghi_chu': ghiChu,
      'id_lop': idLop,
    };
  }
}
