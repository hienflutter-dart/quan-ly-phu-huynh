import 'package:flutter/material.dart';

class ThongTinPhuHuynh extends StatelessWidget {
  final TextEditingController tenChaController;
  final TextEditingController tenMeController;
  final TextEditingController sdtController;

  const ThongTinPhuHuynh({
    required this.tenChaController,
    required this.tenMeController,
    required this.sdtController,
    super.key,
  });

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
        maxLength: maxLength, // ✅ giới hạn ký tự
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          counterText: "", // ẩn chữ "0/30" bên dưới nếu bạn không muốn
        ),
        validator: validator ??
                (value) {
              if (value == null || value.isEmpty) {
                return "Vui lòng nhập $label";
              }
              if (maxLength != null && value.length > maxLength) {
                return "$label không được vượt quá $maxLength ký tự";
              }
              return null;
            },
      ),
    );
  }

  /// ✅ Hàm kiểm tra số điện thoại Việt Nam
  String? _validateSoDienThoai(String? value) {
    if (value == null || value.isEmpty) {
      return "Vui lòng nhập số điện thoại";
    }
    if (value.length != 10) {
      return "Số điện thoại phải có 10 chữ số";
    }
    final regex = RegExp(r'^(0[3|5|7|8|9])[0-9]{8}$');
    if (!regex.hasMatch(value)) {
      return "Số điện thoại không hợp lệ (VD: 09xxxxxxxx)";
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text(
            "Thông tin phụ huynh",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        _buildTextField("Tên cha", tenChaController, maxLength: 30),
        _buildTextField("Tên mẹ", tenMeController, maxLength: 30),
        _buildTextField(
          "Số điện thoại",
          sdtController,
          type: TextInputType.phone,
          maxLength: 10,
          validator: _validateSoDienThoai,
        ),
      ],
    );
  }
}
