class LichItem {
  final DateTime ngay;
  final String gioBatDau;      // 'HH:mm:ss'
  final String gioKetThuc;     // 'HH:mm:ss'
  final String tenHoatDong;    // hd.ten_hoat_dong
  final String? kyHieu;        // 'HT' | 'AS' | 'AT' | 'TM' | 'AC'
  final int? idSinhHoat;       // HT: id_bai_giang, AS/AT/TM/AC: id_td

  // Bài giảng (khi HT)
  final int? idBaiGiang;
  final String? tenBaiGiang;
  final String? tomTat;
  final String? tenChuDe;

  // Món ăn (khi AS/AT/TM/AC)
  final int? idMon1;
  final int? idMon2;
  final String? tenMon1;
  final String? tenMon2;

  /// Chuỗi mô tả gộp để hiển thị
  String get hoatDongText {
    if ((kyHieu ?? '') == 'HT') {
      if ((tenBaiGiang ?? '').isNotEmpty) {
        return '$tenHoatDong - $tenBaiGiang';
      }
      return tenHoatDong;
    }
    // Ăn/uống/ngủ: ghép tên món nếu có
    final parts = [tenMon1, tenMon2].where((e) => (e ?? '').isNotEmpty).cast<String>().toList();
    return parts.isEmpty ? tenHoatDong : '$tenHoatDong - ${parts.join(', ')}';
  }

  LichItem({
    required this.ngay,
    required this.gioBatDau,
    required this.gioKetThuc,
    required this.tenHoatDong,
    this.kyHieu,
    this.idSinhHoat,
    this.idBaiGiang,
    this.tenBaiGiang,
    this.tomTat,
    this.tenChuDe,
    this.idMon1,
    this.idMon2,
    this.tenMon1,
    this.tenMon2,
  });
}
