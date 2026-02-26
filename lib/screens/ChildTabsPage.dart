// lib/screens/child_tabs_page.dart
import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/controllers/msg_login_service.dart';
import '../utils/config.dart';
import 'chamsoc/cham_soc_page.dart';
import 'home2.dart';
import 'login_phuhuynh_page/login_phuhuynh.dart';

import 'tre_em/child_detail_page.dart';
import 'camera/camera_rtsp.dart';
import 'cando/candoinfo.dart';
import 'lich_sinh_hoat/lichsinhhoat.dart';
import 'lich_sinh_hoat/nowtre.dart';
import '../services/controllers/tre_em_service.dart';

class ChildBrief {
  final int idTreEm;
  final int idLop;
  const ChildBrief({required this.idTreEm, required this.idLop});

  @override
  bool operator ==(Object other) {
    return other is ChildBrief &&
        other.idTreEm == idTreEm &&
        other.idLop == idLop;
  }

  @override
  int get hashCode => Object.hash(idTreEm, idLop);

  @override
  String toString() => 'ChildBrief($idTreEm, $idLop)';
}

class ChildTabsPage extends StatefulWidget {
  final ChildBrief initial;
  final List<ChildBrief> allChildren;

  const ChildTabsPage({
    super.key,
    required this.initial,
    required this.allChildren,
  });

  @override
  State<ChildTabsPage> createState() => _ChildTabsPageState();
}

class _ChildTabsPageState extends State<ChildTabsPage> {
  late ChildBrief _current;

  // cache tên theo id (để không gọi lại nhiều lần)
  final Map<int, String> _tenTreById = {};
  final Map<int, String> _tenLopByIdLop = {};

  DateTime? _lastCloseSentAt;
  Future<bool> _onWillPop() async {
    // chỉ log khi đã đăng nhập & có profile
    final auth = context.read<AuthProvider>();
    if (auth.profile != null) {
      final now = DateTime.now();
      // debounce ~800ms để tránh double-call
      if (_lastCloseSentAt == null ||
          now.difference(_lastCloseSentAt!).inMilliseconds > 800) {
        _lastCloseSentAt = now;
        try {
          final info = await _collectDeviceInfo();
          await MsgLoginService.update(
            tenTaiKhoan: auth.profile?['ten_tai_khoan']?.toString() ?? '',
            stateMsg: "Close App OR Back Button",
            infoDevice: info,
          );
        } catch (_) {}
      }
    }
    // cho phép thoát màn hình (pop)
    return true;
  }

