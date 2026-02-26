// lib/screens/cando/cando_latest_page.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/controllers/can_do_service.dart';
import '../../services/models/can_do_model.dart';
import '../../widgets/error.dart';

class CandoLatestPage extends StatefulWidget {
  final int idTreEm;
  const CandoLatestPage({super.key, required this.idTreEm});

  @override
  State<CandoLatestPage> createState() => _CandoLatestPageState();
}

class _CandoLatestPageState extends State<CandoLatestPage> {
  bool _loading = true;
  String? _error;
  Cando? _latest;
  Cando? _previous;

  // ✨ Lịch sử để vẽ chart
  List<Cando> _history = [];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pair = await CandoService.fetchLatestPair(widget.idTreEm);
      final history = await CandoService.fetchHistory(widget.idTreEm);

      setState(() {
        _latest = pair["latest"];
        _previous = pair["previous"];
        _history = history;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  String _displayName() {
    final name = _latest?.tenDayDu?.trim().isNotEmpty == true
        ? _latest!.tenDayDu
        : (_previous?.tenDayDu ?? '');
    return name.isNotEmpty ? name : 'Bé #${widget.idTreEm}';
  }

  String _fmtDate(DateTime d) =>
      "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}";

  double? _calcBmi(Cando c) {
    final w = c.canNang;
    final hCm = c.chieuCao;
    if (w == null || hCm == null || w <= 0 || hCm <= 0) return null;
    final h = hCm / 100.0;
    return w / (h * h);
  }

  @override
  Widget build(BuildContext context) {
    final title = _displayName();

    return Scaffold(
      appBar: AppBar(
        title: Text("Cân đo - $title"),
        backgroundColor: Colors.pink[300],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? AppErrorWidget(
        onRetry: _fetch,
      )
          : RefreshIndicator(
        onRefresh: _fetch,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_latest != null)
              _buildCard("📌 Lần mới nhất", _latest!, highlight: true),
            const SizedBox(height: 16),
            if (_previous != null) _buildCard("⏮️ Lần trước đó", _previous!),
            const SizedBox(height: 16),
            if (_latest != null && _previous != null)
              _buildCompare(_latest!, _previous!),

            const SizedBox(height: 24),
            if (_history.isNotEmpty) _bmiLineChartSection(_history),

            if (_latest == null && _previous == null)
              const Center(child: Text("Chưa có dữ liệu cân đo")),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, Cando c, {bool highlight = false}) {
    final bmi = _calcBmi(c);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: highlight ? Colors.pink.shade50 : null,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: highlight ? Colors.pink : Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text("Ngày: ${_fmtDate(c.ngayThucHien)}"),
                  if (c.canNang != null) Text("Cân nặng: ${c.canNang} kg"),
                  if (c.chieuCao != null) Text("Chiều cao: ${c.chieuCao} cm"),
                  if (bmi != null) Text("BMI: ${bmi.toStringAsFixed(1)}"),
                  if ((c.ghiChu ?? '').isNotEmpty) Text("Ghi chú: ${c.ghiChu}"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompare(Cando latest, Cando previous) {
    final wDiff = (latest.canNang != null && previous.canNang != null)
        ? (latest.canNang! - previous.canNang!)
        : null;
    final hDiff = (latest.chieuCao != null && previous.chieuCao != null)
        ? (latest.chieuCao! - previous.chieuCao!)
        : null;

    return Card(
      color: Colors.green.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("🔍 So sánh 2 lần gần nhất",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            if (wDiff != null)
              Text("⚖️ Cân nặng: ${wDiff >= 0 ? '+' : ''}${wDiff.toStringAsFixed(1)} kg"),
            if (hDiff != null)
              Text("📏 Chiều cao: ${hDiff >= 0 ? '+' : ''}${hDiff.toStringAsFixed(1)} cm"),
          ],
        ),
      ),
    );
  }

  // ===================  BMI LINE CHART  ===================

  Widget _bmiLineChartSection(List<Cando> history) {
    // Lọc dữ liệu có đủ cân nặng + chiều cao > 0
    final points = history
        .where((c) => _calcBmi(c) != null)
        .map((c) => (date: c.ngayThucHien, bmi: _calcBmi(c)!))
        .toList();

    if (points.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Không đủ dữ liệu để vẽ BMI (thiếu cân nặng/chiều cao).',
            style: TextStyle(color: Colors.grey[700]),
          ),
        ),
      );
    }

    // Xếp theo thời gian cũ → mới (cho cảm giác “tiến triển” từ trái sang phải)
    points.sort((a, b) => a.date.compareTo(b.date));

    // Map sang FlSpot: x = index (0..n-1), y = BMI
    final spots = <FlSpot>[];
    for (var i = 0; i < points.length; i++) {
      spots.add(FlSpot(i.toDouble(), points[i].bmi));
    }

    // Tạo label trục dưới (ngày)
    final labels = <int, String>{};
    for (var i = 0; i < points.length; i++) {
      labels[i] = _fmtDate(points[i].date);
    }

    final minY = (points.map((e) => e.bmi).reduce((a, b) => a < b ? a : b) - 1).clamp(0, 100).toDouble();
    final maxY = (points.map((e) => e.bmi).reduce((a, b) => a > b ? a : b) + 1).toDouble();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('📈 BMI theo thời gian',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            SizedBox(
              height: 240,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: (spots.length - 1).toDouble(),
                  minY: minY,
                  maxY: maxY,
                  gridData: FlGridData(show: true),
                  borderData: FlBorderData(
                    show: true,
                    border: const Border(
                      left: BorderSide(color: Colors.black12),
                      bottom: BorderSide(color: Colors.black12),
                      right: BorderSide(color: Colors.transparent),
                      top: BorderSide(color: Colors.transparent),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: 1,
                        getTitlesWidget: (v, meta) => Text(v.toStringAsFixed(0),
                            style: const TextStyle(fontSize: 10)),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: 1,
                        getTitlesWidget: (v, meta) {
                          final i = v.toInt();
                          final label = labels[i];
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Transform.rotate(
                              angle: -0.6, // xoay nhẹ để đỡ đè nhau
                              child: Text(
                                label ?? '',
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      dotData: FlDotData(show: true),
                      barWidth: 3,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Số mốc: ${spots.length}. '
                  'BMI gần nhất: ${points.last.bmi.toStringAsFixed(1)}',
              style: TextStyle(color: Colors.grey[700]),
            ),
          ],
        ),
      ),
    );
  }
}
