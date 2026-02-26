import 'package:flutter/material.dart';
import '../../services/models/lop_hoc_model.dart';
import '../../services/models/nhom_hoc_model.dart';

class XepLopHoc extends StatelessWidget {
  final bool loadingLopHoc;
  final List<LopHoc> lopHocList;
  final int? selectedLopHocId;
  final VoidCallback onChonLopHoc;
  final bool loadingNhomHoc;
  final List<NhomHoc> nhomHocList;
  final int? selectedNhomHocId;   // ✅ chỉ 1 nhóm
  final VoidCallback onChonNhomHoc;

  const XepLopHoc({
    super.key,
    required this.loadingLopHoc,
    required this.lopHocList,
    required this.selectedLopHocId,
    required this.onChonLopHoc,
    required this.loadingNhomHoc,
    required this.nhomHocList,
    required this.selectedNhomHocId,   // ✅ sửa lại tên này
    required this.onChonNhomHoc,
  });


  @override
  Widget build(BuildContext context) {
    final selectedLop = selectedLopHocId != null
        ? lopHocList.firstWhere(
          (lop) => lop.idLop == selectedLopHocId,
      orElse: () => LopHoc(
        idLop: 0,
        tenLop: '',
        ghiChu: '',
        rtsp: '',
      ),
    )
        : null;

    final selectedNhom = selectedNhomHocId != null
        ? nhomHocList.firstWhere(
          (nhom) => nhom.idNhom == selectedNhomHocId,
      orElse: () => NhomHoc(
        idNhom: 0,
        tenNhom: '',
        ghiChu: '',
        idLop: 0,
      ),
    )
        : null;

    final selectedNhomText =
    selectedNhom != null && selectedNhom.tenNhom.isNotEmpty
        ? 'Đã chọn: ${selectedNhom.tenNhom}'
        : 'Chưa chọn nhóm';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Xếp lớp học',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        // Chọn lớp học
        ElevatedButton(
          onPressed: loadingLopHoc ? null : onChonLopHoc,
          child: Text(selectedLop?.tenLop.isNotEmpty == true
              ? selectedLop!.tenLop
              : 'Chọn lớp học'),
        ),

        if (selectedLopHocId != null) ...[
          const SizedBox(height: 8),

          // Chọn nhóm học
          ElevatedButton(
            onPressed: loadingNhomHoc ? null : onChonNhomHoc,
            child: const Text('Chọn nhóm học'),
          ),
          const SizedBox(height: 8),

          // Hiển thị nhóm đã chọn
          Text(selectedNhomText),
        ],

        if (loadingLopHoc || loadingNhomHoc) ...[
          const SizedBox(height: 12),
          const Center(child: CircularProgressIndicator()),
        ],
      ],
    );
  }
}
