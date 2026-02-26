import 'package:flutter/material.dart';
import '../../services/controllers/lop_nang_khieu_service.dart';
import '../../services/models/lop_nang_khieu_model.dart';


class ChonLopNangKhieuPage extends StatefulWidget {
  const ChonLopNangKhieuPage({super.key});

  @override
  State<ChonLopNangKhieuPage> createState() => _ChonLopNangKhieuPageState();
}

class _ChonLopNangKhieuPageState extends State<ChonLopNangKhieuPage> {
  List<LopNangKhieu> lopNKList = [];
  List<int> selectedIds = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final data = await LopNangKhieuService.fetchAll();
      setState(() {
        lopNKList = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print("Lỗi tải dữ liệu: $e");
    }
  }

  void toggleSelection(int id) {
    setState(() {
      if (selectedIds.contains(id)) {
        selectedIds.remove(id);
      } else {
        selectedIds.add(id);
      }
    });
  }

  void saveSelection() {
    Navigator.pop(context, selectedIds);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Xếp lớp học năng khiếu")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Xếp lớp học năng khiếu",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: lopNKList.map((lop) {
                bool isSelected = selectedIds.contains(lop.idLopNk);
                return ChoiceChip(
                  label: Text(lop.tenLopNk),
                  selected: isSelected,
                  selectedColor: Colors.blue,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                  onSelected: (_) => toggleSelection(lop.idLopNk),
                );
              }).toList(),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: saveSelection,
              child: const Text("Lưu"),
            ),
          ],
        ),
      ),
    );
  }
}
