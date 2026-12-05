import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

class ReportService {
  ReportService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  static const int _maxImageBytes = 25 * 1024 * 1024;
  static const int _maxVideoBytes = 200 * 1024 * 1024;

  final ImagePicker _picker;

  Future<XFile?> capturePhoto() {
    return _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 86,
      maxWidth: 1920,
    );
  }

  Future<List<XFile>> selectImages() {
    return _picker.pickMultiImage(
      imageQuality: 86,
      maxWidth: 1920,
    );
  }

  Future<XFile?> recordVideo() {
    return _picker.pickVideo(
      source: ImageSource.camera,
      maxDuration: const Duration(minutes: 2),
    );
  }

  Future<XFile?> selectVideo() {
    return _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 2),
    );
  }

  Uri _reportsUri(String endpoint) {
    String base = endpoint.trim();

    if (base.isEmpty) {
      throw Exception('Chưa cấu hình địa chỉ máy chủ phản ánh.');
    }

    while (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }

    final Uri uri = base.endsWith('/api/reports')
        ? Uri.parse(base)
        : Uri.parse('$base/api/reports');

    if (!uri.hasScheme || uri.host.isEmpty) {
      throw Exception('Địa chỉ máy chủ phản ánh không hợp lệ.');
    }

    return uri;
  }

  MediaType _imageContentType(XFile file) {
    final String lowerName = file.name.toLowerCase();

    if (lowerName.endsWith('.jpg') || lowerName.endsWith('.jpeg')) {
      return MediaType('image', 'jpeg');
    }

    if (lowerName.endsWith('.png')) {
      return MediaType('image', 'png');
    }

    if (lowerName.endsWith('.webp')) {
      return MediaType('image', 'webp');
    }

    throw Exception(
      'Ảnh ${file.name} không thuộc định dạng JPG, JPEG, PNG hoặc WEBP.',
    );
  }

  MediaType _videoContentType(XFile file) {
    final String lowerName = file.name.toLowerCase();

    if (lowerName.endsWith('.mp4')) {
      return MediaType('video', 'mp4');
    }

    if (lowerName.endsWith('.mov')) {
      return MediaType('video', 'quicktime');
    }

    if (lowerName.endsWith('.webm')) {
      return MediaType('video', 'webm');
    }

    if (lowerName.endsWith('.m4v')) {
      return MediaType('video', 'x-m4v');
    }

    throw Exception(
      'Video ${file.name} không thuộc định dạng MP4, MOV, WEBM hoặc M4V.',
    );
  }

  Future<http.MultipartFile> _createMultipartFile({
    required String field,
    required XFile file,
    required MediaType contentType,
    required int maxBytes,
    required String categoryLabel,
  }) async {
    final int length = await file.length();

    if (length <= 0) {
      throw Exception('$categoryLabel ${file.name} không có dữ liệu.');
    }

    if (length > maxBytes) {
      final int maxMegabytes = maxBytes ~/ (1024 * 1024);
      throw Exception(
        '$categoryLabel ${file.name} vượt giới hạn $maxMegabytes MB.',
      );
    }

    return http.MultipartFile(
      field,
      file.openRead().cast<List<int>>(),
      length,
      filename: file.name,
      contentType: contentType,
    );
  }

  Future<Map<String, dynamic>> submitReport({
    required String endpoint,
    required String fullName,
    required String phone,
    required String description,
    required String reportType,
    required String severity,
    required String stationName,
    required String locationName,
    required String accessRole,
    required List<XFile> images,
    required List<XFile> videos,
    String email = '',
    String address = '',
    double? latitude,
    double? longitude,
  }) async {
    final http.MultipartRequest request = http.MultipartRequest(
      'POST',
      _reportsUri(endpoint),
    );

    request.fields['full_name'] = fullName.trim();
    request.fields['phone'] = phone.trim();
    request.fields['email'] = email.trim();
    request.fields['message'] = description.trim();
    request.fields['report_type'] = reportType.trim();
    request.fields['severity'] = severity.trim();
    request.fields['address'] = address.trim().isEmpty
        ? '$stationName • $locationName'
        : address.trim();

    if (latitude != null) {
      request.fields['latitude'] = latitude.toString();
    }

    if (longitude != null) {
      request.fields['longitude'] = longitude.toString();
    }

    for (final XFile image in images) {
      request.files.add(
        await _createMultipartFile(
          field: 'images',
          file: image,
          contentType: _imageContentType(image),
          maxBytes: _maxImageBytes,
          categoryLabel: 'Ảnh',
        ),
      );
    }

    for (final XFile video in videos) {
      request.files.add(
        await _createMultipartFile(
          field: 'videos',
          file: video,
          contentType: _videoContentType(video),
          maxBytes: _maxVideoBytes,
          categoryLabel: 'Video',
        ),
      );
    }

    final http.StreamedResponse streamedResponse;

    try {
      streamedResponse =
          await request.send().timeout(const Duration(minutes: 5));
    } on Exception catch (error) {
      throw Exception(
        'Không thể kết nối máy chủ phản ánh: '
        '${error.toString().replaceFirst('Exception: ', '')}',
      );
    }

    final String responseBody = await streamedResponse.stream.bytesToString();

    Map<String, dynamic> payload;

    try {
      final Object? decoded = jsonDecode(responseBody);

      payload = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{'detail': responseBody};
    } on FormatException {
      payload = <String, dynamic>{'detail': responseBody};
    }

    if (streamedResponse.statusCode < 200 ||
        streamedResponse.statusCode >= 300) {
      final String detail = payload['detail']?.toString().trim() ?? '';

      throw Exception(
        detail.isNotEmpty
            ? detail
            : 'Máy chủ từ chối phản ánh '
                '(HTTP ${streamedResponse.statusCode}).',
      );
    }

    return payload;
  }

  void dispose() {}
}
