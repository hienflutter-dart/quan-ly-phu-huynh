import 'package:flutter/material.dart';
import '../../services/models/lop_nang_khieu_model.dart';


class XepLopNangKhieu extends StatelessWidget {
  final bool loadingLopNK;
  final List<LopNangKhieu> lopNKList;
  final List<int> selectedLopNK;
  final VoidCallback onChonLopNangKhieu;

  const XepLopNangKhieu({
    required this.loadingLopNK,
    required this.lopNKList,
    required this.selectedLopNK,
    required this.onChonLopNangKhieu,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text(
            "Xếp lớp năng khiếu",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        loadingLopNK
            ? const Center(child: CircularProgressIndicator())
            : InkWell(
          onTap: onChonLopNangKhieu,
          child: InputDecorator(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Chọn lớp năng khiếu',
            ),
            child: Text(
              selectedLopNK.isEmpty
                  ? 'Chưa chọn lớp'
                  : lopNKList
                  .where((e) => selectedLopNK.contains(e.idLopNk))
                  .map((e) => e.tenLopNk)
                  .join(', '),
              style: TextStyle(
                color: selectedLopNK.isEmpty ? Colors.grey[600] : Colors.black,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}