  Future<String> _collectDeviceInfo() async {
    try {
      final plugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final a = await plugin.androidInfo;
        // VD: "SM-A525F (Android 13, SDK 33, Build RP1A.200720.012)"
        return '${a.model} (Android ${a.version.release}, SDK ${a.version.sdkInt}, Build ${a.id})';
      } else if (Platform.isIOS) {
        final i = await plugin.iosInfo;
        return '${i.utsname.machine} (iOS ${i.systemVersion})';
      }
    } catch (_) {}
    return 'FlutterApp';
  }



  // >>> Đổi BASE_URL cho khớp server của bạn (chỉ dùng cho camera)
  String _lopHocByIdUrl(int id) => '${Config.baseUrl}/lophoc/getlopbytre/$id';

  @override
  void initState() {
    super.initState();
    _current = widget.initial;
    // tải tên cho toàn bộ danh sách ngay khi vào
    _hydrateNamesForList(widget.allChildren);
  }

  @override
  Widget build(BuildContext context) {
    final children = widget.allChildren;

    if (children.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.pink[300],
          title: const Text('Thông tin bé'),
        ),
        body: const Center(
          child: Text('Chưa có danh sách bé để hiển thị.'),
        ),
      );
    }

    if (!children.contains(_current)) {
      _current = children.first;
    }

    return DefaultTabController(
      length: 4,
      child: WillPopScope(
        onWillPop: _onWillPop,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.pink[300],
            titleSpacing: 0,
            title: Row(
              children: [
                const SizedBox(width: 8),
                const Icon(Icons.child_care, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<ChildBrief>(
                      isExpanded: true,
                      value: _findCurrentInList(children),
                      items: children.map((c) {
                        final tenTre = _tenTreById[c.idTreEm];
                        final tenLop = _tenLopByIdLop[c.idLop];
                        return DropdownMenuItem(
                          value: c,
                          child: Text(
                            '${tenTre ?? "Bé #${c.idTreEm}"}  •  ${tenLop ?? "Lớp ${c.idLop}"}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (v) async {
                        if (v == null) return;
                        setState(() => _current = v);
                        // đảm bảo tên của bé vừa chọn đã được nạp
                        await _hydrateOne(v);
                      },
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Đăng xuất',
                onPressed: () async {
                  final auth = context.read<AuthProvider>();
                  await auth.logout();
                  if (!mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginParentPage()),
                        (route) => false,
                  );
                },
              ),
            ],
            bottom: const TabBar(
              tabs: [
                Tab(icon: Icon(Icons.event_note), text: 'Lịch sinh hoạt'),
                Tab(icon: Icon(Icons.schedule), text: 'Đang diễn ra'),
                Tab(icon: Icon(Icons.badge_outlined), text: 'Hồ sơ'),
                Tab(icon: Icon(Icons.grid_view_rounded), text: 'Tiện ích'),
              ],
            ),
          ),

          body: TabBarView(
            children: [
              LichSinhHoatPage(key: ValueKey(_current.idTreEm), idLop: _current.idLop),
              NowActivityPage(key: ValueKey(_current.idTreEm), idLop: _current.idLop),
              ChildDetailPage(key: ValueKey(_current.idTreEm), idTreEm: _current.idTreEm),
              QuickActionsTab(key: ValueKey(_current.idTreEm), idTreEm: _current.idTreEm, idLop: _current.idLop, onOpenCamera: () => _openCamera(context)),
            ],
          ),
        ),
      )
    );
  }

  // Nếu danh sách thay đổi/thứ tự khác, đảm bảo Dropdown nhận đúng instance
  ChildBrief _findCurrentInList(List<ChildBrief> list) {
    return list.firstWhere(
          (c) => c.idTreEm == _current.idTreEm && c.idLop == _current.idLop,
      orElse: () => _current,
    );
  }

  // --- TẢI TÊN TỪ ID ---
  Future<void> _hydrateNamesForList(List<ChildBrief> list) async {
    for (final c in list) {
      await _hydrateOne(c);
    }
  }

  Future<void> _hydrateOne(ChildBrief c) async {
    // nếu đã có tên cho id này thì bỏ qua
    if (_tenTreById.containsKey(c.idTreEm) && _tenLopByIdLop.containsKey(c.idLop)) {
      return;
    }

    try {
      final data = await TreEmService.fetchById(c.idTreEm);
      if (!mounted) return;
      if (data == null) return;

      // Kỳ vọng backend trả các key: ten_day_du, id_lop, ten_lop
      final tenTre = (data['ten_day_du'] ?? data['ten'] ?? '').toString();
      final idLopFromApi = _toInt(data['id_lop']);
      final tenLop = (data['ten_lop'] ?? '').toString();

      setState(() {
        if (tenTre.isNotEmpty) {
          _tenTreById[c.idTreEm] = tenTre;
        }
        if (idLopFromApi != null) {
          // nếu API trả id_lop khác với c.idLop thì vẫn ưu tiên map theo id trong danh sách
          _tenLopByIdLop[idLopFromApi] = tenLop.isNotEmpty ? tenLop : _tenLopByIdLop[idLopFromApi] ?? '';
        }
        // cũng map theo c.idLop hiện tại để chắc chắn dropdown có tên lớp
        if (tenLop.isNotEmpty) {
          _tenLopByIdLop[c.idLop] = tenLop;
        }
      });
    } catch (e) {
      // im lặng, giữ fallback #id
      // debugPrint('hydrate name error: $e');
    }
  }

  int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString());
  }

  Future<void> _openCamera(BuildContext context) async {
    _showLoading(context);
    try {
      final resp = await http
          .get(Uri.parse("${Config.baseUrl}/lophoc/${_current.idLop}"))
          .timeout(const Duration(seconds: 12));

      _safePop(context);

      if (resp.statusCode != 200) {
        _snack(context, 'Lỗi tải lớp: ${resp.statusCode}');
        return;
      }

      final body = jsonDecode(resp.body);
      final rtsp = (body is Map<String, dynamic>) ? body['rtsp']?.toString() : null;

      if (rtsp == null || rtsp.isEmpty) {
        _snack(context, 'Lớp #${_current.idLop} chưa cấu hình RTSP.');
        return;
      }

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SinglePlayerSingleVideoScreen(cameraRTSP: rtsp),
        ),
      );
    } catch (e) {
      _safePop(context);
      _snack(context, 'Không lấy được camera: $e');
    }
  }

  // --- helpers UI ---
  void _showLoading(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
  }

  void _safePop(BuildContext context) {
    final nav = Navigator.of(context, rootNavigator: true);
    if (nav.canPop()) nav.pop();
  }

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
