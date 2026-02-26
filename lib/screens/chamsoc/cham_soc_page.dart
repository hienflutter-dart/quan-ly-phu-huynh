import 'package:flutter/material.dart';
import '../../services/controllers/cham_soc_service.dart';
import '../../services/models/cham_soc_model.dart'; // ChamSoc + CamXuc

class ChamSocChildPage extends StatefulWidget {
  final int idTreEm;
  final String? tenTre; // hiển thị tiêu đề cho thân thiện
  final DateTime? initialDate;

  const ChamSocChildPage({
    super.key,
    required this.idTreEm,
    this.tenTre,
    this.initialDate,
  });

  @override
  State<ChamSocChildPage> createState() => _ChamSocChildPageState();
}

class _ChamSocChildPageState extends State<ChamSocChildPage> {
  late DateTime _date;         // ngày đang xem
  ChamSoc? _record;            // bản ghi cs trong ngày
  bool _loading = false;
  String? _error;

  static const _emotionLabels = {
    1: '😞 Rất xấu',
    2: '🙁 Xấu',
    3: '😐 Bình thường',
    4: '🙂 Tốt',
    5: '😄 Rất tốt',
  };

  @override
  void initState() {
    super.initState();
    _date = _onlyDate(widget.initialDate ?? DateTime.now());
    _fetch();
  }

  DateTime _onlyDate(DateTime d) => DateTime(d.year, d.month, d.day);

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ChamSocService.getOneByChildDate(
        idTreEm: widget.idTreEm,
        date: _date,
      );
      setState(() {
        _record = data; // có thể null nếu chưa nhập dữ liệu
      });
    } catch (e) {
      setState(() {
        _error = 'Lỗi tải dữ liệu: $e';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2023, 1, 1),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      helpText: 'Chọn ngày xem',

    );
    if (picked == null) return;
    setState(() => _date = _onlyDate(picked));
    await _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.tenTre == null
        ? 'Chăm sóc • ${_fmt(_date)}'
        : '${widget.tenTre} • ${_fmt(_date)}';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.event),
            tooltip: 'Đổi ngày',
            onPressed: _pickDate,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _fetch,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(16),

        ),
      )
          : _record == null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Chưa có dữ liệu chăm sóc cho ngày ${_fmt(_date)} cho ${widget.idTreEm}.',
            textAlign: TextAlign.center,
          ),
        ),
      )
          : _buildRecordView(_record!),
    );
  }

  Widget _buildRecordView(ChamSoc cs) {
    // map mức độ 1..5 -> nhãn
    const levels = {
      1: '😞 Rất xấu',
      2: '🙁 Xấu',
      3: '😐 Bình thường',
      4: '🙂 Tốt',
      5: '😄 Rất tốt',
    };

    Widget _ratingTile(String label, int value) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              for (int v = 1; v <= 5; v++)
                ChoiceChip(
                  label: Text(levels[v]!.split(' ').first), // chỉ icon + chữ ngắn
                  selected: value == v,
                  onSelected: null, // phụ huynh chỉ xem nên disable
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: _fetch,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const CircleAvatar(child: Icon(Icons.child_care)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        cs.tenDayDu ?? widget.tenTre ?? 'Bé #${widget.idTreEm}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text('Ngày: ${_fmt(_date)}',
                      style: const TextStyle(color: Colors.black54)),

                  const Divider(height: 20),

                  _ratingTile('Chăm sóc sáng', cs.csSang),
                  _ratingTile('Chăm sóc chiều', cs.csChinh),
                  _ratingTile('Chăm sóc xế', cs.csXe),

                  ListTile(
                    leading: const Icon(Icons.emoji_emotions_outlined),
                    title: const Text('Cảm xúc'),
                    subtitle: Text(_emotionLabels[cs.camXuc.value] ?? '—'),
                  ),

                  if ((cs.ghiChu ?? '').isNotEmpty) ...[
                    const Divider(height: 20),
                    const Text('Ghi chú',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(cs.ghiChu!),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
