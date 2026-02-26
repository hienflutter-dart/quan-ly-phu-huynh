// lib/services/models/cando.dart
class Cando {
  final int idCanDo;
  final int idTreEm;
  final String tenDayDu;
  final String? tenThuongGoi;
  final DateTime ngayThucHien;
  final double? canNang;
  final double? chieuCao;
  final double? bmi;
  final String? ghiChu;

  Cando({
    required this.idCanDo,
    required this.idTreEm,
    required this.tenDayDu,
    this.tenThuongGoi,
    required this.ngayThucHien,
    this.canNang,
    this.chieuCao,
    this.bmi,
    this.ghiChu,
  });

  factory Cando.fromJson(Map<String, dynamic> j) {
    return Cando(
      idCanDo: j['id_can_do'],
      idTreEm: j['id_tre_em'],
      tenDayDu: j['ten_day_du'] ?? '',
      tenThuongGoi: j['ten_thuong_goi'],
      ngayThucHien: DateTime.tryParse(j['ngay_thuc_hien'] ?? '') ?? DateTime.now(),
      canNang: (j['can_nang'] as num?)?.toDouble(),
      chieuCao: (j['chieu_cao'] as num?)?.toDouble(),
      bmi: (j['bmi'] as num?)?.toDouble(),
      ghiChu: j['ghi_chu'],
    );
  }
}
