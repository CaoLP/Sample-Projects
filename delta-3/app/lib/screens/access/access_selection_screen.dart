import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_theme.dart';
import '../../widgets/aqua_hero_banner.dart';
import '../shell/main_shell.dart';
import 'manager_login_screen.dart';

class AccessSelectionScreen extends StatelessWidget {
  const AccessSelectionScreen({super.key});

  void _openCitizenApp(BuildContext context) {
    final AppController controller = context.read<AppController>();
    controller.enterAsCitizen();

    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 650),
        pageBuilder: (_, __, ___) => const MainShell(),
        transitionsBuilder: (_, Animation<double> animation, __, Widget child) {
          final Animation<double> curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.035),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
      (Route<dynamic> route) => false,
    );
  }

  void _openManagerLogin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ManagerLoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFFF8FCFE),
              Color(0xFFECF9F8),
              Color(0xFFE7F3FC),
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
            children: <Widget>[
              const AquaHeroBanner(
                title: 'Chọn cấp truy cập',
                subtitle:
                    'Dữ liệu quan trắc được công khai cho cộng đồng; quyền vận hành thiết bị được bảo vệ riêng.',
                icon: Icons.shield_outlined,
                height: 205,
              ),
              const SizedBox(height: 22),
              const Text(
                'Bạn đang truy cập với vai trò nào?',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Người dân không cần đăng nhập. Tài khoản quản lý phải tự nhập đầy đủ thông tin xác thực.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              _AccessCard(
                icon: Icons.groups_rounded,
                title: 'Người dân',
                subtitle:
                    'Không cần mật khẩu. Xem dữ liệu, bản đồ, phân tích, cảnh báo, phản ánh, AI và tuyên truyền. Mục điều khiển máy bơm được ẩn hoàn toàn.',
                color: AppColors.teal,
                buttonText: 'Tiếp tục với quyền công khai',
                onTap: () => _openCitizenApp(context),
              ),
              const SizedBox(height: 14),
              _AccessCard(
                icon: Icons.admin_panel_settings_rounded,
                title: 'Cục quản lý môi trường',
                subtitle:
                    'Yêu cầu nhập tên thành viên và mật khẩu. Sau khi xác thực mới được mở quyền điều khiển máy bơm.',
                color: AppColors.blue,
                buttonText: 'Mở trang đăng nhập quản lý',
                onTap: () => _openManagerLogin(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccessCard extends StatelessWidget {
  const _AccessCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.buttonText,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final String buttonText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: AppColors.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.07),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: color, size: 29),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: color),
              onPressed: onTap,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(buttonText),
            ),
          ),
        ],
      ),
    );
  }
}
