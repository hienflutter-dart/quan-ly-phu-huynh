import 'package:flutter/material.dart';
import '../../services/controllers/lop_hoc_services.dart';
import '../../services/controllers/lop_nang_khieu_service.dart';
import '../../services/controllers/nhom_hoc_services.dart';
import '../../services/controllers/tre_em_service.dart';
import '../../services/models/lop_nang_khieu_model.dart';
import '../../services/models/lop_hoc_model.dart';
import '../../services/models/nhom_hoc_model.dart';
import './thong_tin_co_ban.dart';
import './thong_tin_phu_huynh.dart';
import './thong_tin_khac.dart';
import './xep_lop_nang_khieu.dart';
import './xep_lop_hoc.dart';
import './nutluu.dart';
import 'addgiayks.dart';


class AddTreEmPage1 extends StatefulWidget {
  const AddTreEmPage1({super.key});

  @override
  State<AddTreEmPage1> createState() => _AddTreEmPageState();
}

class _AddTreEmPageState extends State<AddTreEmPage1> {
  final _formKey = GlobalKey<FormState>();

  final _tenTreController = TextEditingController();
  final _tenThuongGoiController = TextEditingController();
  final _tenChaController = TextEditingController();
  final _tenMeController = TextEditingController();
  final _sdtController = TextEditingController();
  final _ghiChuController = TextEditingController();
  final _diaChiController = TextEditingController();

  int? _gioiTinh;
  DateTime? _ngaySinh;
  DateTime? _ngayNhapHoc = DateTime.now();

  String? _imgFront;
  String? _imgBack;
  // NK
  List<int> _selectedLopNK = [];               // chứa maLopNk
  List<LopNangKhieu> _lopNKList = [];
  bool _loadingLopNK = true;

  // Lớp - Nhóm
  List<LopHoc> _lopHocList = [];
  bool _loadingLopHoc = true;
  int? _selectedLopHocId;        // chứa id lớp được chọn

  List<NhomHoc> _nhomHocList = [];
  bool _loadingNhomHoc = false;
  int? _selectedNhomHocId;       // chỉ chứa 1 id nhóm thay vì List<int>
         // chứa maNhom

  @override
  void initState() {
    super.initState();
    _fetchLopNK();
    _fetchLopHoc();
  }

  Future<void> _fetchLopNK() async {
    try {
      final list = await LopNangKhieuService.fetchAll();
      setState(() {
        _lopNKList = list;
        _loadingLopNK = false;
      });
    } catch (e) {
      setState(() => _loadingLopNK = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi tải lớp năng khiếu: $e")),
      );
    }
  }

  Future<void> _fetchLopHoc() async {
    try {
      final list = await LopHocService.fetchAll();
      for (final lop in list) {
        // debug
        // ignore: avoid_print
        print('Lớp: ${lop.tenLop} - maLop: ${lop.idLop}');
      }
      setState(() {
        _lopHocList = list;
        _loadingLopHoc = false;
      });
    } catch (e) {
      setState(() => _loadingLopHoc = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi tải lớp học: $e")),
      );
    }
  }

  Future<void> _fetchNhomHoc(int maLop) async {
    setState(() => _loadingNhomHoc = true);
    try {
      // Service cũng nên đổi tên tham số cho đúng maLop
      final list = await NhomHocService.fetchByLopId(maLop);
      setState(() {
        _nhomHocList = list;
        _loadingNhomHoc = false;
      });
    } catch (e) {
      setState(() => _loadingNhomHoc = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi tải nhóm học: $e")),
      );
    }
  }

  Future<void> _chonNgaySinh() async {
    final today = DateTime.now();
    final maxDob = DateTime(today.year - 5, today.month, today.day); // ≤ hôm nay - 5 năm
    final picked = await showDatePicker(
      context: context,
      initialDate: maxDob,
      firstDate: DateTime(1990),    // tuỳ bạn
      lastDate: maxDob,             // không cho chọn > maxDob
      helpText: 'Chọn ngày sinh (≥ 5 tuổi)',
    );
    if (picked != null) setState(() => _ngaySinh = picked);
  }

  Future<void> _chonNgayNhapHoc() async {
    final today = DateTime.now();
    final maxEnroll = DateTime(today.year, today.month + 1, today.day); // ≤ hôm nay + 1 tháng
    final picked = await showDatePicker(
      context: context,
      initialDate: today.isAfter(maxEnroll) ? maxEnroll : today,
      firstDate: DateTime(2000), // hoặc today nếu bạn không muốn cho chọn quá khứ
      lastDate: maxEnroll,
      helpText: 'Chọn ngày nhập học (≤ 1 tháng tới)',
    );
    if (picked != null) setState(() => _ngayNhapHoc = picked);
  }


