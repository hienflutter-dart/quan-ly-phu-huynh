import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/models/lich_sinh_hoat_model.dart';
import '../../providers/lich_sinh_hoat_provider.dart';
import '../../widgets/app_theme.dart';


class LichSinhHoatWeekCardsPage extends StatefulWidget {
  final int idLop;
  const LichSinhHoatWeekCardsPage({super.key, required this.idLop});

  @override
  State<LichSinhHoatWeekCardsPage> createState() =>
      _LichSinhHoatWeekCardsPageState();
}

class _LichSinhHoatWeekCardsPageState extends State<LichSinhHoatWeekCardsPage> {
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

  Future<void> _refresh() async {
    final from = _weekStart;
    final to = _weekStart.add(const Duration(days: 6));
    await _provider.loadLichByLop(widget.idLop, from: from, to: to);
  }

  @override
  Widget build(BuildContext context) {
    final days = List<DateTime>.generate(7, (i) => _weekStart.add(Duration(days: i)));
    final weekEnd = _weekStart.add(const Duration(days: 6));

    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<LichSinhHoatProvider>(
        builder: (context, p, _) {
          final byDate = <String, List<LichItem>>{};
          for (final e in p.lichs) {
            final d = DateTime(e.ngay.year, e.ngay.month, e.ngay.day);
            (byDate[_key(d)] ??= []).add(e);
          }

          return AppTheme.gradientBackground( // <— bọc nền gradient
            child: Scaffold(
              backgroundColor: Colors.transparent, // để lộ gradient
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                title: Column(
                  children: [
                    Text('${_monthName(_weekStart)} ${_weekStart.year}',
                        style: GoogleFonts.quicksand(
                          textStyle: const TextStyle(fontSize: 14, color: Colors.white70),
                        )),
                    Text('${_fmtRange(_weekStart)} → ${_fmtRange(weekEnd)}',
                        style: GoogleFonts.fredoka(
                          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                        )),
                  ],
                ),
                leading: IconButton(
                  icon: const Icon(Icons.chevron_left, color: Colors.white),
                  onPressed: () {
                    setState(() => _weekStart = _weekStart.subtract(const Duration(days: 7)));
                    _refresh();
                  },
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.calendar_today_outlined, color: Colors.white),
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
                    icon: const Icon(Icons.chevron_right, color: Colors.white),
                    onPressed: () {
                      setState(() => _weekStart = _weekStart.add(const Duration(days: 7)));
                      _refresh();
                      _pageCtrl.jumpToPage(0);
                    },
                  ),
                ],
              ),

              body: p.loading
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : p.error != null
                      ? Center(child: Text(p.error!, style: const TextStyle(color: Colors.white)))
                      : RefreshIndicator(
                          onRefresh: _refresh,
                          edgeOffset: 100,
                          color: AppColors.brand,
                          child: PageView.builder(
                            controller: _pageCtrl,
                            scrollDirection: Axis.vertical,
                            itemCount: days.length,
                            itemBuilder: (context, index) {
                              final d = days[index];
                              final items = (byDate[_key(d)] ?? [])
                                ..sort((a, b) => a.gioBatDau.compareTo(b.gioBatDau));
                              return _DaySheet(date: d, items: items); // <— thẻ trắng bo tròn
                            },
                          ),
                        ),
            ),
          );
        },
      ),
    );
  }

  // helpers
  static DateTime _mondayOf(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day)
          .subtract(Duration(days: (dt.weekday - DateTime.monday)));

  static String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';
  static String _fmtRange(DateTime d) => '${d.day}/${d.month}';
  static String _monthName(DateTime d) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return m[d.month - 1];
  }
}

/// “Sheet” trắng giống màn Điểm danh: bo tròn lớn + bóng + header ngày/thứ.
class _DaySheet extends StatelessWidget {
  final DateTime date;
  final List<LichItem> items;
  const _DaySheet({required this.date, required this.items});

  @override
  Widget build(BuildContext context) {
    final bySession = _splitBySession(items);

    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        decoration: AppTheme.cardDecoration.copyWith(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header chip: Thứ + ngày
            Row(
              children: [
                _dayChip('${_thuVN(date)}  ${date.day} ${_monthText(date)}'),
              ],
            ),
            const SizedBox(height: 16),

            // 3 session cards (màu dịu – khác màu hồng cũ)
            _SessionCard(title: 'Sáng',  color: const Color(0xFFE7F3FF), items: bySession['Sáng']!),
            const SizedBox(height: 10),
            _SessionCard(title: 'Chiều', color: const Color(0xFFEFE9FF), items: bySession['Chiều']!),
            const SizedBox(height: 10),
            _SessionCard(title: 'Tối',   color: const Color(0xFFFFF3E7), items: bySession['Tối']!),
          ],
        ),
      ),
    );
  }

  static Widget _dayChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.gradientStart, AppColors.gradientEnd],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
    );
  }

  static Map<String, List<LichItem>> _splitBySession(List<LichItem> src) {
    int _hour(String hhmm) => int.tryParse(hhmm.split(':').first) ?? 0;
    final map = {'Sáng': <LichItem>[], 'Chiều': <LichItem>[], 'Tối': <LichItem>[]};
    for (final e in src) {
      final h = _hour(e.gioBatDau);
      if (h < 12) map['Sáng']!.add(e);
      else if (h < 18) map['Chiều']!.add(e);
      else map['Tối']!.add(e);
    }
    return map;
  }

  static String _thuVN(DateTime d) {
    const map = {
      DateTime.monday: 'Thứ 2', DateTime.tuesday: 'Thứ 3', DateTime.wednesday: 'Thứ 4',
      DateTime.thursday: 'Thứ 5', DateTime.friday: 'Thứ 6', DateTime.saturday: 'Thứ 7',
      DateTime.sunday: 'Chủ nhật',
    };
    return map[d.weekday] ?? '';
  }

  static String _monthText(DateTime d) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return m[d.month - 1];
  }
}

class _SessionCard extends StatelessWidget {
  final String title;
  final Color color;
  final List<LichItem> items;
  const _SessionCard({required this.title, required this.color, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(width: 8),
          if (items.isNotEmpty)
            Text('${items.length} hoạt động', style: const TextStyle(color: Colors.black54)),
        ]),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text('Không có hoạt động', style: TextStyle(color: Colors.black45)),
          )
        else
          ...items.map((e) => _EventTile(item: e)),
      ]),
    );
  }
}

class _EventTile extends StatelessWidget {
  final LichItem item;
  const _EventTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final isHT   = (item.kyHieu ?? '') == 'HT';
    final isMeal = const {'AS','AT','TM','AC'}.contains(item.kyHieu);
    final monList = [item.tenMon1, item.tenMon2]
        .where((s) => s != null && s!.trim().isNotEmpty).cast<String>().toList();
    final monText = monList.isNotEmpty ? monList.join(', ') : null;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(item.hoatDongText, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('${_hhmm(item.gioBatDau)} — ${_hhmm(item.gioKetThuc)}',
            style: const TextStyle(fontSize: 12, color: Colors.black54)),
        if (isHT && (item.tenBaiGiang?.isNotEmpty ?? false))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '📖 ${item.tenBaiGiang}${(item.tenChuDe?.isNotEmpty ?? false) ? " (${item.tenChuDe})" : ""}',
              maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12),
            ),
          ),
        if (isMeal && monText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('🍽 $monText', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
          ),
      ]),
    );
  }

  static String _hhmm(String s) {
    final p = s.split(':');
    return (p.length >= 2) ? '${p[0].padLeft(2, '0')}:${p[1].padLeft(2, '0')}' : s;
  }
}
