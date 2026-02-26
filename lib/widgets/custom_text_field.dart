import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType type;
  final String? Function(String?)? validator;

  const CustomTextField(
      this.label,
      this.controller, {
        super.key,
        this.type = TextInputType.text,
        this.validator,
      });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator ??
                (value) =>
            value == null || value.isEmpty ? "Vui lòng nhập $label" : null,
      ),
    );
  }
}

class AppTextStyles {
  /// Style cho nhãn trong QuickActions
  static const quickActionLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Colors.black87,
  );

  /// Style cho tiêu đề lớn
  static const heading = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: Colors.black,
  );

  /// Style cho đoạn mô tả nhỏ
  static const subtitle = TextStyle(
    fontSize: 13,
    color: Colors.grey,
  );

  /// Style cảnh báo
  static const warning = TextStyle(
    fontSize: 14,
    color: Colors.redAccent,
    fontWeight: FontWeight.w500,
  );
}