  Future<void> _chonLopNangKhieu() async {
    if (_loadingLopNK) return;

    final selectedIds = await showModalBottomSheet<List<int>>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        List<int> tempSelected = List.from(_selectedLopNK);

        return StatefulBuilder(
          builder: (context, setModalState) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.7,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Chọn lớp năng khiếu',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _lopNKList.length,
                      itemBuilder: (context, index) {
                        final lop = _lopNKList[index];
                        final checked = tempSelected.contains(lop.idLopNk);
                        return CheckboxListTile(
                          title: Text(lop.tenLopNk),
                          value: checked,
                          onChanged: (bool? val) {
                            setModalState(() {
                              if (val == true) {
                                tempSelected.add(lop.idLopNk);
                              } else {
                                tempSelected.remove(lop.idLopNk);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context, tempSelected),
                            child: const Text('Chọn'),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );

    if (selectedIds != null) {
      setState(() {
        _selectedLopNK = selectedIds;
      });
    }
  }

  Future<void> _chonLopHoc() async {
    if (_loadingLopHoc) return;

    final selectedId = await showModalBottomSheet<int>(
      context: context,
      builder: (context) {
        return SizedBox(
          height: 300,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Chọn lớp học', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _lopHocList.length,
                  itemBuilder: (context, index) {
                    final lop = _lopHocList[index];
                    return ListTile(
                      title: Text(lop.tenLop),
                      onTap: () {
                        // ignore: avoid_print
                        print('Đã chọn lớp: ${lop.tenLop}, maLop: ${lop.idLop}');
                        Navigator.pop(context, lop.idLop);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selectedId != null && selectedId != _selectedLopHocId) {
      setState(() {
        _selectedLopHocId = selectedId;
        _selectedNhomHocId = null;
      });
      await _fetchNhomHoc(selectedId);
    }
  }

  Future<void> _chonNhomHoc() async {
    if (_loadingNhomHoc || _selectedLopHocId == null) return;

    final selectedId = await showModalBottomSheet<int>(   // đổi <List<int>> thành <int>
      context: context,
      builder: (context) {
        return SizedBox(
          height: 300,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Chọn nhóm học', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _nhomHocList.length,
                  itemBuilder: (context, index) {
                    final nhom = _nhomHocList[index];
                    return ListTile(
                      title: Text(nhom.tenNhom),
                      onTap: () => Navigator.pop(context, nhom.idNhom),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selectedId != null) {
      setState(() => _selectedNhomHocId = selectedId);
    }
  }


  Future<void> _luuTreEm() async {
    if (!_formKey.currentState!.validate() || _gioiTinh == null) return;

    String _fmt(DateTime d) =>
        "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

    final now = DateTime.now();

    final Map<String, dynamic> data = {
      "ten_day_du": _tenTreController.text,
      "ten_thuong_goi": _tenThuongGoiController.text,
      "gioi_tinh": _gioiTinh,
      "ten_cha": _tenChaController.text,
      "ten_me": _tenMeController.text,
      "so_dien_thoai_1": _sdtController.text,
      "dia_chi": _diaChiController.text,
      "ngay_sinh": _ngaySinh != null ? _fmt(_ngaySinh!) : null,
      "ngay_nhap_hoc": _ngayNhapHoc != null ? _fmt(_ngayNhapHoc!) : null,
      "ghi_chu": _ghiChuController.text,
      "img_1": _imgFront, // base64 mặt trước
      "img_4": _imgBack,  // base64 mặt sau
    };

    if (_selectedLopNK.isNotEmpty) {
      data["id_lop_nk"] = _selectedLopNK;
      data["ngay_vao_nk"] = _fmt(now);
    }
    if (_selectedNhomHocId != null) {
      data["id_lop"] = _selectedLopHocId;
      data["id_nhom_hoc"] = _selectedNhomHocId;
      data["ngay_vao"] = _fmt(now);
    }

    try {
      final ok = await TreEmService.insert(data);

      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Thêm trẻ em thành công")),
        );

        // Reset form
        _formKey.currentState?.reset();
        _tenTreController.clear();
        _tenThuongGoiController.clear();
        _tenChaController.clear();
        _tenMeController.clear();
        _sdtController.clear();
        _diaChiController.clear();
        _ghiChuController.clear();

        setState(() {
          _gioiTinh = null;
          _ngaySinh = null;
          _imgFront = null;
          _imgBack = null;
          _selectedLopNK = [];
          _selectedNhomHocId = null;
          _selectedLopHocId = null;
        });

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Không thêm được trẻ em")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Lỗi: $e")));
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Thêm Trẻ Em")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              ThongTinCoBan(
                tenTreController: _tenTreController,
                tenThuongGoiController: _tenThuongGoiController,
                gioiTinh: _gioiTinh, // int? (0 hoặc 1)
                onGioiTinhChanged: (val) => setState(() => _gioiTinh = val),
                ngaySinh: _ngaySinh,
                onChonNgaySinh: _chonNgaySinh,
                diaChiController: _diaChiController,
                ngayNhapHoc: _ngayNhapHoc,
                onChonNgayNhapHoc: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _ngayNhapHoc ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => _ngayNhapHoc = picked);
                  }
                },

              ),
              ThongTinPhuHuynh(
                tenChaController: _tenChaController,
                tenMeController: _tenMeController,
                sdtController: _sdtController,
              ),
              ThongTinKhac(
                ghiChuController: _ghiChuController,
              ),
              XepLopNangKhieu(
                loadingLopNK: _loadingLopNK,
                lopNKList: _lopNKList,
                selectedLopNK: _selectedLopNK,
                onChonLopNangKhieu: _chonLopNangKhieu,
              ),

              GiayKhaiSinhPicker(
                onChanged: (picked) {
                  _imgFront = picked.frontBase64;
                  _imgBack  = picked.backBase64;
                },
              ),
              const SizedBox(height: 8),


              NutLuu(onLuu: _luuTreEm),
            ],
          ),
        ),
      ),
    );
  }
}
