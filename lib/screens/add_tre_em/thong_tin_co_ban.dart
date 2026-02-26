import 'package:flutter/material.dart';

class ThongTinCoBan extends StatelessWidget {
  final TextEditingController tenTreController;
  final TextEditingController tenThuongGoiController;
  final int? gioiTinh; // 0 = Nữ, 1 = Nam
  final Function(int?) onGioiTinhChanged;
  final DateTime? ngaySinh;
  final VoidCallback onChonNgaySinh;
  final DateTime? ngayNhapHoc;
  final VoidCallback onChonNgayNhapHoc;
  final TextEditingController diaChiController;

  const ThongTinCoBan({
    required this.tenTreController,
    required this.tenThuongGoiController,
    required this.gioiTinh,
    required this.onGioiTinhChanged,
    required this.ngaySinh,
    required this.onChonNgaySinh,
    required this.ngayNhapHoc,
    required this.onChonNgayNhapHoc,
    required this.diaChiController,
    super.key,
  });

  // ----- helpers -----
  DateTime _onlyDate(DateTime d) => DateTime(d.year, d.month, d.day);

  /// số tuổi (làm tròn xuống) tại ngày [at]
  int _ageInYears(DateTime dob, DateTime at) {
    int years = at.year - dob.year;
    final hadBirthdayThisYear =
        (at.month > dob.month) || (at.month == dob.month && at.day >= dob.day);
    if (!hadBirthdayThisYear) years--;
    return years;
  }

  String _fmt(DateTime? d) {
    if (d == null) return "";
    return "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
  }

  Widget _buildTextField(
      String label,
      TextEditingController controller, {
        TextInputType type = TextInputType.text,
        String? Function(String?)? validator,
        int? maxLength,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        maxLength: maxLength,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator ??
                (value) {
              if (value == null || value.isEmpty) {
                return "Vui lòng nhập $label";
              }
              if (maxLength != null && value.length > maxLength) {
                return "$label không được quá $maxLength ký tự";
              }
              return null;
            },
      ),
    );
  }

  Widget _buildRadioGioiTinh(int value, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<int>(value: value, groupValue: gioiTinh, onChanged: onGioiTinhChanged),
        Text(text),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = _onlyDate(DateTime.now());
    final oneMonthAhead = DateTime(today.year, today.month + 1, today.day);

    // các cờ vi phạm rule
    bool dobInvalid = false;
    String? dobError;
    if (ngaySinh != null) {
      final age = _ageInYears(_onlyDate(ngaySinh!), today);
      if (age < 5) {
        dobInvalid = true;
        dobError = "Bé phải đủ ít nhất 5 tuổi.";
      }
      if (_onlyDate(ngaySinh!).isAfter(today)) {
        dobInvalid = true;
        dobError = "Ngày sinh không được ở tương lai.";
      }
    }

    bool enrollInvalid = false;
    String? enrollError;
    if (ngayNhapHoc != null) {
      final nh = _onlyDate(ngayNhapHoc!);
      if (nh.isAfter(oneMonthAhead)) {
        enrollInvalid = true;
        enrollError = "Ngày nhập học không được quá 1 tháng kể từ hôm nay.";
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text(
            "Thông tin cơ bản",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        _buildTextField("Tên đầy đủ", tenTreController, maxLength: 30),
        _buildTextField("Tên thường gọi", tenThuongGoiController, maxLength: 30),
        _buildTextField("Địa chỉ", diaChiController, maxLength: 120),
        const SizedBox(height: 6),

        // Giới tính
        const Text("Giới tính", style: TextStyle(fontWeight: FontWeight.bold)),
        Row(
          children: [
            _buildRadioGioiTinh(1, "Nam"),
            _buildRadioGioiTinh(0, "Nữ"),
          ],
        ),
        if (gioiTinh == null)
          const Padding(
            padding: EdgeInsets.only(left: 8.0),
            child: Text("Vui lòng chọn giới tính",
                style: TextStyle(color: Colors.red, fontSize: 12)),
          ),

        const SizedBox(height: 10),

        // Ngày sinh
        Row(
          children: [
            Expanded(
              child: Text(
                ngaySinh == null ? "Chưa chọn ngày sinh" : "Ngày sinh: ${_fmt(ngaySinh)}",
              ),
            ),
            TextButton(onPressed: onChonNgaySinh, child: const Text("Chọn ngày sinh")),
          ],
        ),
        if (dobInvalid && dobError != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(dobError!, style: const TextStyle(color: Colors.red)),
          ),

        const SizedBox(height: 10),

        // Ngày nhập học
        Row(
          children: [
            Expanded(
              child: Text(
                ngayNhapHoc == null
                    ? "Ngày nhập học: ${_fmt(today)}"
                    : "Ngày nhập học: ${_fmt(ngayNhapHoc)}",
              ),
            ),
            TextButton(onPressed: onChonNgayNhapHoc, child: const Text("Chọn ngày nhập học")),
          ],
        ),
        if (enrollInvalid && enrollError != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(enrollError!, style: const TextStyle(color: Colors.red)),
          ),
      ],
    );
  }
}
