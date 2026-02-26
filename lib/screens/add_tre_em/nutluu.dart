import 'package:flutter/material.dart';

class NutLuu extends StatelessWidget {
  final VoidCallback? onLuu;
  final bool isLoading;

  const NutLuu({super.key, required this.onLuu, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: ElevatedButton(
        onPressed: onLuu,
        child: isLoading
            ? const SizedBox(
          height: 20, width: 20,
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
        )
            : const Text("Lưu"),
      ),
    );
  }
}
