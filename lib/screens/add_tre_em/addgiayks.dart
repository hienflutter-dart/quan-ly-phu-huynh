import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class GiayKhaiSinhPicker extends StatefulWidget {
  final String? frontBase64;
  final String? backBase64;
  final ValueChanged<PickedGiayKhaiSinh> onChanged;

  const GiayKhaiSinhPicker({
    super.key,
    this.frontBase64,
    this.backBase64,
    required this.onChanged,
  });

  @override
  State<GiayKhaiSinhPicker> createState() => _GiayKhaiSinhPickerState();
}

class _GiayKhaiSinhPickerState extends State<GiayKhaiSinhPicker>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _picker = ImagePicker();
  XFile? _frontFile;
  XFile? _backFile;

  @override
  void initState() {
    super.initState();
    // Nếu cha có base64 thì giữ lại, tránh null khi rebuild
  }

  Future<void> _pick(bool isFront) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Chọn từ thư viện'),
              onTap: () => Navigator.pop(context, 'gallery'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Chụp ảnh'),
              onTap: () => Navigator.pop(context, 'camera'),
            ),
          ],
        ),
      ),
    );
    if (choice == null) return;

    final file = await _picker.pickImage(
      source: choice == 'gallery' ? ImageSource.gallery : ImageSource.camera,
      imageQuality: 90,
    );
    if (file == null) return;

    setState(() {
      if (isFront) _frontFile = file;
      else _backFile = file;
    });

    widget.onChanged(await _toPicked());
  }

  void _clear(bool isFront) async {
    setState(() {
      if (isFront) _frontFile = null;
      else _backFile = null;
    });
    widget.onChanged(await _toPicked());
  }

  Future<PickedGiayKhaiSinh> _toPicked() async {
    Future<String?> toBase64(XFile? f) async {
      if (f == null) return null;
      final bytes = await File(f.path).readAsBytes();
      return base64Encode(bytes);
    }

    return PickedGiayKhaiSinh(
      frontBase64: await toBase64(_frontFile),
      backBase64: await toBase64(_backFile),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        const Text('Giấy khai sinh',
            style: TextStyle(fontWeight: FontWeight.bold)),
        Row(
          children: [
            _tile(
              label: "Chụp ảnh lần 1",
              file: _frontFile,
              fallback: widget.frontBase64,
              onPick: () => _pick(true),
              onClear: () => _clear(true),
            ),
            const SizedBox(width: 12),
            _tile(
              label: "Chụp ảnh lần 2",
              file: _backFile,
              fallback: widget.backBase64,
              onPick: () => _pick(false),
              onClear: () => _clear(false),
            ),
          ],
        ),
      ],
    );
  }

  Widget _tile({
    required String label,
    required XFile? file,
    required String? fallback,
    required VoidCallback onPick,
    required VoidCallback onClear,
  }) {
    Widget? img;
    if (file != null) {
      img = Image.file(File(file.path),
          fit: BoxFit.cover, width: double.infinity, height: double.infinity);
    } else if (fallback != null && fallback.isNotEmpty) {
      img = Image.memory(
        base64Decode(fallback),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    return Expanded(
      child: InkWell(
        onTap: onPick,
        child: Container(
          height: 140,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              Center(
                child: img ??
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_a_photo_outlined, size: 30),
                        Text(label),
                      ],
                    ),
              ),
              if (img != null)
                Positioned(
                  right: 6,
                  top: 6,
                  child: InkWell(
                    onTap: onClear,
                    child: Container(
                      decoration: const BoxDecoration(
                          color: Colors.black54, shape: BoxShape.circle),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 16),
                    ),
                  ),
                )
            ],
          ),
        ),
      ),
    );
  }
}

class PickedGiayKhaiSinh {
  final String? frontBase64;
  final String? backBase64;
  const PickedGiayKhaiSinh({this.frontBase64, this.backBase64});
}
