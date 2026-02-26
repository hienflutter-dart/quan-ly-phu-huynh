// lib/pages/lich_sinh_hoat_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/lich_sinh_hoat_provider.dart';
import '../../services/models/lich_sinh_hoat_model.dart';
import '../../widgets/error.dart';

class LichSinhHoatPage extends StatefulWidget {
  final int idLop;
  const LichSinhHoatPage({super.key, required this.idLop});

  @override
  State<LichSinhHoatPage> createState() => _LichSinhHoatPageState();
}

class _LichSinhHoatPageState extends State<LichSinhHoatPage> {
  late DateTime _weekStart; // Thứ 2 của tuần đang xem
  final _hCtrl = ScrollController(); // ngang
  final _vCtrl = ScrollController(); // dọc
  late final LichSinhHoatProvider _provider;

  @override
  void initState() {
    super.initState();
    _weekStart = _startOfWeekMonday(DateTime.now());
    _provider = LichSinhHoatProvider();
    _refresh();
  }

  @override
  void dispose() {
    _hCtrl.dispose();
    _vCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final from = _weekStart;
    final to = _weekStart.add(const Duration(days: 6));
    await _provider.loadLichByLop(widget.idLop, from: from, to: to);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<LichSinhHoatProvider>(
        builder: (context, provider, child) {
          // Gom dữ liệu theo ngày để render theo cột
          final byDate = <String, List<LichItem>>{};
          for (final e in provider.lichs) {
            final d = _localDateOnly(e.ngay);
            final key = _dmy(d);
            (byDate[key] ??= []).add(e);
          }

          final days = List<DateTime>.generate(7, (i) => _weekStart.add(Duration(days: i)));
          final dayKeys = days.map(_dmy).toList(growable: false);
          final weekEnd = _weekStart.add(const Duration(days: 6));

          return Scaffold(
            backgroundColor: Colors.grey[100],
            appBar: AppBar(
              backgroundColor: Colors.pink[300],
              centerTitle: true,
              title: Text('📅 Lịch sinh hoạt', style: GoogleFonts.fredoka(fontSize: 20)),
              actions: [
                IconButton(
                  tooltip: 'Tuần trước',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    setState(() => _weekStart = _weekStart.subtract(const Duration(days: 7)));
                    _refresh();
                  },
                ),
                IconButton(
                  tooltip: 'Chọn ngày',
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _weekStart,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() => _weekStart = _startOfWeekMonday(picked));
                      _refresh();
                    }
                  },
                ),
                IconButton(
                  tooltip: 'Tuần sau',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    setState(() => _weekStart = _weekStart.add(const Duration(days: 7)));
                    _refresh();
                  },
                ),
              ],
            ),

            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Text(
                    "${_thuVN(_weekStart)}, ${_dmy(_weekStart)}  →  ${_thuVN(weekEnd)}, ${_dmy(weekEnd)}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),

                if (provider.loading)
                  const Expanded(child: Center(child: CircularProgressIndicator()))
                else if (provider.error != null)
                  const Expanded(
                    child: Center(
                        child: AppErrorWidget(
                        )
                    ),
                  )
                else
                  Expanded(
                    child: Scrollbar(
                      controller: _hCtrl,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: _hCtrl,
                        scrollDirection: Axis.horizontal,
                        child: Scrollbar(
                          controller: _vCtrl,
                          thumbVisibility: true,
                          notificationPredicate: (n) => n.depth == 1,
                          child: RefreshIndicator(
                            onRefresh: _refresh,
                            child: SingleChildScrollView(
                              controller: _vCtrl,
                              scrollDirection: Axis.vertical,
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: Table(
                                  border: TableBorder.all(color: Colors.grey),
                                  defaultColumnWidth: const FixedColumnWidth(160),
                                  columnWidths: const {0: FixedColumnWidth(95)},
                                  children: [
                                    // Hàng tiêu đề
                                    TableRow(
                                      children: [
                                        _thHeader('Ca học'),
                                        ...days.map((d) => _dayHeader(d)),
                                      ],
                                    ),
                                    // 3 hàng: Sáng / Chiều / Tối
                                    _buildRow('Sáng', dayKeys, byDate),
                                    _buildRow('Chiều', dayKeys, byDate),
                                    _buildRow('Tối', dayKeys, byDate),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ========== Render helpers ==========
  Widget _thHeader(String text) => Container(
    alignment: Alignment.center,
    padding: const EdgeInsets.all(8),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
  );

  Widget _dayHeader(DateTime d) => Container(
    padding: const EdgeInsets.all(8),
    alignment: Alignment.center,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_thuVN(d),
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
        const SizedBox(height: 2),
        Text(_dmy(d),
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );

  TableRow _buildRow(
      String ca,
      List<String> dayKeys,
      Map<String, List<LichItem>> byDate,
      ) {
    return TableRow(
      children: [
        Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.all(8),
          color: Colors.yellow[100],
          child: Text(ca, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        ...dayKeys.map((k) {
          final list = (byDate[k] ?? [])
              .where((e) {
            final h = _hour(e.gioBatDau);
            if (ca == 'Sáng') return h < 12;
            if (ca == 'Chiều') return h >= 12 && h < 18;
            return h >= 18;
          })
              .toList()
            ..sort((a, b) => a.gioBatDau.compareTo(b.gioBatDau));

          if (list.isEmpty) {
            return const SizedBox(width: 160, height: 60);
          }

          return SizedBox(
            width: 160,
            child: Container(
              margin: const EdgeInsets.all(6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _bgForKyHieu(list.first.kyHieu),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: list.map((e) {
                  // >>> ITEM VIEW <<<
                  final isHT = (e.kyHieu ?? '') == 'HT';
                  final isMeal = const {'AS', 'AT', 'TM', 'AC'}.contains(e.kyHieu);

                  // Build dòng mô tả món ăn (nếu có)
                  final monList = [e.tenMon1, e.tenMon2]
                      .where((s) => s != null && s!.trim().isNotEmpty)
                      .cast<String>()
                      .toList();
                  final monText = monList.isNotEmpty ? monList.join(', ') : null;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tiêu đề gộp (đã tự ghép tên bài giảng hoặc món ăn)
                        Text(
                          e.hoatDongText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        // Giờ
                        Text(
                          "⏰ ${_hhmm(e.gioBatDau)} - ${_hhmm(e.gioKetThuc)}",
                          style: const TextStyle(fontSize: 12),
                        ),

                        // Chi tiết HT: bài giảng + chủ đề
                        if (isHT && (e.tenBaiGiang?.isNotEmpty ?? false))
                          Text(
                            "📖 ${e.tenBaiGiang}${(e.tenChuDe?.isNotEmpty ?? false) ? " (${e.tenChuDe})" : ""}",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),

                        // Chi tiết AS/AT/TM/AC: danh sách món
                        if (isMeal && (monText != null))
                          Text(
                            "🍽 $monText",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),

                        const Divider(height: 10, thickness: 1),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          );
        }),
      ],
    );
  }

  // ========== Date / time helpers ==========
  static DateTime _localDateOnly(DateTime dt) {
    final l = dt.isUtc ? dt.toLocal() : dt;
    return DateTime(l.year, l.month, l.day);
  }

  static DateTime _startOfWeekMonday(DateTime d) {
    final local = d;
    final delta = local.weekday - DateTime.monday; // 0 nếu là Thứ 2
    return DateTime(local.year, local.month, local.day)
        .subtract(Duration(days: delta));
  }

  static String _thuVN(DateTime d) {
    switch (d.weekday) {
      case DateTime.monday:
        return "Thứ 2";
      case DateTime.tuesday:
        return "Thứ 3";
      case DateTime.wednesday:
        return "Thứ 4";
      case DateTime.thursday:
        return "Thứ 5";
      case DateTime.friday:
        return "Thứ 6";
      case DateTime.saturday:
        return "Thứ 7";
      case DateTime.sunday:
        return "Chủ nhật";
      default:
        return "";
    }
  }

  static String _dmy(DateTime d) => "${d.day}/${d.month}/${d.year}";

  static int _hour(String hhmm) {
    final parts = hhmm.split(':'); // "HH:mm" hoặc "HH:mm:ss"
    return int.tryParse(parts.first) ?? 0;
  }

  static String _hhmm(String s) {
    final p = s.split(':');
    if (p.length >= 2) {
      return "${p[0].padLeft(2, '0')}:${p[1].padLeft(2, '0')}";
    }
    return s;
  }

  // ========== UI helpers ==========
  Color _bgForKyHieu(String? ky) {
    switch (ky) {
      case 'HT':
        return Colors.blue[100]!;
      case 'AS':
        return Colors.orange[100]!;
      case 'AT':
        return Colors.green[100]!;
      case 'TM':
        return Colors.purple[100]!;
      case 'AC':
        return Colors.teal[100]!;
      default:
        return Colors.blueGrey[100]!;
    }
  }
}
