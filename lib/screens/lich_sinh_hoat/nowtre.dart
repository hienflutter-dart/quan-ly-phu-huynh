// lib/pages/now_activity_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/lich_sinh_hoat_provider.dart';

class NowActivityPage extends StatefulWidget {
  final int idLop;
  const NowActivityPage({super.key, required this.idLop});

  @override
  State<NowActivityPage> createState() => _NowActivityPageState();
}

class _NowActivityPageState extends State<NowActivityPage> {
  late final LichSinhHoatProvider _provider;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _provider = LichSinhHoatProvider();
    _loadToday();

    // Cập nhật UI mỗi 30s (không gọi API lại)
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _provider.dispose();
    super.dispose();
  }

  Future<void> _loadToday() async {
    await _provider.loadLichByLop(widget.idLop, ngay: DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<LichSinhHoatProvider>(
        builder: (context, p, _) {
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);

          // Lọc các slot hôm nay, map sang NowSlot (kèm kyHieu & món ăn)
          final itemsToday = p.lichs.where((e) {
            final d = e.ngay.isUtc ? e.ngay.toLocal() : e.ngay;
            final only = DateTime(d.year, d.month, d.day);
            return only == today;
          }).map((e) {
            final start = _combineDateTime(today, e.gioBatDau);
            final end   = _combineDateTime(today, e.gioKetThuc);

            final monList = [e.tenMon1, e.tenMon2]
                .where((s) => s != null && s!.trim().isNotEmpty)
                .cast<String>()
                .toList();

            return NowSlot(
              start: start,
              end: end,
              title: e.hoatDongText, // đã tự ghép đúng HT hoặc món ăn
              kyHieu: e.kyHieu,
              baiGiang: e.tenBaiGiang,
              chuDe: e.tenChuDe ?? e.tomTat,
              monText: monList.isEmpty ? null : monList.join(', '),
            );
          }).toList()
            ..sort((a, b) => a.start.compareTo(b.start));

          final status = calcNowStatus(now, itemsToday);

          return Scaffold(
            appBar: AppBar(
              title: const Text('Hoạt động hiện tại'),
              backgroundColor: Colors.pink[300],
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadToday,
                  tooltip: 'Tải lại',
                ),
              ],
            ),
            body: p.loading
                ? const Center(child: CircularProgressIndicator())
                : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StatusCard(status: status, now: now),
                  const SizedBox(height: 16),
                  const Text(
                    'Lịch hôm nay',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _loadToday,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: itemsToday.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final s = itemsToday[i];
                          final running = !now.isBefore(s.start) && now.isBefore(s.end);
                          final isHT = s.kyHieu == 'HT';
                          final isMeal = const {'AS','AT','TM','AC'}.contains(s.kyHieu);

                          return ListTile(
                            leading: Icon(
                              running ? Icons.play_circle_fill : Icons.schedule,
                              color: running ? Colors.green : Colors.grey,
                            ),
                            title: Text(s.title),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("${hhmm(s.start)} - ${hhmm(s.end)}"),
                                if (isHT && (s.baiGiang ?? '').isNotEmpty)
                                  Text(
                                    "📖 ${s.baiGiang}"
                                        "${(s.chuDe ?? '').isNotEmpty ? " (${s.chuDe})" : ""}",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                if (isMeal && (s.monText ?? '').isNotEmpty)
                                  Text(
                                    "🍽 ${s.monText}",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              ],
                            ),
                            tileColor: _bgForKyHieu(s.kyHieu),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------- Helpers ----------
  static String hhmm(DateTime d) =>
      "${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}";

  static DateTime _combineDateTime(DateTime day, String hhmm) {
    final parts = hhmm.split(':');
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts.length > 1 ? parts[1] : "0") ?? 0;
    final s = int.tryParse(parts.length > 2 ? parts[2] : "0") ?? 0;
    return DateTime(day.year, day.month, day.day, h, m, s);
  }

  Color _bgForKyHieu(String? ky) {
    switch (ky) {
      case 'HT':
        return Colors.blue[50]!;
      case 'AS':
        return Colors.orange[50]!;
      case 'AT':
        return Colors.green[50]!;
      case 'TM':
        return Colors.purple[50]!;
      case 'AC':
        return Colors.teal[50]!;
      default:
        return Colors.grey[100]!;
    }
  }
}

// ====== Models & logic (PUBLIC) ======

enum NowKind { running, upcoming, none }

class NowSlot {
  final DateTime start;
  final DateTime end;
  final String title;    // đã ghép đúng (HT: + tên bài giảng, Meal: + tên món)
  final String? kyHieu;  // 'HT' | 'AS' | 'AT' | 'TM' | 'AC'
  final String? baiGiang;
  final String? chuDe;
  final String? monText;

  const NowSlot({
    required this.start,
    required this.end,
    required this.title,
    this.kyHieu,
    this.baiGiang,
    this.chuDe,
    this.monText,
  });
}

class NowStatus {
  final NowKind kind;
  final String message;
  final NowSlot? slot;
  final Duration? remain;

  const NowStatus(this.kind, this.message, this.slot, this.remain);

  factory NowStatus.running(String msg, NowSlot s, Duration remain) =>
      NowStatus(NowKind.running, msg, s, remain);

  factory NowStatus.upcoming(String msg, NowSlot s, Duration remain) =>
      NowStatus(NowKind.upcoming, msg, s, remain);

  factory NowStatus.none(String msg) =>
      NowStatus(NowKind.none, msg, null, null);
}

NowStatus calcNowStatus(DateTime now, List<NowSlot> slots) {
  if (slots.isEmpty) {
    return NowStatus.none("Hôm nay không có lịch sinh hoạt cho lớp này.");
  }

  // Đang diễn ra?
  for (final s in slots) {
    if (!now.isBefore(s.start) && now.isBefore(s.end)) {
      final remain = s.end.difference(now);
      return NowStatus.running(_runningMsg(s), s, remain);
    }
  }

  // Sắp tới?
  for (final s in slots) {
    if (now.isBefore(s.start)) {
      final wait = s.start.difference(now);
      return NowStatus.upcoming("Sắp tới: ${s.title} lúc ${hhmm(s.start)}", s, wait);
    }
  }

  final last = slots.last;
  return NowStatus.none("Hôm nay đã hết lịch (kết thúc ${hhmm(last.end)}).");
}

// ---------- Status helpers ----------
String _runningMsg(NowSlot s) {
  final isHT = s.kyHieu == 'HT';
  final isMeal = const {'AS','AT','TM','AC'}.contains(s.kyHieu);
  if (isHT && (s.baiGiang ?? '').isNotEmpty) {
    return "Bé đang học: ${s.baiGiang}${(s.chuDe ?? '').isNotEmpty ? " (${s.chuDe})" : ""}";
  }
  if (isMeal && (s.monText ?? '').isNotEmpty) {
    return "Bé đang ${_viName(s.kyHieu)}: ${s.monText}";
  }
  // fallback: dùng title đã ghép
  return "Bé đang ${s.title.toLowerCase()}";
}

String _viName(String? ky) {
  switch (ky) {
    case 'AS':
      return 'ăn sáng';
    case 'AT':
      return 'ăn trưa';
    case 'TM':
      return 'ăn nhẹ';
    case 'AC':
      return 'ăn chiều';
    case 'HT':
      return 'học tập';
    default:
      return 'sinh hoạt';
  }
}

String hhmm(DateTime d) {
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

class StatusCard extends StatelessWidget {
  final NowStatus status;
  final DateTime now;
  const StatusCard({super.key, required this.status, required this.now});

  @override
  Widget build(BuildContext context) {
    Color bg;
    IconData ic;
    switch (status.kind) {
      case NowKind.running:
        bg = Colors.green.shade100;
        ic = Icons.check_circle;
        break;
      case NowKind.upcoming:
        bg = Colors.amber.shade100;
        ic = Icons.access_time;
        break;
      case NowKind.none:
      default:
        bg = Colors.grey.shade200;
        ic = Icons.info_outline;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ic, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(status.message,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 6),
                Text("Bây giờ: ${_hhmm(now)}"),
                if (status.kind == NowKind.running && status.remain != null)
                  Text("Còn lại: ${_human(status.remain!)}"),
                if (status.kind == NowKind.upcoming && status.remain != null)
                  Text("Còn ${_human(status.remain!)} nữa bắt đầu"),
                if ((status.slot?.kyHieu ?? '') == 'HT' &&
                    (status.slot?.baiGiang ?? '').isNotEmpty)
                  Text("📖 ${status.slot!.baiGiang}"
                      "${(status.slot!.chuDe ?? '').isNotEmpty ? " (${status.slot!.chuDe})" : ""}"),
                if (const {'AS','AT','TM','AC'}.contains(status.slot?.kyHieu) &&
                    (status.slot?.monText ?? '').isNotEmpty)
                  Text("🍽 ${status.slot!.monText}"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _hhmm(DateTime d) =>
      "${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}";

  static String _human(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h > 0) return "$h giờ $m phút";
    return "$m phút";
  }
}
