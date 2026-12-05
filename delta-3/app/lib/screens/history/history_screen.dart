import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_theme.dart';
import '../../models/history_point.dart';
import '../../widgets/glass_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String period = 'Ngày';
  String metric = 'temperature';

  static const Map<String, String> labels = <String, String>{
    'temperature': 'Nhiệt độ',
    'tds': 'TDS',
    'turbidity': 'Độ đục',
    'waterLevel': 'Mực nước',
    'flowRate': 'Lưu lượng',
    'ph': 'pH',
  };

  static const Map<String, String> units = <String, String>{
    'temperature': '°C',
    'tds': 'ppm',
    'turbidity': 'NTU',
    'waterLevel': 'cm',
    'flowRate': 'L/phút',
    'ph': '',
  };

  Color get metricColor {
    switch (metric) {
      case 'tds':
        return const Color(0xFF7259D9);
      case 'turbidity':
        return const Color(0xFF158AC9);
      case 'waterLevel':
        return AppColors.teal;
      case 'flowRate':
        return const Color(0xFF2072D5);
      case 'ph':
        return const Color(0xFF2A9D8F);
      default:
        return const Color(0xFFFF7657);
    }
  }

  Duration get _periodDuration {
    switch (period) {
      case 'Tuần':
        return const Duration(days: 7);
      case 'Tháng':
        return const Duration(days: 30);
      case 'Ngày':
      default:
        return const Duration(days: 1);
    }
  }

  List<HistoryPoint> _filtered(List<HistoryPoint> source) {
    final DateTime threshold = DateTime.now().subtract(_periodDuration);
    final List<HistoryPoint> filtered = source
        .where((HistoryPoint point) => point.time.isAfter(threshold))
        .toList()
      ..sort((HistoryPoint a, HistoryPoint b) => a.time.compareTo(b.time));
    if (filtered.length <= 80) return filtered;
    final int step = math.max(1, (filtered.length / 80).ceil());
    final List<HistoryPoint> sampled = <HistoryPoint>[];
    for (int index = 0; index < filtered.length; index += step) {
      sampled.add(filtered[index]);
    }
    if (sampled.last.time != filtered.last.time) sampled.add(filtered.last);
    return sampled;
  }

  Future<void> _saveNow(AppController controller) async {
    try {
      await controller.saveCurrentSnapshotToHistory();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Đã lưu bản ghi MQTT hiện tại vào lịch sử.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  Future<void> _confirmClear(AppController controller) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Xóa lịch sử đã lưu?'),
        content: const Text(
          'Thao tác này chỉ xóa dữ liệu lịch sử trong điện thoại, không ảnh hưởng ESP32.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa lịch sử'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.clearHistory();
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = context.watch<AppController>();
    // Bản ghi cũ chưa có pH (NaN) thì bỏ qua khi xem pH để biểu đồ không lỗi.
    final List<HistoryPoint> data = _filtered(controller.history)
        .where((HistoryPoint p) => p.valueOf(metric).isFinite)
        .toList();
    final List<double> values =
        data.map((HistoryPoint point) => point.valueOf(metric)).toList();
    final double minValue = values.isEmpty ? 0 : values.reduce(math.min);
    final double maxValue = values.isEmpty ? 0 : values.reduce(math.max);
    final double average = values.isEmpty
        ? 0
        : values.reduce((double a, double b) => a + b) / values.length;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 120),
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Phân tích lịch sử',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Dữ liệu MQTT đã lưu tại ${controller.selectedStation.name}',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Tùy chọn lịch sử',
                onSelected: (String value) {
                  if (value == 'save') _saveNow(controller);
                  if (value == 'clear') _confirmClear(controller);
                },
                itemBuilder: (_) => const <PopupMenuEntry<String>>[
                  PopupMenuItem(
                    value: 'save',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.save_rounded),
                      title: Text('Lưu dữ liệu hiện tại'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'clear',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.delete_outline_rounded),
                      title: Text('Xóa lịch sử trên máy'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          SegmentedButton<String>(
            segments: const <ButtonSegment<String>>[
              ButtonSegment(value: 'Ngày', label: Text('Ngày')),
              ButtonSegment(value: 'Tuần', label: Text('Tuần')),
              ButtonSegment(value: 'Tháng', label: Text('Tháng')),
            ],
            selected: <String>{period},
            showSelectedIcon: false,
            onSelectionChanged: (Set<String> values) {
              setState(() => period = values.first);
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: metric,
            decoration: const InputDecoration(
              labelText: 'Thông số hiển thị',
              prefixIcon: Icon(Icons.tune_rounded),
            ),
            items: labels.entries
                .map(
                  (MapEntry<String, String> entry) => DropdownMenuItem<String>(
                    value: entry.key,
                    child: Text(entry.value),
                  ),
                )
                .toList(),
            onChanged: (String? value) {
              if (value != null) setState(() => metric = value);
            },
          ),
          const SizedBox(height: 16),
          GlassCard(
            padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: metricColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${labels[metric]} • $period',
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: metricColor.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${data.length} bản ghi',
                        style: TextStyle(
                          color: metricColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 285,
                  width: double.infinity,
                  child: data.isEmpty
                      ? const _EmptyHistory()
                      : TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOutCubic,
                          builder: (_, double progress, __) => CustomPaint(
                            painter: _AxisLineChartPainter(
                              points: data,
                              metric: metric,
                              unit: units[metric] ?? '',
                              color: metricColor,
                              progress: progress,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: _SummaryBox(
                  label: 'Thấp nhất',
                  value: values.isEmpty ? '--' : minValue.toStringAsFixed(1),
                  unit: units[metric] ?? '',
                  icon: Icons.south_rounded,
                  color: const Color(0xFF2072D5),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryBox(
                  label: 'Trung bình',
                  value: values.isEmpty ? '--' : average.toStringAsFixed(1),
                  unit: units[metric] ?? '',
                  icon: Icons.horizontal_rule_rounded,
                  color: AppColors.teal,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryBox(
                  label: 'Cao nhất',
                  value: values.isEmpty ? '--' : maxValue.toStringAsFixed(1),
                  unit: units[metric] ?? '',
                  icon: Icons.north_rounded,
                  color: const Color(0xFFFF7657),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Row(
                  children: <Widget>[
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFF7259D9),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Nhận xét thông minh',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _analysis(values),
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12.5,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _analysis(List<double> values) {
    if (values.length < 2) {
      return 'Chưa đủ dữ liệu MQTT để phân tích xu hướng. Lịch sử sẽ được tự động lưu khi ESP32 số 2 gửi dữ liệu.';
    }
    final double change = values.last - values.first;
    if (change.abs() < 0.5) {
      return 'Dữ liệu tương đối ổn định trong khoảng thời gian đã chọn. Không phát hiện biến động lớn.';
    }
    return change > 0
        ? 'Thông số có xu hướng tăng ${change.abs().toStringAsFixed(1)} ${units[metric]}. Nên đối chiếu với các cảnh báo gần nhất.'
        : 'Thông số có xu hướng giảm ${change.abs().toStringAsFixed(1)} ${units[metric]}. Tiếp tục theo dõi các bản ghi tiếp theo.';
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.query_stats_rounded,
            color: AppColors.muted,
            size: 52,
          ),
          SizedBox(height: 12),
          Text(
            'Chưa có dữ liệu lịch sử',
            style: TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Biểu đồ sẽ xuất hiện sau khi nhận dữ liệu từ MQTT.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _AxisLineChartPainter extends CustomPainter {
  const _AxisLineChartPainter({
    required this.points,
    required this.metric,
    required this.unit,
    required this.color,
    required this.progress,
  });

  final List<HistoryPoint> points;
  final String metric;
  final String unit;
  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const double left = 52;
    const double right = 12;
    const double top = 12;
    const double bottom = 38;
    final Rect chart = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );

    final List<double> values =
        points.map((HistoryPoint point) => point.valueOf(metric)).toList();
    double minValue = values.reduce(math.min);
    double maxValue = values.reduce(math.max);
    final double padding = math.max((maxValue - minValue) * 0.12, 0.5);
    minValue -= padding;
    maxValue += padding;
    if ((maxValue - minValue).abs() < 0.001) maxValue = minValue + 1;

    final Paint axisPaint = Paint()
      ..color = AppColors.muted.withValues(alpha: 0.75)
      ..strokeWidth = 1.2;
    final Paint gridPaint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.85)
      ..strokeWidth = 1;

    canvas.drawLine(chart.bottomLeft, chart.topLeft, axisPaint);
    canvas.drawLine(chart.bottomLeft, chart.bottomRight, axisPaint);

    for (int index = 0; index <= 4; index++) {
      final double fraction = index / 4;
      final double y = chart.bottom - chart.height * fraction;
      canvas.drawLine(
        Offset(chart.left, y),
        Offset(chart.right, y),
        gridPaint,
      );
      final double labelValue = minValue + (maxValue - minValue) * fraction;
      _drawText(
        canvas,
        labelValue.toStringAsFixed(labelValue.abs() >= 100 ? 0 : 1),
        Offset(0, y - 7),
        const Size(46, 16),
        TextAlign.right,
        AppColors.muted,
        9,
      );
    }

    _drawText(
      canvas,
      'Thời gian (t)',
      Offset(chart.center.dx - 42, size.height - 18),
      const Size(84, 16),
      TextAlign.center,
      AppColors.muted,
      9,
    );
    _drawRotatedYLabel(canvas, 'Giá trị ($unit)', chart.centerLeft);

    final int visibleCount = math.max(2, (points.length * progress).ceil());
    final int count = math.min(visibleCount, points.length);
    final Path line = Path();
    for (int index = 0; index < count; index++) {
      final double x =
          chart.left + chart.width * index / math.max(1, points.length - 1);
      final double normalized =
          (values[index] - minValue) / (maxValue - minValue);
      final double y = chart.bottom - normalized * chart.height;
      if (index == 0) {
        line.moveTo(x, y);
      } else {
        line.lineTo(x, y);
      }
    }

    final double lastX =
        chart.left + chart.width * (count - 1) / math.max(1, points.length - 1);
    final Path fill = Path.from(line)
      ..lineTo(lastX, chart.bottom)
      ..lineTo(chart.left, chart.bottom)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            color.withValues(alpha: 0.28),
            color.withValues(alpha: 0.01),
          ],
        ).createShader(chart),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final int markerStep = math.max(1, points.length ~/ 6);
    for (int index = 0; index < count; index += markerStep) {
      final double x =
          chart.left + chart.width * index / math.max(1, points.length - 1);
      final double normalized =
          (values[index] - minValue) / (maxValue - minValue);
      final double y = chart.bottom - normalized * chart.height;
      canvas.drawCircle(Offset(x, y), 4, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(x, y), 2.5, Paint()..color = color);
    }

    final List<int> xIndexes = <int>[
      0,
      (points.length - 1) ~/ 2,
      points.length - 1,
    ];
    for (final int index in xIndexes.toSet()) {
      final double x =
          chart.left + chart.width * index / math.max(1, points.length - 1);
      final String label = _timeLabel(points[index].time);
      _drawText(
        canvas,
        label,
        Offset(x - 30, chart.bottom + 7),
        const Size(60, 16),
        TextAlign.center,
        AppColors.muted,
        8.5,
      );
    }
  }

  String _timeLabel(DateTime time) {
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');
    final String day = time.day.toString().padLeft(2, '0');
    final String month = time.month.toString().padLeft(2, '0');
    if (points.last.time.difference(points.first.time).inHours <= 30) {
      return '$hour:$minute';
    }
    return '$day/$month';
  }

  void _drawRotatedYLabel(Canvas canvas, String text, Offset center) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 8.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(8, center.dy + painter.width / 2);
    canvas.rotate(-math.pi / 2);
    painter.paint(canvas, Offset.zero);
    canvas.restore();
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset,
    Size box,
    TextAlign align,
    Color color,
    double fontSize,
  ) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: box.width);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _AxisLineChartPainter oldDelegate) => true;
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Text(
            unit,
            style: const TextStyle(color: AppColors.muted, fontSize: 8.5),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 9.5),
          ),
        ],
      ),
    );
  }
}
