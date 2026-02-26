import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../providers/lich_sinh_hoat_provider.dart';
import '../../services/models/lich_sinh_hoat_model.dart';
import '../../widgets/error.dart';


class LichSinhHoatWeekCardsNobackGround extends StatefulWidget {
  final int idLop;
  const LichSinhHoatWeekCardsNobackGround({super.key, required this.idLop});

  @override
  State<LichSinhHoatWeekCardsNobackGround> createState() =>
      _LichSinhHoatWeekCardsNobackGroundState();
}

class _LichSinhHoatWeekCardsNobackGroundState extends State<LichSinhHoatWeekCardsNobackGround> {
  late DateTime _weekStart; // Monday
  late final LichSinhHoatProvider _provider;
  final _pageCtrl = PageController(); // vertical

  @override
  void initState() {
    super.initState();
    _weekStart = _mondayOf(DateTime.now());
    _provider = LichSinhHoatProvider();
    _refresh();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final from = _weekStart;
    final to = _weekStart.add(const Duration(days: 6));
    await _provider.loadLichByLop(widget.idLop, from: from, to: to);
  }

  @override
  Widget build(BuildContext context) {
    final days = List<DateTime>.generate(
      7,
      (i) => _weekStart.add(Duration(days: i)),
    );
    final weekEnd = _weekStart.add(const Duration(days: 6));

    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<LichSinhHoatProvider>(
        builder: (context, p, _) {
          // group by day string key
          final byDate = <String, List<LichItem>>{};
          for (final e in p.lichs) {
            final d = DateTime(e.ngay.year, e.ngay.month, e.ngay.day);
            (byDate[_key(d)] ??= []).add(e);
          }

          return Scaffold(
            backgroundColor: const Color(0xFFF5F6FA),
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_monthName(_weekStart)} ${_weekStart.year}',
                    style: GoogleFonts.inter(
                      textStyle: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                  Text(
                    '${_fmtRange(_weekStart)} → ${_fmtRange(weekEnd)}',
                    style: GoogleFonts.fredoka(
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              centerTitle: false,
              leading: IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  setState(
                    () => _weekStart = _weekStart.subtract(
                      const Duration(days: 7),
                    ),
                  );
                  _refresh();
                },
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.calendar_today_outlined),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _weekStart,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() => _weekStart = _mondayOf(picked));
                      _refresh();
                      _pageCtrl.jumpToPage(0);
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    setState(
                      () =>
                          _weekStart = _weekStart.add(const Duration(days: 7)),
                    );
                    _refresh();
                    _pageCtrl.jumpToPage(0);
                  },
                ),
              ],
            ),

            body: p.loading
                ? const Center(child: CircularProgressIndicator())
                : p.error != null
                ? const AppErrorWidget( )
                : RefreshIndicator(
                    onRefresh: _refresh,
                    child: PageView.builder(
                      controller: _pageCtrl,
                      scrollDirection: Axis.vertical,
                      itemCount: days.length,
                      itemBuilder: (context, index) {
                        final d = days[index];
                        final items = (byDate[_key(d)] ?? [])
                          ..sort((a, b) => a.gioBatDau.compareTo(b.gioBatDau));
                        return _DayCard(date: d, items: items);
                      },
                    ),
                  ),
          );
        },
      ),
    );
  }

  // helpers
  static DateTime _mondayOf(DateTime dt) => DateTime(
    dt.year,
    dt.month,
    dt.day,
  ).subtract(Duration(days: (dt.weekday - DateTime.monday)));

  static String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';

  static String _fmtRange(DateTime d) => '${d.day}/${d.month}';

  static String _monthName(DateTime d) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return m[d.month - 1];
  }
}

class _DayCard extends StatelessWidget {
  final DateTime date;
  final List<LichItem> items;
  const _DayCard({required this.date, required this.items});

  @override
  Widget build(BuildContext context) {
    final bySession = _splitBySession(items);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header: Thứ + ngày
          Row(
            children: [
              Text(
                _thuVN(date),
                style: GoogleFonts.fredoka(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${date.day} ${_monthText(date)}',
                style: const TextStyle(fontSize: 16, color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 3 session cards
          _SessionCard(
            title: 'Sáng',
            color: const Color(0xFFE7F3FF),
            items: bySession['Sáng']!,
          ),
          const SizedBox(height: 10),
          _SessionCard(
            title: 'Chiều',
            color: const Color(0xFFF0E9FF),
            items: bySession['Chiều']!,
          ),
          const SizedBox(height: 10),
          _SessionCard(
            title: 'Tối',
            color: const Color(0xFFFFF2E7),
            items: bySession['Tối']!,
          ),
        ],
      ),
    );
  }

  static Map<String, List<LichItem>> _splitBySession(List<LichItem> src) {
    int _hour(String hhmm) => int.tryParse(hhmm.split(':').first) ?? 0;
    final map = {
      'Sáng': <LichItem>[],
      'Chiều': <LichItem>[],
      'Tối': <LichItem>[],
    };
    for (final e in src) {
      final h = _hour(e.gioBatDau);
      if (h < 12) {
        map['Sáng']!.add(e);
      } else if (h < 18) {
        map['Chiều']!.add(e);
      } else {
        map['Tối']!.add(e);
      }
    }
    return map;
  }

  static String _thuVN(DateTime d) {
    const map = {
      DateTime.monday: 'Mon',
      DateTime.tuesday: 'Tue',
      DateTime.wednesday: 'Wed',
      DateTime.thursday: 'Thu',
      DateTime.friday: 'Fri',
      DateTime.saturday: 'Sat',
      DateTime.sunday: 'Sun',
    };
    return map[d.weekday] ?? '';
  }

  static String _monthText(DateTime d) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return m[d.month - 1];
  }
}

class _SessionCard extends StatelessWidget {
  final String title;
  final Color color;
  final List<LichItem> items;

  const _SessionCard({
    required this.title,
    required this.color,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              if (items.isNotEmpty)
                Text(
                  '${items.length} hoạt động',
                  style: const TextStyle(color: Colors.black54),
                ),
            ],
          ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'Không có hoạt động',
                style: TextStyle(color: Colors.black45),
              ),
            )
          else
            ...items.map((e) => _EventTile(item: e)),
        ],
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final LichItem item;
  const _EventTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final isHT = (item.kyHieu ?? '') == 'HT';
    final isMeal = const {'AS', 'AT', 'TM', 'AC'}.contains(item.kyHieu);
    final monList = [
      item.tenMon1,
      item.tenMon2,
    ].where((s) => s != null && s!.trim().isNotEmpty).cast<String>().toList();
    final monText = monList.isNotEmpty ? monList.join(', ') : null;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.hoatDongText,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '${_hhmm(item.gioBatDau)} — ${_hhmm(item.gioKetThuc)}',
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          if (isHT && (item.tenBaiGiang?.isNotEmpty ?? false))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '📖 ${item.tenBaiGiang}${(item.tenChuDe?.isNotEmpty ?? false) ? " (${item.tenChuDe})" : ""}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          if (isMeal && monText != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '🍽 $monText',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  static String _hhmm(String s) {
    final p = s.split(':');
    return (p.length >= 2)
        ? '${p[0].padLeft(2, '0')}:${p[1].padLeft(2, '0')}'
        : s;
  }
}
