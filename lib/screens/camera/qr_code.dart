import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrLoginPage extends StatelessWidget {
  const QrLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quét mã QR')),
      body: MobileScanner(
        onDetect: (capture) {
          final barcodes = capture.barcodes;
          if (barcodes.isEmpty) return;
          final code = barcodes.first.rawValue;
          if (code == null) return;

          // Trả kết quả về màn trước
          Navigator.of(context).pop(code);
        },
      ),
    );
  }
}
