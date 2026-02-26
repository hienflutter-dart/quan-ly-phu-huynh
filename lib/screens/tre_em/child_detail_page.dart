import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../utils/config.dart';
import '../../widgets/error.dart';

class ChildDetailPage extends StatefulWidget {
  final int idTreEm;
  const ChildDetailPage({super.key, required this.idTreEm});

  @override
  State<ChildDetailPage> createState() => _ChildDetailPageState();
}

class _ChildDetailPageState extends State<ChildDetailPage> {
  Map<String, dynamic>? data;
  bool loading = true;
  String? error;
  bool editing = false;
  final _formKey = GlobalKey<FormState>();


  // Controllers & state cho form
  final _cTenDayDu = TextEditingController();
  final _cTenThuongGoi = TextEditingController();
  final _cDiaChi = TextEditingController();
  final _cTenCha = TextEditingController();
  final _cTenMe = TextEditingController();
  final _cSDT1 = TextEditingController();
  final _cSDT2 = TextEditingController();
  final _cGhiChu = TextEditingController();
  int? _gioiTinh; // 0 Nam, 1 Nữ, 2 Khác
  DateTime? _ngaySinh;
  DateTime? _ngayNhapHoc;
  bool _trangThai = true; // 1 đang học, 0 không hoạt động

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _cTenDayDu.dispose();
    _cTenThuongGoi.dispose();
    _cDiaChi.dispose();
    _cTenCha.dispose();
    _cTenMe.dispose();
    _cSDT1.dispose();
    _cSDT2.dispose();
    _cGhiChu.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final uri = Uri.parse('${Config.baseUrl}/treem/${widget.idTreEm}');
      final resp = await http.get(uri);
      if (resp.statusCode == 200) {
        data = jsonDecode(resp.body) as Map<String, dynamic>;
        _fillFormFromData();
      } else {
        AppErrorWidget(
          onRetry: _fetch,
        );
      }
    } catch (e) {
      AppErrorWidget(
        onRetry: _fetch,
      );
    }
    if (mounted) setState(() => loading = false);
  }

  void _fillFormFromData() {
    final d = data ?? {};
    _cTenDayDu.text = (d['ten_day_du'] ?? '').toString();
    _cTenThuongGoi.text = (d['ten_thuong_goi'] ?? '').toString();
    _cDiaChi.text = (d['dia_chi'] ?? '').toString();
    _cTenCha.text = (d['ten_cha'] ?? '').toString();
    _cTenMe.text = (d['ten_me'] ?? '').toString();
    _cSDT1.text = (d['so_dien_thoai_1'] ?? '').toString();
    _cSDT2.text = (d['so_dien_thoai_2'] ?? '').toString();
    _cGhiChu.text = (d['ghi_chu'] ?? '').toString();

    _gioiTinh = _parseInt(d['gioi_tinh']);
    _trangThai = (d['trang_thai'] == 1 || d['trang_thai'] == '1');

    _ngaySinh = _parseDate(d['ngay_sinh']);
    _ngayNhapHoc = _parseDate(d['ngay_nhap_hoc']);
  }

  int? _parseInt(dynamic v) {
    if (v == null) return null;
    final n = int.tryParse(v.toString());
    return n;
  }

  DateTime? _parseDate(dynamic iso) {
    if (iso == null || iso.toString().isEmpty) return null;
    try {
      final dt = DateTime.parse(iso.toString());
      return dt.isUtc ? dt.toLocal() : dt;
    } catch (_) {
      return null;
    }
  }

  String _fmtDate(DateTime? d) {
    if (d == null) return '—';
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yy = d.year.toString();
    return '$dd/$mm/$yy';
    // khi gửi lên server mình sẽ dùng yyyy-MM-dd
  }

  String _ymd(DateTime? d) {
    if (d == null) return '';
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate({required bool isSinh}) async {
    final init = isSinh ? (_ngaySinh ?? DateTime.now()) : (_ngayNhapHoc ?? DateTime.now());
    final first = DateTime(2000);
    final last = DateTime(2100);
    final picked = await showDatePicker(
      context: context,
      initialDate: init,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) {
      setState(() {
        if (isSinh) {
          _ngaySinh = picked;
        } else {
          _ngayNhapHoc = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final payload = {
      "ten_day_du": _cTenDayDu.text.trim(),
      "ten_thuong_goi": _nullIfEmpty(_cTenThuongGoi.text),
      "gioi_tinh": _gioiTinh,
      "ngay_sinh": _nullIfEmpty(_ymd(_ngaySinh)),
      "dia_chi": _nullIfEmpty(_cDiaChi.text),
      "ten_cha": _nullIfEmpty(_cTenCha.text),
      "ten_me": _nullIfEmpty(_cTenMe.text),
      "so_dien_thoai_1": _cSDT1.text.trim(),
      "so_dien_thoai_2": _nullIfEmpty(_cSDT2.text),
      "ngay_nhap_hoc": _nullIfEmpty(_ymd(_ngayNhapHoc)),
      "trang_thai": _trangThai ? 1 : 0,
      "ghi_chu": _nullIfEmpty(_cGhiChu.text),

      // Các trường không dùng hiện tại -> gửi null để server bỏ qua
      "ma_dinh_danh": null,
      "ten_tai_khoan": null,
      "mat_khau": null,
      "token": null,
      "t_hp": null,
    };

    try {
      final uri = Uri.parse('${Config.baseUrl}/treem/${widget.idTreEm}');
      final resp = await http.put(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (!mounted) return;

      if (resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật thành công')),
        );
        setState(() => editing = false);
        // cập nhật lại data local
        await _fetch();
      } else if (resp.statusCode == 404) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không tìm thấy trẻ em')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi máy chủ: ${resp.statusCode}')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi kết nối: $e')),
      );
    }
  }

  String? _nullIfEmpty(String? s) {
    if (s == null) return null;
    final t = s.trim();
    return t.isEmpty ? null : t;
  }

  String _gioiTinhVN(dynamic v) {
    if (v == 0 || v == '0') return 'Nam';
    if (v == 1 || v == '1') return 'Nữ';
    return 'Khác';
  }

  @override
  Widget build(BuildContext context) {
    final title = data != null && (data!['ten_day_du'] ?? '').toString().isNotEmpty
        ? data!['ten_day_du']
        : 'Bé #${widget.idTreEm}';
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.pink[300],
        actions: [
          if (!loading && error == null)
            IconButton(
              icon: Icon(editing ? Icons.close : Icons.edit),
              onPressed: () => setState(() => editing = !editing),
              tooltip: editing ? 'Hủy' : 'Chỉnh sửa',
            ),
          if (editing)
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _save,
              tooltip: 'Lưu',
            ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _fetch, child: const Text('Thử lại')),
          ],
        ),
      )
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    if (!editing) {
      // View mode như cũ
      final d = data!;
      final tenDayDu = d['ten_day_du'] ?? '';
      final tenThuongGoi = d['ten_thuong_goi'];
      final gioiTinh = _gioiTinhVN(d['gioi_tinh']);
      final ngaySinh = _fmtDate(_parseDate(d['ngay_sinh']));
      final diaChi = d['dia_chi'] ?? '';
      final tenCha = d['ten_cha'] ?? '';
      final tenMe = d['ten_me'] ?? '';
      final sdt1 = d['so_dien_thoai_1'] ?? '';
      final sdt2 = d['so_dien_thoai_2'];
      final ngayNhapHoc = _fmtDate(_parseDate(d['ngay_nhap_hoc']));
      final trangThai = (d['trang_thai'] == 1) ? 'Đang học' : 'Không hoạt động';
      final ghiChu = d['ghi_chu'];

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 36, child: Icon(Icons.child_care, size: 36)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tenDayDu, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    if (tenThuongGoi != null && tenThuongGoi.toString().isNotEmpty)
                      Text('Tên thường gọi: $tenThuongGoi', style: const TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _infoTile('Giới tính', gioiTinh),
          _infoTile('Ngày sinh', ngaySinh),
          _infoTile('Tình trạng', trangThai),
          _infoTile('Ngày nhập học', ngayNhapHoc),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          _infoTile('Địa chỉ', diaChi.isEmpty ? '—' : diaChi),
          _infoTile('Tên cha', tenCha.isEmpty ? '—' : tenCha),
          _infoTile('Tên mẹ', tenMe.isEmpty ? '—' : tenMe),
          _infoTile('SĐT 1', sdt1.isEmpty ? '—' : sdt1),
          _infoTile('SĐT 2', (sdt2 == null || sdt2.toString().isEmpty) ? '—' : sdt2.toString()),
          if (ghiChu != null && ghiChu.toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            _infoTile('Ghi chú', ghiChu),
          ],
        ],
      );
    }

    // Edit mode: Form
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _cTenDayDu,
            decoration: const InputDecoration(labelText: 'Họ tên *'),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Bắt buộc';
              if (v.trim().length > 100) return 'Không quá 100 ký tự';
              return null;
            },
          ),
          TextFormField(
            controller: _cTenThuongGoi,
            decoration: const InputDecoration(labelText: 'Tên thường gọi'),
            validator: (v) {
              if (v != null && v.trim().length > 100) {
                return 'Không quá 100 ký tự';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            value: _gioiTinh,
            decoration: const InputDecoration(labelText: 'Giới tính'),
            items: const [
              DropdownMenuItem(value: 0, child: Text('Nam')),
              DropdownMenuItem(value: 1, child: Text('Nữ')),
            ],
            onChanged: (v) => setState(() => _gioiTinh = v),
          ),
          const SizedBox(height: 8),
          _dateField(
            label: 'Ngày sinh',
            value: _fmtDate(_ngaySinh),
            onTap: () => _pickDate(isSinh: true),
          ),
          Builder(
            builder: (context) {
              if (_ngaySinh != null) {
                final now = DateTime.now();
                final minDate = DateTime(now.year - 5, now.month, now.day);
                if (_ngaySinh!.isAfter(minDate)) {
                  return const Text(
                    'Trẻ phải từ 5 tuổi trở lên',
                    style: TextStyle(color: Colors.red),
                  );
                }
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _cDiaChi,
            decoration: const InputDecoration(labelText: 'Địa chỉ'),
            validator: (v) {
              if (v != null && v.trim().length > 200) {
                return 'Không quá 200 ký tự';
              }
              return null;
            },
          ),
          TextFormField(
            controller: _cTenCha,
            decoration: const InputDecoration(labelText: 'Tên cha *'),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Bắt buộc';
              if (v.trim().length > 100) return 'Không quá 100 ký tự';
              return null;
            },
          ),
          TextFormField(
            controller: _cTenMe,
            decoration: const InputDecoration(labelText: 'Tên mẹ *'),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Bắt buộc';
              if (v.trim().length > 100) return 'Không quá 100 ký tự';
              return null;
            },
          ),
          TextFormField(
            controller: _cSDT1,
            decoration: const InputDecoration(labelText: 'SĐT 1 *'),
            keyboardType: TextInputType.phone,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Bắt buộc';
              final regex = RegExp(r'^(03|05|07|08|09)\d{8}$');
              if (!regex.hasMatch(v.trim())) return 'Số điện thoại không hợp lệ';
              return null;
            },
          ),
          TextFormField(
            controller: _cSDT2,
            decoration: const InputDecoration(labelText: 'SĐT 2'),
            keyboardType: TextInputType.phone,
            validator: (v) {
              if (v != null && v.trim().isNotEmpty) {
                final regex = RegExp(r'^(03|05|07|08|09)\d{8}$');
                if (!regex.hasMatch(v.trim())) return 'Số điện thoại không hợp lệ';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _cGhiChu,
            decoration: const InputDecoration(labelText: 'Ghi chú'),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('Lưu thay đổi'),
          ),
        ],
      ),
    );
  }

  Widget _dateField({required String label, required String value, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        child: Text(value),
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 12),
          Expanded(child: Text(value, textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}
