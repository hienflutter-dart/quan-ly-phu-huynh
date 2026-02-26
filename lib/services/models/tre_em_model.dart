class TreEm {
  final int idTreEm;
  final String tenDayDu;
  final String? tenThuongGoi;
  final int? gioiTinh; // 0: nữ, 1: nam
  final String? ngaySinh;
  final String? diaChi;
  final int? trangThai;

  TreEm({
    required this.idTreEm,
    required this.tenDayDu,
    this.tenThuongGoi,
    this.gioiTinh,
    this.ngaySinh,
    this.diaChi,
    this.trangThai,
  });

  factory TreEm.fromJson(Map<String, dynamic> json) {
    return TreEm(
      idTreEm: json['id_tre_em'] is int
          ? json['id_tre_em']
          : int.tryParse(json['id_tre_em'].toString()) ?? 0,
      tenDayDu: json['ten_day_du'] ?? '',
      tenThuongGoi: json['ten_thuong_goi'],
      gioiTinh: json['gioi_tinh'] is int
          ? json['gioi_tinh']
          : int.tryParse(json['gioi_tinh']?.toString() ?? ''),
      ngaySinh: json['ngay_sinh'],
      diaChi: json['dia_chi'],
      trangThai: json['trang_thai'] is int
          ? json['trang_thai']
          : int.tryParse(json['trang_thai']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_tre_em': idTreEm,
      'ten_day_du': tenDayDu,
      'ten_thuong_goi': tenThuongGoi,
      'gioi_tinh': gioiTinh,
      'ngay_sinh': ngaySinh,
      'dia_chi': diaChi,
      'trang_thai': trangThai,
    };
  }
}
