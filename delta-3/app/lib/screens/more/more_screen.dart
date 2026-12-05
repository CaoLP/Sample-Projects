import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../widgets/aqua_hero_banner.dart';
import '../access/access_selection_screen.dart';
import '../ai/ai_assistant_screen.dart';
import '../community/community_screen.dart';
import '../pump/pump_screen.dart';
import '../manhole/manhole_screen.dart';
import '../report/report_screen.dart';
import '../settings/settings_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  Future<void> _callHotline(BuildContext context) async {
    final Uri uri = Uri(
      scheme: 'tel',
      path: AppConstants.hotline,
    );

    final bool launched = await launchUrl(uri);

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể mở ứng dụng gọi điện.'),
        ),
      );
    }
  }

  void _changeAccess(
    BuildContext context,
    AppController controller,
  ) {
    controller.clearAccessRole();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const AccessSelectionScreen(),
      ),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = context.watch<AppController>();

    final List<_MenuItem> items = <_MenuItem>[
      _MenuItem(
        icon: Icons.smart_toy_rounded,
        title: 'DELTA AI',
        subtitle: 'Hỏi đáp và phân tích dữ liệu',
        color: const Color(0xFF7259D9),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const AiAssistantScreen(),
          ),
        ),
      ),
      if (controller.canControlPump)
        _MenuItem(
          icon: Icons.plumbing_rounded,
          title: 'Máy bơm',
          subtitle: 'Giám sát và điều khiển',
          color: AppColors.teal,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const PumpScreen(),
            ),
          ),
        ),
      _MenuItem(
        icon: Icons.filter_alt_rounded,
        title: 'Hố ga thụ động',
        subtitle: 'Giỏ rác, triều, 2 đường thoát',
        color: const Color(0xFF087EA0),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const ManholeScreen(),
          ),
        ),
      ),
      _MenuItem(
        icon: Icons.photo_camera_rounded,
        title: 'Phản ánh',
        subtitle: 'Gửi ảnh, video hiện trường',
        color: const Color(0xFFFF7657),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const ReportScreen(),
          ),
        ),
      ),
      _MenuItem(
        icon: Icons.campaign_rounded,
        title: 'Tuyên truyền',
        subtitle: 'Kiến thức và mini game xanh',
        color: const Color(0xFF45A437),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const CommunityScreen(),
          ),
        ),
      ),
      _MenuItem(
        icon: Icons.call_rounded,
        title: 'Gọi khẩn cấp',
        subtitle: AppConstants.hotline,
        color: AppColors.danger,
        onTap: () => _callHotline(context),
      ),
      _MenuItem(
        icon: Icons.settings_rounded,
        title: 'Cài đặt',
        subtitle: 'MQTT, máy chủ quản lý và AI',
        color: AppColors.blue,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const SettingsScreen(),
          ),
        ),
      ),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          18,
          14,
          18,
          120,
        ),
        children: <Widget>[
          const Text(
            'Tiện ích hệ thống',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 25,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'AI, phản ánh, tuyên truyền và cấu hình thiết bị',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 18),
          AquaHeroBanner(
            title: 'DELTA-3',
            subtitle: controller.isManager
                ? 'Cấp truy cập: Cục quản lý môi trường • '
                    'Thành viên ${controller.memberName}'
                : 'Cấp truy cập công khai dành cho người dân',
            icon: controller.isManager
                ? Icons.admin_panel_settings_rounded
                : Icons.groups_rounded,
            height: 190,
          ),
          const SizedBox(height: 18),
          GridView.builder(
            itemCount: items.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 156,
            ),
            itemBuilder: (
              BuildContext context,
              int index,
            ) {
              final _MenuItem item = items[index];

              return _MenuCard(item: item);
            },
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(23),
              border: Border.all(
                color: AppColors.border,
              ),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 47,
                  height: 47,
                  decoration: BoxDecoration(
                    color: AppColors.blue.withValues(
                      alpha: 0.11,
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.manage_accounts_rounded,
                    color: AppColors.blue,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Cấp truy cập hiện tại',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 10.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        controller.accessLabel,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () => _changeAccess(
                    context,
                    controller,
                  ),
                  child: const Text('Đổi vai trò'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.item,
  });

  final _MenuItem item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(23),
      child: InkWell(
        borderRadius: BorderRadius.circular(23),
        onTap: item.onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: item.color.withValues(
                    alpha: 0.12,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  item.icon,
                  color: item.color,
                  size: 24,
                ),
              ),
              const Spacer(),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 9.8,
                  height: 1.28,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
