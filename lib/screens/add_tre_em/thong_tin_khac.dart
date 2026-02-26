import 'package:flutter/material.dart';

class ThongTinKhac extends StatelessWidget {
  final TextEditingController ghiChuController;

  const ThongTinKhac({
    required this.ghiChuController,
    super.key,
  });

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType type = TextInputType.text,
        String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text(
            "Khác",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        _buildTextField("Ghi chú", ghiChuController, validator: (v) => null),
      ],
    );
  }
}