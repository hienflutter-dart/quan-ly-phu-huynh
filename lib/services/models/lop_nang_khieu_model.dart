class LopNangKhieu {
  final int idLopNk;
  final String tenLopNk;
  final String? ghiChu;

  LopNangKhieu({
    required this.idLopNk,
    required this.tenLopNk,
    this.ghiChu,
  });

  factory LopNangKhieu.fromJson(Map<String, dynamic> json) {
    return LopNangKhieu(
      idLopNk: json['id_lop_nk'] == null
          ? 0
          : int.tryParse(json['id_lop_nk'].toString()) ?? 0,
      tenLopNk: json['ten_lop_nk'] ?? '',
      ghiChu: json['ghi_chu'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_lop_nk': idLopNk,
      'ten_lop_nk': tenLopNk,
      'ghi_chu': ghiChu,
    };
  }
}
