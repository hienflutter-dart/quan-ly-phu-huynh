class LopHoc {
  final int idLop;
  final String tenLop;
  final String ghiChu;
  final String rtsp;

  LopHoc({
    required this.idLop,
    required this.tenLop,
    required this.ghiChu,
    required this.rtsp,
  });

  factory LopHoc.fromJson(Map<String, dynamic> json) {
    return LopHoc(
      idLop: json['id_lop'] == null
          ? 0 // nếu null thì gán mặc định 0
          : int.tryParse(json['id_lop'].toString()) ?? 0,
      tenLop: json['ten_lop'] ?? '',
      ghiChu: json['ghi_chu'] ?? '',
      rtsp: json['rtsp'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_lop': idLop,
      'ten_lop': tenLop,
      'ghi_chu': ghiChu,
      'rtsp': rtsp,
    };
  }
}
