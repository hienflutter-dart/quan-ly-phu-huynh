// lib/screens/quick_actions/quick_actions_tab.dart
import 'package:bai_2/screens/tre_em/child_detail_page.dart';
import 'package:flutter/material.dart';

import '../widgets/custom_text_field.dart';
import 'camera/camera_rtsp.dart';
import 'cando/candoinfo.dart';
import 'chamsoc/cham_soc_page.dart';
import 'lich_sinh_hoat/lichsinhhoat.dart';
import 'lich_sinh_hoat/nowtre.dart';

class QuickActionsTab extends StatelessWidget {
  final int idTreEm;
  final int idLop;

  /// Callback để gọi logic mở camera ở trang cha (ChildTabsPage)
  final VoidCallback? onOpenCamera;

  const QuickActionsTab({
    super.key,
    required this.idTreEm,
    required this.idLop,
    this.onOpenCamera,
  });

  @override
  Widget build(BuildContext context) {
    final items = <_ActionItem>[
      _ActionItem(
        icon: Icons.monitor_weight,
        label: 'Cân đo',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CandoLatestPage(idTreEm: idTreEm)),
        ),
      ),
      _ActionItem(
        icon: Icons.volunteer_activism,
        label: 'Chăm sóc',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ChamSocChildPage(idTreEm: idTreEm)),
        ),
      ),
      _ActionItem(
        icon: Icons.badge_outlined,
        label: 'Hồ sơ',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ChildDetailPage(idTreEm: idTreEm)),
        ),
      ),
      _ActionItem(
        icon: Icons.event_note,
        label: 'Lịch sinh hoạt',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => LichSinhHoatPage(idLop: idLop)),
        ),
      ),
      _ActionItem(
        icon: Icons.schedule,
        label: 'Đang diễn ra',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => NowActivityPage(idLop: idLop)),
        ),
      ),
      _ActionItem(
        icon: Icons.videocam,
        label: 'Xem camera',
        onTap: () => onOpenCamera?.call(),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.all(12),
      child: GridView.builder(
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,          // 3 ô/ hàng
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.05,
        ),
        itemBuilder: (context, i) => _ActionCard(item: items[i]),
      ),
    );
  }
}

class _ActionItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

class _ActionCard extends StatelessWidget {
  final _ActionItem item;
  const _ActionCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: item.onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, size: 32, color: Colors.brown[400]),
              const SizedBox(height: 8),
              Text(
                item.label,
                textAlign: TextAlign.center,
                style: AppTextStyles.quickActionLabel, // dùng style chung
              ),
            ],
          ),
        ),
      ),
    );
  }
}


