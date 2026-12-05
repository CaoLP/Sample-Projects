import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_theme.dart';
import '../../models/alert_item.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String filter = 'Tất cả';

  @override
  Widget build(BuildContext context) {
    final AppController controller = context.watch<AppController>();
    final List<AlertItem> visible = controller.alerts.where((AlertItem item) {
      if (filter == 'Đã xử lý') return item.resolved;
      if (filter == 'Nghiêm trọng') {
        return item.severity == AlertSeverity.critical && !item.resolved;
      }
      if (filter == 'Cần chú ý') {
        return item.severity == AlertSeverity.warning && !item.resolved;
      }
      return true;
    }).toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 120),
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Trung tâm cảnh báo',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Theo dõi và xác nhận sự cố môi trường',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    controller.alerts
                        .where((item) => !item.resolved)
                        .length
                        .toString(),
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: const <String>[
                'Tất cả',
                'Nghiêm trọng',
                'Cần chú ý',
                'Đã xử lý',
              ].length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, int index) {
                final String item = const <String>[
                  'Tất cả',
                  'Nghiêm trọng',
                  'Cần chú ý',
                  'Đã xử lý',
                ][index];
                return ChoiceChip(
                  label: Text(item),
                  selected: filter == item,
                  showCheckmark: false,
                  selectedColor: AppColors.navy,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.border),
                  labelStyle: TextStyle(
                    color: filter == item ? Colors.white : AppColors.text,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => filter = item),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          if (visible.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 70),
              alignment: Alignment.center,
              child: const Column(
                children: <Widget>[
                  Icon(Icons.verified_rounded,
                      color: AppColors.success, size: 64),
                  SizedBox(height: 14),
                  Text(
                    'Không có cảnh báo trong nhóm này',
                    style: TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            )
          else
            ...visible.map(
              (AlertItem item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _AlertCard(
                  item: item,
                  onResolve: () => controller.resolveAlert(item.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.item, required this.onResolve});

  final AlertItem item;
  final VoidCallback onResolve;

  Color get color {
    if (item.resolved) return AppColors.success;
    switch (item.severity) {
      case AlertSeverity.critical:
        return AppColors.danger;
      case AlertSeverity.warning:
        return AppColors.warning;
      case AlertSeverity.info:
        return AppColors.blue;
    }
  }

  IconData get icon {
    if (item.resolved) return Icons.task_alt_rounded;
    switch (item.severity) {
      case AlertSeverity.critical:
        return Icons.crisis_alert_rounded;
      case AlertSeverity.warning:
        return Icons.warning_amber_rounded;
      case AlertSeverity.info:
        return Icons.info_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: color.withValues(alpha: 0.22)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      _timeAgo(item.createdAt),
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 9.5),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.message,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 11),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.11),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.resolved
                            ? 'ĐÃ XỬ LÝ'
                            : _severityText(item.severity),
                        style: TextStyle(
                          color: color,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    if (!item.resolved)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: onResolve,
                        icon: const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18,
                        ),
                        label: const Text('Xác nhận'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _severityText(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.critical:
        return 'NGHIÊM TRỌNG';
      case AlertSeverity.warning:
        return 'CẦN CHÚ Ý';
      case AlertSeverity.info:
        return 'THÔNG TIN';
    }
  }

  String _timeAgo(DateTime time) {
    final Duration d = DateTime.now().difference(time);
    if (d.inMinutes < 60) return '${d.inMinutes} phút';
    if (d.inHours < 24) return '${d.inHours} giờ';
    return '${d.inDays} ngày';
  }
}
