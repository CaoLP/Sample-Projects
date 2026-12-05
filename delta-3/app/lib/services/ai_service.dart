import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/sensor_snapshot.dart';

class AiService {
  AiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<String> ask({
    required String endpoint,
    required String question,
    required SensorSnapshot snapshot,
  }) async {
    if (endpoint.trim().isEmpty) {
      return _offlineAnswer(question, snapshot);
    }

    final http.Response response = await _client
        .post(
          Uri.parse(endpoint),
          headers: const <String, String>{
            'Content-Type': 'application/json',
          },
          body: jsonEncode(<String, dynamic>{
            'question': question,
            'sensorData': <String, dynamic>{
              'temperature': snapshot.temperature,
              'tds': snapshot.tds,
              'turbidity': snapshot.turbidity,
              'waterLevel': snapshot.waterLevel,
              'flowRate': snapshot.flowRate,
              'pumpCurrent': snapshot.pumpCurrent,
              'pumpRunning': snapshot.pumpRunning,
              'timestamp': snapshot.timestamp.toIso8601String(),
            },
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('Máy chủ AI trả về lỗi ${response.statusCode}.');
    }

    final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is Map<String, dynamic>) {
      return decoded['answer']?.toString() ??
          decoded['message']?.toString() ??
          'Máy chủ AI chưa trả về nội dung.';
    }
    return decoded.toString();
  }

  String _offlineAnswer(String question, SensorSnapshot s) {
    final String q = question.toLowerCase();
    if (q.contains('độ đục') || q.contains('turbidity')) {
      return 'Độ đục hiện tại là ${s.turbidity.toStringAsFixed(1)} NTU. '
          'Nếu giá trị tăng nhanh, hãy kiểm tra bùn cặn, nước mưa cuốn trôi, '
          'rác hữu cơ và vệ sinh đầu dò TH204.';
    }
    if (q.contains('tds')) {
      return 'TDS hiện tại là ${s.tds.toStringAsFixed(0)} ppm. '
          'Hãy theo dõi xu hướng thay vì chỉ nhìn một mẫu. TDS tăng có thể '
          'liên quan đến khoáng hòa tan, nước thải hoặc sai lệch hiệu chuẩn.';
    }
    if (RegExp(r'(^|[^a-zà-ỹ])ph([^a-zà-ỹ]|$)').hasMatch(q)) {
      if (!s.ph.isFinite) return 'Trạm chưa gửi số đo pH (cần lắp cảm biến pH và cập nhật ESP32).';
      return 'pH hiện tại là ${s.ph.toStringAsFixed(1)}. Nước mặt thường nằm trong khoảng 6,5 – 8,5; '
          'pH giảm hoặc tăng đột ngột khi trời không mưa là dấu hiệu nên kiểm tra nguồn xả thải.';
    }
    if (q.contains('ngập') || q.contains('hố ga') || q.contains('triều')) {
      return 'Xem tab Bản đồ ngập: màu vàng là nước từ 10 cm, đỏ là từ 30 cm (không nên đi qua). '
          'Hố ga báo triều dâng nghĩa là cống chính đã đầy, 2 đường thoát đóng một chiều để nước biển không vào phố.';
    }
    if (q.contains('bơm') || q.contains('pump')) {
      if (s.pumpRunning && s.flowRate < 0.5) {
        return 'Bơm đang được báo chạy nhưng lưu lượng rất thấp. Có khả năng '
            'kẹt cánh bơm, hở đường hút, thiếu nước mồi hoặc cảm biến lưu lượng '
            'không phát xung. Nên dừng bơm để bảo vệ và kiểm tra đường ống.';
      }
      return 'Bơm hiện ${s.pumpRunning ? 'đang chạy' : 'đang dừng'}, lưu lượng '
          '${s.flowRate.toStringAsFixed(1)} L/phút và dòng '
          '${s.pumpCurrent.toStringAsFixed(2)} A.';
    }
    if (q.contains('tóm tắt') || q.contains('tình trạng')) {
      return 'Tóm tắt trạm: nhiệt độ ${s.temperature.toStringAsFixed(1)} °C, '
          'TDS ${s.tds.toStringAsFixed(0)} ppm, độ đục '
          '${s.turbidity.toStringAsFixed(1)} NTU, mực nước '
          '${s.waterLevel.toStringAsFixed(0)} cm và lưu lượng '
          '${s.flowRate.toStringAsFixed(1)} L/phút'
          '${s.ph.isFinite ? ', pH ${s.ph.toStringAsFixed(1)}' : ''}. '
          '${s.turbidity > 10 ? 'Cần chú ý độ đục đang cao.' : 'Các chỉ số chính đang ổn định.'}';
    }
    return 'Tôi đang chạy ở chế độ phân tích cục bộ. Bạn có thể hỏi về TDS, '
        'độ đục, nhiệt độ, mực nước, lưu lượng, bơm hoặc yêu cầu tóm tắt tình trạng trạm.';
  }

  void dispose() => _client.close();
}
