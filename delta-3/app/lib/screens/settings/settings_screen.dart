import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_constants.dart';
import '../../core/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController broker;
  late final TextEditingController port;
  late final TextEditingController username;
  late final TextEditingController password;
  late final TextEditingController aiEndpoint;
  late final TextEditingController reportEndpoint;
  bool tls = false;
  bool loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loaded) return;
    final AppController controller = context.read<AppController>();
    broker = TextEditingController(text: controller.brokerHost);
    port = TextEditingController(text: controller.brokerPort.toString());
    username = TextEditingController(text: controller.mqttUsername);
    password = TextEditingController(text: controller.mqttPassword);
    aiEndpoint = TextEditingController(text: controller.aiEndpoint);
    reportEndpoint = TextEditingController(text: controller.reportServerUrl);
    tls = controller.mqttTls;
    loaded = true;
  }

  @override
  void dispose() {
    broker.dispose();
    port.dispose();
    username.dispose();
    password.dispose();
    aiEndpoint.dispose();
    reportEndpoint.dispose();
    super.dispose();
  }

  Future<void> _save(AppController controller) async {
    await controller.updateSettings(
      broker: broker.text,
      port: int.tryParse(port.text) ?? 1883,
      username: username.text,
      password: password.text,
      tls: tls,
      endpoint: aiEndpoint.text,
      reportEndpoint: reportEndpoint.text,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu cấu hình hệ thống.')),
    );
  }

  Future<void> _connect(AppController controller) async {
    try {
      await _save(controller);
      if (controller.mqttConnected) {
        await controller.disconnectMqtt();
      } else {
        await controller.connectMqtt();
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kết nối thất bại: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = context.watch<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt hệ thống')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        children: <Widget>[
          _Section(
            title: 'Chế độ mô phỏng DELTA-3',
            icon: Icons.play_circle_outline_rounded,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: controller.demoMode,
              onChanged: controller.setDemoMode,
              title: const Text('Mô phỏng một cơn mưa'),
              subtitle: const Text(
                'Dùng khi trình diễn chưa có thiết bị: hộp cứu hộ báo nước dâng, hố ga báo triều và giỏ rác, '
                'trạm quan trắc thay đổi theo mưa. Dữ liệu thật từ MQTT luôn được ưu tiên.',
              ),
            ),
          ),
          const SizedBox(height: 14),
          _Section(
            title: 'Kết nối ESP32 qua MQTT',
            icon: Icons.router_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextField(
                  controller: broker,
                  decoration: const InputDecoration(
                    labelText: 'MQTT Broker',
                    prefixIcon: Icon(Icons.dns_rounded),
                  ),
                ),
                const SizedBox(height: 11),
                TextField(
                  controller: port,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Cổng',
                    prefixIcon: Icon(Icons.numbers_rounded),
                  ),
                ),
                const SizedBox(height: 11),
                TextField(
                  controller: username,
                  decoration: const InputDecoration(
                    labelText: 'Tên đăng nhập (nếu có)',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 11),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mật khẩu (nếu có)',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                ),
                const SizedBox(height: 4),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: tls,
                  onChanged: (bool value) => setState(() => tls = value),
                  title: const Text('Kết nối TLS/SSL'),
                  subtitle: const Text('Thường dùng cổng 8883'),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.blue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Topic dữ liệu cố định: ${AppConstants.telemetryTopic}',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: controller.mqttConnecting
                        ? null
                        : () => _connect(controller),
                    icon: controller.mqttConnecting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            controller.mqttConnected
                                ? Icons.link_off_rounded
                                : Icons.link_rounded,
                          ),
                    label: Text(
                      controller.mqttConnected
                          ? 'Ngắt kết nối MQTT'
                          : 'Lưu và kết nối MQTT',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'Web quản lý trên máy tính',
            icon: Icons.desktop_windows_rounded,
            child: Column(
              children: <Widget>[
                TextField(
                  controller: reportEndpoint,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Địa chỉ máy chủ quản lý',
                    hintText: 'http://192.168.1.10:8080',
                    prefixIcon: Icon(Icons.lan_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Điện thoại và máy tính phải cùng mạng Wi-Fi. Địa chỉ IP được hiển thị khi chạy management_portal/start_server.bat.',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'DELTA AI Backend',
            icon: Icons.smart_toy_rounded,
            child: Column(
              children: <Widget>[
                TextField(
                  controller: aiEndpoint,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Địa chỉ API trung gian',
                    hintText: 'https://your-server.example.com/ai',
                    prefixIcon: Icon(Icons.cloud_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Không đặt khóa OpenAI trực tiếp trong ứng dụng. Khi chưa có máy chủ, DELTA AI vẫn hoạt động bằng bộ phân tích cục bộ.',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'Ngôn ngữ',
            icon: Icons.language_rounded,
            child: DropdownButtonFormField<String>(
              initialValue: controller.languageCode,
              decoration: const InputDecoration(
                labelText: 'Ngôn ngữ giao diện',
                prefixIcon: Icon(Icons.translate_rounded),
              ),
              items: const <DropdownMenuItem<String>>[
                DropdownMenuItem(value: 'vi', child: Text('Tiếng Việt')),
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'ja', child: Text('日本語')),
              ],
              onChanged: (String? value) {
                if (value != null) controller.setLanguage(value);
              },
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 54,
            child: OutlinedButton.icon(
              onPressed: () => _save(controller),
              icon: const Icon(Icons.save_rounded),
              label: const Text('Lưu toàn bộ cài đặt'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.blue.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppColors.blue),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
