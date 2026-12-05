import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_theme.dart';
import '../../services/report_service.dart';
import '../../widgets/aqua_hero_banner.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  static const int _maxImages = 6;
  static const int _maxVideos = 2;

  final ReportService _service = ReportService();
  final TextEditingController _fullName = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _description = TextEditingController();

  final List<XFile> _images = <XFile>[];
  final List<XFile> _videos = <XFile>[];

  final List<String> _reportTypes = const <String>[
    'Ô nhiễm nguồn nước',
    'Xả thải bất thường',
    'Cá chết bất thường',
    'Rác thải trái phép',
    'Mùi hôi hoặc khí thải',
    'Sự cố thiết bị quan trắc',
    'Khác',
  ];

  final List<String> _severities = const <String>[
    'Thông thường',
    'Ưu tiên',
    'Khẩn cấp',
  ];

  String _reportType = 'Ô nhiễm nguồn nước';
  String _severity = 'Thông thường';
  double? _latitude;
  double? _longitude;
  bool _locating = false;
  bool _submitting = false;
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_seeded) {
      return;
    }

    final AppController controller = context.read<AppController>();
    final String memberName = controller.memberName.trim();

    if (memberName.isNotEmpty && memberName != 'Người dân') {
      _fullName.text = memberName;
    }

    _address.text = controller.selectedStation.locationName;
    _seeded = true;
  }

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    _description.dispose();
    _service.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _capturePhoto() async {
    if (_images.length >= _maxImages) {
      _showMessage('Mỗi phản ánh được đính kèm tối đa $_maxImages ảnh.');
      return;
    }

    final XFile? file = await _service.capturePhoto();

    if (file != null && mounted) {
      setState(() => _images.add(file));
    }
  }

  Future<void> _selectImages() async {
    final List<XFile> files = await _service.selectImages();

    if (!mounted || files.isEmpty) {
      return;
    }

    final int available = _maxImages - _images.length;

    if (available <= 0) {
      _showMessage('Mỗi phản ánh được đính kèm tối đa $_maxImages ảnh.');
      return;
    }

    setState(() {
      _images.addAll(files.take(available));
    });

    if (files.length > available) {
      _showMessage('Đã giữ lại $available ảnh trong giới hạn cho phép.');
    }
  }

  Future<void> _recordVideo() async {
    if (_videos.length >= _maxVideos) {
      _showMessage('Mỗi phản ánh được đính kèm tối đa $_maxVideos video.');
      return;
    }

    final XFile? file = await _service.recordVideo();

    if (file != null && mounted) {
      setState(() => _videos.add(file));
    }
  }

  Future<void> _selectVideo() async {
    if (_videos.length >= _maxVideos) {
      _showMessage('Mỗi phản ánh được đính kèm tối đa $_maxVideos video.');
      return;
    }

    final XFile? file = await _service.selectVideo();

    if (file != null && mounted) {
      setState(() => _videos.add(file));
    }
  }

  Future<void> _getLocation() async {
    if (_locating) {
      return;
    }

    setState(() => _locating = true);

    try {
      final bool enabled = await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        throw Exception('Hãy bật dịch vụ vị trí trên điện thoại.');
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception('Bạn chưa cấp quyền truy cập vị trí.');
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Quyền vị trí đã bị từ chối vĩnh viễn. '
          'Hãy mở Cài đặt ứng dụng để cấp lại.',
        );
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });

      _showMessage('Đã ghi nhận vị trí hiện tại.');
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _locating = false);
      }
    }
  }

  bool _validate(AppController controller) {
    if (_fullName.text.trim().length < 2) {
      _showMessage('Hãy nhập họ và tên hợp lệ.');
      return false;
    }

    if (_phone.text.trim().length < 8) {
      _showMessage('Hãy nhập số điện thoại hợp lệ.');
      return false;
    }

    if (_description.text.trim().length < 10) {
      _showMessage('Nội dung phản ánh cần có ít nhất 10 ký tự.');
      return false;
    }

    if (controller.reportServerUrl.trim().isEmpty) {
      _showMessage(
        'Chưa cấu hình web quản lý. '
        'Vào Tiện ích → Cài đặt và nhập '
        'https://aqua-sentinel-admin-server.onrender.com',
      );
      return false;
    }

    return true;
  }

  Future<void> _submit(AppController controller) async {
    if (_submitting || !_validate(controller)) {
      return;
    }

    setState(() => _submitting = true);

    try {
      final Map<String, dynamic> result = await _service.submitReport(
        endpoint: controller.reportServerUrl,
        fullName: _fullName.text,
        phone: _phone.text,
        email: _email.text,
        description: _description.text,
        reportType: _reportType,
        severity: _severity,
        stationName: controller.selectedStation.name,
        locationName: controller.selectedStation.locationName,
        accessRole: controller.accessLabel,
        address: _address.text,
        latitude: _latitude,
        longitude: _longitude,
        images: _images,
        videos: _videos,
      );

      if (!mounted) {
        return;
      }

      final String reportCode =
          result['report_code']?.toString() ?? 'Đã tiếp nhận';
      final String status = result['status']?.toString() ?? 'Mới tiếp nhận';

      _description.clear();

      setState(() {
        _images.clear();
        _videos.clear();
        _latitude = null;
        _longitude = null;
        _severity = 'Thông thường';
      });

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            icon: const Icon(
              Icons.task_alt_rounded,
              color: AppColors.success,
              size: 52,
            ),
            title: const Text('Gửi phản ánh thành công'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text(
                  'Web quản lý môi trường đã tiếp nhận nội dung, '
                  'hình ảnh, video và vị trí của bạn.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F8F4),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: <Widget>[
                      const Text(
                        'MÃ PHẢN ÁNH',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      SelectableText(
                        reportCode,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        status,
                        style: const TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Hoàn tất'),
              ),
            ],
          );
        },
      );
    } catch (error) {
      _showMessage(
        'Gửi phản ánh thất bại: '
        '${error.toString().replaceFirst('Exception: ', '')}',
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = context.watch<AppController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Báo cáo môi trường',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFFF8FCFE),
              Color(0xFFEDF9F8),
              Color(0xFFEAF5FC),
            ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 34),
          children: <Widget>[
            AquaHeroBanner(
              title: 'Gửi phản ánh hiện trường',
              subtitle: '${controller.selectedStation.name} • '
                  '${controller.selectedStation.locationName}',
              icon: Icons.campaign_rounded,
              height: 190,
            ),
            const SizedBox(height: 18),
            _FormCard(
              title: 'Thông tin người gửi',
              icon: Icons.person_pin_circle_rounded,
              child: Column(
                children: <Widget>[
                  TextField(
                    controller: _fullName,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Họ và tên',
                      prefixIcon: Icon(Icons.person_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Số điện thoại',
                      prefixIcon: Icon(Icons.phone_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email (không bắt buộc)',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _FormCard(
              title: 'Phân loại sự cố',
              icon: Icons.rule_folder_rounded,
              child: Column(
                children: <Widget>[
                  DropdownButtonFormField<String>(
                    initialValue: _reportType,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Loại sự cố',
                      prefixIcon: Icon(Icons.water_damage_rounded),
                    ),
                    items: _reportTypes
                        .map(
                          (String item) => DropdownMenuItem<String>(
                            value: item,
                            child: Text(
                              item,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (String? value) {
                      if (value != null) {
                        setState(() => _reportType = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _severity,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Mức độ',
                      prefixIcon: Icon(Icons.priority_high_rounded),
                    ),
                    items: _severities
                        .map(
                          (String item) => DropdownMenuItem<String>(
                            value: item,
                            child: Text(item),
                          ),
                        )
                        .toList(),
                    onChanged: (String? value) {
                      if (value != null) {
                        setState(() => _severity = value);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _FormCard(
              title: 'Địa điểm xảy ra sự cố',
              icon: Icons.location_on_rounded,
              child: Column(
                children: <Widget>[
                  TextField(
                    controller: _address,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Địa chỉ hoặc khu vực',
                      prefixIcon: Icon(Icons.map_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _locating ? null : _getLocation,
                      icon: _locating
                          ? const SizedBox(
                              width: 17,
                              height: 17,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.my_location_rounded),
                      label: Text(
                        _locating
                            ? 'Đang lấy vị trí...'
                            : _latitude == null
                                ? 'Lấy vị trí GPS hiện tại'
                                : 'Đã lấy GPS • '
                                    '${_latitude!.toStringAsFixed(5)}, '
                                    '${_longitude!.toStringAsFixed(5)}',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _FormCard(
              title: 'Nội dung phản ánh',
              icon: Icons.edit_note_rounded,
              child: TextField(
                controller: _description,
                minLines: 6,
                maxLines: 10,
                decoration: const InputDecoration(
                  hintText: 'Mô tả hiện tượng, thời gian xảy ra, '
                      'mức độ ảnh hưởng và thông tin cần xử lý...',
                  alignLabelWithHint: true,
                ),
              ),
            ),
            const SizedBox(height: 14),
            _FormCard(
              title: 'Hình ảnh và video',
              icon: Icons.perm_media_rounded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: 9,
                    runSpacing: 9,
                    children: <Widget>[
                      OutlinedButton.icon(
                        onPressed: _capturePhoto,
                        icon: const Icon(Icons.photo_camera_rounded),
                        label: const Text('Chụp ảnh'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _selectImages,
                        icon: const Icon(Icons.photo_library_rounded),
                        label: const Text('Chọn ảnh'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _recordVideo,
                        icon: const Icon(Icons.videocam_rounded),
                        label: const Text('Quay video'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _selectVideo,
                        icon: const Icon(Icons.video_library_rounded),
                        label: const Text('Chọn video'),
                      ),
                    ],
                  ),
                  if (_images.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 15),
                    Text(
                      'Hình ảnh (${_images.length}/$_maxImages)',
                      style: const TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 9),
                    SizedBox(
                      height: 112,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _images.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 9),
                        itemBuilder: (BuildContext context, int index) {
                          return _ImagePreview(
                            file: _images[index],
                            onDelete: () {
                              setState(() => _images.removeAt(index));
                            },
                          );
                        },
                      ),
                    ),
                  ],
                  if (_videos.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 15),
                    Text(
                      'Video (${_videos.length}/$_maxVideos)',
                      style: const TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 9),
                    ...List<Widget>.generate(
                      _videos.length,
                      (int index) => _VideoPreview(
                        file: _videos[index],
                        onDelete: () {
                          setState(() => _videos.removeAt(index));
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            const _PrivacyNotice(),
            const SizedBox(height: 12),
            _ServerStatusCard(
              serverUrl: controller.reportServerUrl,
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 58,
              child: FilledButton.icon(
                onPressed: _submitting ? null : () => _submit(controller),
                icon: _submitting
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  _submitting
                      ? 'Đang gửi dữ liệu và tệp...'
                      : 'Gửi phản ánh đến hệ thống',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({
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
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: AppColors.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.055),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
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
                  color: const Color(0xFFE8F7F7),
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
          const SizedBox(height: 15),
          child,
        ],
      ),
    );
  }
}

class _ImagePreview extends StatefulWidget {
  const _ImagePreview({
    required this.file,
    required this.onDelete,
  });

  final XFile file;
  final VoidCallback onDelete;

  @override
  State<_ImagePreview> createState() => _ImagePreviewState();
}

class _ImagePreviewState extends State<_ImagePreview> {
  late Future<Uint8List> _bytesFuture;

  @override
  void initState() {
    super.initState();
    _bytesFuture = widget.file.readAsBytes();
  }

  @override
  void didUpdateWidget(covariant _ImagePreview oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.file.path != widget.file.path ||
        oldWidget.file.name != widget.file.name) {
      _bytesFuture = widget.file.readAsBytes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: FutureBuilder<Uint8List>(
              future: _bytesFuture,
              builder: (
                BuildContext context,
                AsyncSnapshot<Uint8List> snapshot,
              ) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const ColoredBox(
                    color: Color(0xFFE8F2F5),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }

                if (snapshot.hasError ||
                    snapshot.data == null ||
                    snapshot.data!.isEmpty) {
                  return const ColoredBox(
                    color: Color(0xFFE8F2F5),
                    child: Icon(Icons.broken_image_rounded),
                  );
                }

                return Image.memory(
                  snapshot.data!,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: Color(0xFFE8F2F5),
                    child: Icon(Icons.broken_image_rounded),
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 5,
            right: 5,
            child: InkWell(
              onTap: widget.onDelete,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 29,
                height: 29,
                decoration: const BoxDecoration(
                  color: Color(0xCC102337),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoPreview extends StatelessWidget {
  const _VideoPreview({
    required this.file,
    required this.onDelete,
  });

  final XFile file;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F7FA),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.video_file_rounded,
            color: AppColors.blue,
            size: 31,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              file.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Xóa video',
          ),
        ],
      ),
    );
  }
}

class _PrivacyNotice extends StatelessWidget {
  const _PrivacyNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFE0A3)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.privacy_tip_outlined,
            color: AppColors.warning,
          ),
          SizedBox(width: 11),
          Expanded(
            child: Text(
              'Ảnh và video chỉ nên ghi nhận hiện trường. '
              'Tránh quay rõ khuôn mặt, giấy tờ hoặc thông tin '
              'riêng tư của người khác.',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 11.5,
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServerStatusCard extends StatelessWidget {
  const _ServerStatusCard({required this.serverUrl});

  final String serverUrl;

  @override
  Widget build(BuildContext context) {
    final bool configured = serverUrl.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            configured ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
            color: configured ? AppColors.success : AppColors.warning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              configured
                  ? 'Sẵn sàng gửi đến $serverUrl'
                  : 'Chưa cấu hình web quản lý. '
                      'Hãy nhập https://aqua-sentinel-admin-server.onrender.com '
                      'trong Cài đặt hệ thống.',
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
