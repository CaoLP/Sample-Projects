import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_theme.dart';
import '../../models/manhole.dart';

/// Lớp 2 – Chặn tận gốc: trạng thái các hố ga thụ động v4.1.
class ManholeScreen extends StatelessWidget {
  const ManholeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppController c = context.watch<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Hố ga thụ động', style: TextStyle(fontWeight: FontWeight.w900))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 30),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: <Color>[Color(0xFF0B3C49), Color(0xFF087EA0)]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Text(
              'Mỗi hố ga lọc rác bằng lưới Coanda, giữ nước bẩn đợt đầu, có 2 đường thoát một chiều '
              '(van mỏ vịt và cửa lật) và hố lắng bùn. Phần thủy lực không dùng điện; cảm biến chỉ báo '
              'giỏ rác đầy và triều dâng để dọn trước mưa và cảnh báo sớm.',
              style: TextStyle(color: Colors.white, fontSize: 13, height: 1.45),
            ),
          ),
          const SizedBox(height: 16),
          ...c.manholes.map((Manhole m) => Padding(padding: const EdgeInsets.only(bottom: 12), child: _ManholeCard(m: m))),
          if (c.manholes.every((Manhole m) => !m.online))
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Chưa nhận dữ liệu hố ga. Khi có thiết bị, gateway gửi gói {"kind":"manhole","id":"H01","basket":40,"tide":false} '
                'lên MQTT; hoặc bật Chế độ mô phỏng trong Cài đặt.',
                style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.4),
              ),
            ),
        ],
      ),
    );
  }
}

class _ManholeCard extends StatelessWidget {
  const _ManholeCard({required this.m});
  final Manhole m;

  @override
  Widget build(BuildContext context) {
    final Color color = !m.online
        ? AppColors.muted
        : m.tide
            ? const Color(0xFF3A86FF)
            : m.needsCleaning
                ? AppColors.warning
                : AppColors.teal;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(14)),
              child: Icon(Icons.filter_alt_rounded, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Text(m.name, style: const TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w900)),
                Text(m.statusLabel, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          Row(children: <Widget>[
            const SizedBox(width: 92, child: Text('Giỏ rác', style: TextStyle(color: AppColors.muted, fontSize: 12.5))),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: m.online ? m.basketPct / 100 : 0,
                  minHeight: 9,
                  backgroundColor: AppColors.border,
                  color: m.needsCleaning ? AppColors.warning : AppColors.teal,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(m.online ? '${m.basketPct.toStringAsFixed(0)}%' : '--',
                style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 10),
          Row(children: <Widget>[
            const SizedBox(width: 92, child: Text('Ống đo triều', style: TextStyle(color: AppColors.muted, fontSize: 12.5))),
            Icon(m.tide ? Icons.waves_rounded : Icons.check_circle_rounded,
                size: 18, color: !m.online ? AppColors.muted : m.tide ? const Color(0xFF3A86FF) : AppColors.success),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                !m.online ? '--' : m.tide ? 'Triều dâng – 2 đường thoát đang đóng một chiều' : 'Khô – thoát nước bình thường',
                style: const TextStyle(color: AppColors.text, fontSize: 12.5),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}
