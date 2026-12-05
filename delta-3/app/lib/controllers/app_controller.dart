import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/access_role.dart';
import '../models/ai_message.dart';
import '../models/alert_item.dart';
import '../models/flood_beacon.dart';
import '../models/manhole.dart';
import '../models/history_point.dart';
import '../models/pump_state.dart';
import '../models/sensor_snapshot.dart';
import '../models/station.dart';
import '../services/ai_service.dart';
import '../services/mqtt_service.dart';

class AppController extends ChangeNotifier {
  static const String _defaultReportServerUrl =
      'https://aqua-sentinel-admin-server.onrender.com';

  AppController({MqttService? mqttService, AiService? aiService})
      : _mqttService = mqttService ?? MqttService(),
        _aiService = aiService ?? AiService();

  final MqttService _mqttService;
  final AiService _aiService;

  StreamSubscription<Map<String, dynamic>>? _telemetrySubscription;
  StreamSubscription<Map<String, dynamic>>? _alertSubscription;
  StreamSubscription<Map<String, dynamic>>? _pumpAckSubscription;

  bool initialized = false;
  bool mqttConnecting = false;
  bool mqttConnected = false;
  bool hasTelemetry = false;
  String? mqttError;
  int selectedTab = 0;
  String selectedStationId = AppConstants.defaultStationId;
  String languageCode = 'vi';

  AccessRole? accessRole;
  String memberName = '';

  String brokerHost = AppConstants.defaultBroker;
  int brokerPort = AppConstants.defaultBrokerPort;
  String mqttUsername = '';
  String mqttPassword = '';
  bool mqttTls = false;
  String aiEndpoint = '';
  String reportServerUrl = _defaultReportServerUrl;

  late List<Station> stations;
  late List<FloodBeacon> beacons;
  late List<Manhole> manholes;

  /// Chế độ mô phỏng một cơn mưa để trình diễn khi chưa có thiết bị thật.
  bool demoMode = false;
  Timer? _demoTimer;
  int _demoTick = 0;
  DateTime? _lastRealStationData;
  late List<HistoryPoint> history;
  late List<AlertItem> alerts;
  late PumpState pump;
  final List<AiMessage> aiMessages = <AiMessage>[];

  DateTime? _lastAutoHistorySave;

  Station get selectedStation => stations.firstWhere(
        (Station station) => station.id == selectedStationId,
        orElse: () => stations.first,
      );

  bool get isManager => accessRole == AccessRole.environmentalManager;
  bool get canControlPump => accessRole?.canControlPump ?? false;
  String get accessLabel => accessRole?.title ?? 'Chưa chọn cấp truy cập';

  Future<void> initialize() async {
    if (initialized) return;
    _seedInitialState();
    await _loadSettings();
    await _loadHistory();
    _listenMqttStreams();
    initialized = true;
    notifyListeners();

    // Tự kết nối đúng broker/topic của ESP32 số 2. Nếu mạng chưa sẵn sàng,
    // giao diện vẫn hoạt động và người dùng có thể kết nối lại trong Cài đặt.
    unawaited(_autoConnectMqtt());
    if (demoMode) _startDemo();
  }

  void _seedInitialState() {
    final SensorSnapshot empty = SensorSnapshot.empty();
    stations = <Station>[
      Station(
        id: 'station_01',
        name: 'Trạm Tam Xuân',
        locationName: 'Tam Xuân, Núi Thành, Quảng Nam',
        latitude: 15.5882,
        longitude: 108.4382,
        score: 0,
        online: false,
        snapshot: empty,
      ),
      Station(
        id: 'station_02',
        name: 'Trạm Núi Thành',
        locationName: 'Núi Thành, Quảng Nam',
        latitude: 15.4561,
        longitude: 108.4185,
        score: 0,
        online: false,
        snapshot: empty,
      ),
      Station(
        id: 'station_03',
        name: 'Trạm Tam Xuân 2',
        locationName: 'Tam Xuân 2, Núi Thành, Đà Nẵng',
        latitude: 15.8794,
        longitude: 108.3350,
        score: 0,
        online: false,
        snapshot: empty,
      ),
    ];

    // Vị trí hộp cứu hộ và hố ga ban đầu dùng cho bản đồ; khi thiết bị thật gửi
    // gói có lat/lng thì vị trí được cập nhật theo gói.
    beacons = <FloodBeacon>[
      const FloodBeacon(id: 'B01', name: 'Hộp cứu hộ B01', latitude: 16.0597, longitude: 108.2129),
      const FloodBeacon(id: 'B02', name: 'Hộp cứu hộ B02', latitude: 16.0628, longitude: 108.2071),
      const FloodBeacon(id: 'B03', name: 'Hộp cứu hộ B03', latitude: 16.0571, longitude: 108.2045),
      const FloodBeacon(id: 'B04', name: 'Hộp cứu hộ B04', latitude: 16.0546, longitude: 108.2112),
      const FloodBeacon(id: 'B05', name: 'Hộp cứu hộ B05', latitude: 16.0655, longitude: 108.2133),
      const FloodBeacon(id: 'B06', name: 'Hộp cứu hộ B06', latitude: 16.0603, longitude: 108.2189),
    ];
    manholes = <Manhole>[
      const Manhole(id: 'H01', name: 'Hố ga H01', latitude: 16.0590, longitude: 108.2100),
      const Manhole(id: 'H02', name: 'Hố ga H02', latitude: 16.0620, longitude: 108.2160),
      const Manhole(id: 'H03', name: 'Hố ga H03', latitude: 16.0560, longitude: 108.2075),
    ];

    pump = const PumpState(
      mode: PumpMode.automatic,
      running: false,
      current: 0,
      runtime: Duration.zero,
      lastReason: 'Đang chờ trạng thái từ trạm quan trắc',
    );

    alerts = <AlertItem>[];
    history = <HistoryPoint>[];

    aiMessages.add(
      AiMessage(
        text:
            'Xin chào, tôi là DELTA AI. Tôi có thể phân tích dữ liệu quan trắc, '
            'tình trạng hố ga, mức ngập và giải thích các cảnh báo.',
        isUser: false,
        time: DateTime.now(),
      ),
    );
  }

  Future<void> _loadSettings() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    brokerHost = prefs.getString('brokerHost') ?? brokerHost;
    brokerPort = prefs.getInt('brokerPort') ?? brokerPort;
    mqttUsername = prefs.getString('mqttUsername') ?? '';
    mqttPassword = prefs.getString('mqttPassword') ?? '';
    mqttTls = prefs.getBool('mqttTls') ?? false;
    aiEndpoint = prefs.getString('aiEndpoint') ?? '';
    final String savedReportServerUrl =
        prefs.getString('reportServerUrl')?.trim() ?? '';
    const Set<String> legacyReportServerUrls = <String>{
      'http://192.168.1.9:8000',
      'http://127.0.0.1:8000',
      'http://localhost:8000',
    };
    final bool shouldUseOnlineReportServer = savedReportServerUrl.isEmpty ||
        legacyReportServerUrls.contains(savedReportServerUrl);

    reportServerUrl = shouldUseOnlineReportServer
        ? _defaultReportServerUrl
        : savedReportServerUrl;

    if (shouldUseOnlineReportServer) {
      await prefs.setString('reportServerUrl', reportServerUrl);
    }
    languageCode = prefs.getString('languageCode') ?? 'vi';
    // Build với --dart-define=DEMO=true để bản trình diễn bật sẵn mô phỏng lần đầu mở app.
    demoMode = prefs.getBool('demoMode') ?? const bool.fromEnvironment('DEMO');
    selectedStationId =
        prefs.getString('selectedStationId') ?? selectedStationId;
  }

  Future<void> _loadHistory() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString('sensorHistory');
    if (raw == null || raw.isEmpty) return;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return;
      history = decoded
          .whereType<Map>()
          .map(
            (Map item) => HistoryPoint.fromJson(
              item.map(
                (Object? key, Object? value) =>
                    MapEntry<String, dynamic>(key.toString(), value),
              ),
            ),
          )
          .toList()
        ..sort((HistoryPoint a, HistoryPoint b) => a.time.compareTo(b.time));
    } catch (_) {
      history = <HistoryPoint>[];
    }
  }

  Future<void> _persistHistory() async {
    const int maxRecords = 5000;
    if (history.length > maxRecords) {
      history.removeRange(0, history.length - maxRecords);
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'sensorHistory',
      jsonEncode(history.map((HistoryPoint point) => point.toJson()).toList()),
    );
  }

  Future<void> saveSettings() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('brokerHost', brokerHost);
    await prefs.setInt('brokerPort', brokerPort);
    await prefs.setString('mqttUsername', mqttUsername);
    await prefs.setString('mqttPassword', mqttPassword);
    await prefs.setBool('mqttTls', mqttTls);
    await prefs.setString('aiEndpoint', aiEndpoint);
    await prefs.setString('reportServerUrl', reportServerUrl);
    await prefs.setString('languageCode', languageCode);
    await prefs.setBool('demoMode', demoMode);
    await prefs.setString('selectedStationId', selectedStationId);
  }

  void _listenMqttStreams() {
    _telemetrySubscription = _mqttService.telemetryStream.listen(
      (Map<String, dynamic> json) {
        mqttConnected = true;
        mqttError = null;
        final String kind = json['kind']?.toString().toLowerCase() ?? '';
        if (kind == 'beacon' || kind == 'flood') {
          _applyBeacon(json);
          return;
        }
        if (kind == 'manhole' || kind == 'hoga') {
          _applyManhole(json);
          return;
        }
        _lastRealStationData = DateTime.now();
        final SensorSnapshot snapshot = SensorSnapshot.fromJson(json);
        final String stationId = _resolveTelemetryStationId(json);
        hasTelemetry = true;
        mqttConnected = true;
        mqttError = null;
        _replaceStationSnapshot(stationId, snapshot, online: true);
        _appendHistoryAutomatically(snapshot);
        _evaluateAlerts(snapshot, stationId: stationId);
      },
    );

    _alertSubscription = _mqttService.alertStream.listen(
      (Map<String, dynamic> json) {
        final String stationId = _resolveTelemetryStationId(json);
        alerts.insert(
          0,
          AlertItem(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            stationId: stationId,
            title: json['title']?.toString() ?? 'Cảnh báo từ trạm',
            message: json['message']?.toString() ?? jsonEncode(json),
            severity: _parseSeverity(json['severity']?.toString()),
            createdAt: DateTime.now(),
          ),
        );
        notifyListeners();
      },
    );

    _pumpAckSubscription = _mqttService.pumpAckStream.listen(
      (Map<String, dynamic> json) {
        final bool running = _boolValue(json['running'] ?? json['power']);
        pump = pump.copyWith(
          running: running,
          current: _doubleValue(json['current'], fallback: pump.current),
          lastReason: json['message']?.toString() ?? 'ESP32 đã xác nhận lệnh',
        );
        notifyListeners();
      },
    );
  }

  double _doubleValue(Object? value, {double fallback = 0}) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }

  bool _boolValue(Object? value) {
    if (value is bool) return value;
    if (value is num) return value >= 0.5;
    final String text = value?.toString().trim().toLowerCase() ?? '';
    return text == 'true' || text == '1' || text == 'on';
  }

  AlertSeverity _parseSeverity(String? value) {
    switch (value?.toLowerCase()) {
      case 'critical':
      case 'danger':
        return AlertSeverity.critical;
      case 'warning':
        return AlertSeverity.warning;
      default:
        return AlertSeverity.info;
    }
  }

  Future<void> _autoConnectMqtt() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (mqttConnected || mqttConnecting) return;
    try {
      await connectMqtt();
    } catch (_) {
      // Lỗi đã được lưu trong mqttError; không làm gián đoạn giao diện.
    }
  }

  String _resolveTelemetryStationId(Map<String, dynamic> json) {
    final String candidate = json['stationId']?.toString().trim() ?? '';
    final bool exists =
        stations.any((Station station) => station.id == candidate);
    return exists ? candidate : AppConstants.defaultStationId;
  }

  void _replaceStationSnapshot(
    String stationId,
    SensorSnapshot snapshot, {
    required bool online,
  }) {
    final int index =
        stations.indexWhere((Station station) => station.id == stationId);
    if (index < 0) return;
    final double score = calculateScore(snapshot);
    stations[index] = stations[index].copyWith(
      snapshot: snapshot,
      score: score,
      online: online,
    );
    pump = pump.copyWith(
      running: snapshot.pumpRunning,
      current: snapshot.pumpCurrent,
      lastReason: snapshot.pumpRunning
          ? 'Bơm đang hoạt động theo trạng thái ESP32'
          : 'Bơm đang dừng theo trạng thái ESP32',
    );
    notifyListeners();
  }

  void _appendHistoryAutomatically(SensorSnapshot snapshot) {
    final DateTime now = snapshot.timestamp;
    if (_lastAutoHistorySave != null &&
        now.difference(_lastAutoHistorySave!).inSeconds < 10) {
      return;
    }
    _lastAutoHistorySave = now;
    _appendHistory(snapshot);
  }

  void _appendHistory(SensorSnapshot snapshot) {
    history.add(
      HistoryPoint(
        time: snapshot.timestamp,
        temperature: snapshot.temperature,
        tds: snapshot.tds,
        turbidity: snapshot.turbidity,
        waterLevel: snapshot.waterLevel,
        flowRate: snapshot.flowRate,
        ph: snapshot.ph,
      ),
    );
    unawaited(_persistHistory());
    notifyListeners();
  }

  Future<void> saveCurrentSnapshotToHistory() async {
    if (!hasTelemetry || !selectedStation.online) {
      throw StateError(
        'Trạm đang chọn chưa có dữ liệu MQTT để lưu.',
      );
    }
    _appendHistory(
      selectedStation.snapshot.copyWith(timestamp: DateTime.now()),
    );
    await _persistHistory();
  }

  Future<void> clearHistory() async {
    history.clear();
    await _persistHistory();
    notifyListeners();
  }

  void _evaluateAlerts(
    SensorSnapshot snapshot, {
    required String stationId,
  }) {
    final Station sourceStation = stations.firstWhere(
      (Station station) => station.id == stationId,
      orElse: () => selectedStation,
    );
    void addAlert(
      String key,
      String title,
      String message,
      AlertSeverity severity,
    ) {
      final DateTime now = DateTime.now();
      final bool recentlyAdded = alerts.any(
        (AlertItem item) =>
            item.id.startsWith(key) &&
            now.difference(item.createdAt) < const Duration(minutes: 10),
      );
      if (recentlyAdded) return;
      alerts.insert(
        0,
        AlertItem(
          id: '${key}_${now.microsecondsSinceEpoch}',
          stationId: stationId,
          title: title,
          message: message,
          severity: severity,
          createdAt: now,
        ),
      );
    }

    if (snapshot.turbidity >= 10) {
      addAlert(
        'turbidity',
        'Độ đục vượt ngưỡng',
        'Độ đục tại ${sourceStation.name} đạt '
            '${snapshot.turbidity.toStringAsFixed(1)} NTU.',
        AlertSeverity.critical,
      );
    }
    if (snapshot.tds >= 500) {
      addAlert(
        'tds',
        'TDS ở mức cao',
        'TDS tại ${sourceStation.name} đạt '
            '${snapshot.tds.toStringAsFixed(0)} ppm.',
        snapshot.tds >= 800 ? AlertSeverity.critical : AlertSeverity.warning,
      );
    }
    if (snapshot.ph.isFinite && (snapshot.ph < 6.5 || snapshot.ph > 8.5)) {
      addAlert(
        'ph',
        'pH ngoài khoảng an toàn',
        'pH tại ${sourceStation.name} là ${snapshot.ph.toStringAsFixed(1)} '
            '(khoảng thường gặp của nước mặt: 6,5 – 8,5).',
        (snapshot.ph < 5.5 || snapshot.ph > 9.5)
            ? AlertSeverity.critical
            : AlertSeverity.warning,
      );
    }
    if (snapshot.temperature >= 32) {
      addAlert(
        'temperature',
        'Nhiệt độ nước tăng cao',
        'Nhiệt độ nước đạt ${snapshot.temperature.toStringAsFixed(1)} °C.',
        AlertSeverity.warning,
      );
    }
    if (snapshot.waterLevel < 15) {
      addAlert(
        'waterLevel',
        'Mực nước quá thấp',
        'Mực nước chỉ còn ${snapshot.waterLevel.toStringAsFixed(0)} cm.',
        AlertSeverity.critical,
      );
    }
    if (snapshot.pumpRunning && snapshot.flowRate < 0.5) {
      addAlert(
        'pumpFlow',
        'Bơm chạy nhưng không có lưu lượng',
        'Cần kiểm tra đường hút, đường ống và nguồn nước của bơm.',
        AlertSeverity.critical,
      );
    }
    notifyListeners();
  }

  double calculateScore(SensorSnapshot snapshot) {
    double score = 100;
    score -= (snapshot.turbidity - 5).clamp(0, 30) * 2.0;
    score -= ((snapshot.tds - 500).clamp(0, 1000) / 25);
    if (snapshot.temperature > 32) score -= 8;
    if (snapshot.waterLevel < 20) score -= 18;
    if (snapshot.ph.isFinite) score -= ((snapshot.ph - 7.0).abs() - 1.0).clamp(0, 3) * 8;
    if (snapshot.pumpRunning && snapshot.flowRate < 0.5) score -= 20;
    return score.clamp(0, 100).toDouble();
  }

  Future<void> connectMqtt() async {
    if (mqttConnecting) return;
    mqttConnecting = true;
    mqttError = null;
    notifyListeners();
    try {
      await _mqttService.connect(
        host: brokerHost,
        port: brokerPort,
        clientId: 'aquasentinel_app_${DateTime.now().millisecondsSinceEpoch}',
        useTls: mqttTls,
        username: mqttUsername,
        password: mqttPassword,
        telemetryTopic: AppConstants.telemetryTopic,
        alertTopic: AppConstants.alertTopic,
        pumpAckTopic: AppConstants.pumpAckTopic,
      );
      mqttConnected = true;
    } catch (error) {
      mqttConnected = false;
      mqttError = error.toString();
      rethrow;
    } finally {
      mqttConnecting = false;
      notifyListeners();
    }
  }

  Future<void> disconnectMqtt() async {
    await _mqttService.disconnect();
    mqttConnected = false;
    notifyListeners();
  }

  Future<void> setSelectedStation(String stationId) async {
    selectedStationId = stationId;
    final SensorSnapshot snapshot = selectedStation.snapshot;
    pump = pump.copyWith(
      running: snapshot.pumpRunning,
      current: snapshot.pumpCurrent,
    );
    await saveSettings();
    notifyListeners();
  }

  void setSelectedTab(int index) {
    selectedTab = index;
    notifyListeners();
  }

  void enterAsCitizen() {
    accessRole = AccessRole.citizen;
    memberName = 'Người dân';
    selectedTab = 0;
    notifyListeners();
  }

  bool loginEnvironmentalManager({
    required String name,
    required String password,
  }) {
    final bool validName =
        name.trim().toLowerCase() == AppConstants.managerName.toLowerCase();
    final bool validPassword = AppConstants.managerPassword.isNotEmpty &&
        password.trim().toLowerCase() ==
            AppConstants.managerPassword.toLowerCase();
    if (!validName || !validPassword) return false;
    accessRole = AccessRole.environmentalManager;
    memberName = AppConstants.managerName;
    selectedTab = 0;
    notifyListeners();
    return true;
  }

  void clearAccessRole() {
    accessRole = null;
    memberName = '';
    selectedTab = 0;
    notifyListeners();
  }

  Future<void> setPumpMode(PumpMode mode) async {
    if (!canControlPump) {
      throw StateError('Tài khoản không có quyền điều khiển máy bơm.');
    }
    pump = pump.copyWith(
      mode: mode,
      lastReason: mode == PumpMode.automatic
          ? 'Yêu cầu chuyển sang chế độ tự động'
          : mode == PumpMode.manual
              ? 'Yêu cầu chuyển sang chế độ thủ công'
              : 'Yêu cầu tắt hệ thống bơm',
    );
    notifyListeners();
    await _publishPumpCommand();
  }

  Future<void> setPumpRunning(bool running) async {
    if (!canControlPump) {
      throw StateError('Tài khoản không có quyền điều khiển máy bơm.');
    }
    if (pump.mode != PumpMode.manual) {
      throw StateError('Chỉ điều khiển trực tiếp ở chế độ thủ công.');
    }
    if (running && selectedStation.snapshot.waterLevel < 15) {
      throw StateError('Mực nước quá thấp, không thể bật bơm.');
    }
    pump = pump.copyWith(
      lastReason: running
          ? 'Đã gửi yêu cầu bật bơm, chờ ESP32 xác nhận'
          : 'Đã gửi yêu cầu tắt bơm, chờ ESP32 xác nhận',
    );
    notifyListeners();
    await _publishPumpCommand(powerOverride: running);
  }

  Future<void> _publishPumpCommand({bool? powerOverride}) async {
    if (!mqttConnected) {
      throw StateError('MQTT chưa kết nối, chưa thể gửi lệnh tới ESP32.');
    }
    _mqttService.publishJson(
      AppConstants.pumpCommandTopic,
      <String, dynamic>{
        'mode': pump.mode.name,
        'power': powerOverride ?? pump.running,
        'requestId': DateTime.now().microsecondsSinceEpoch.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  void resolveAlert(String id) {
    final int index = alerts.indexWhere((AlertItem item) => item.id == id);
    if (index < 0) return;
    alerts[index] = alerts[index].copyWith(resolved: true);
    notifyListeners();
  }

  Future<void> askAi(String question) async {
    final String cleaned = question.trim();
    if (cleaned.isEmpty) return;
    aiMessages
        .add(AiMessage(text: cleaned, isUser: true, time: DateTime.now()));
    notifyListeners();
    try {
      final String answer = await _aiService.ask(
        endpoint: aiEndpoint,
        question: cleaned,
        snapshot: selectedStation.snapshot,
      );
      aiMessages
          .add(AiMessage(text: answer, isUser: false, time: DateTime.now()));
    } catch (error) {
      aiMessages.add(
        AiMessage(
          text: 'Không thể kết nối máy chủ AI: $error',
          isUser: false,
          time: DateTime.now(),
        ),
      );
    }
    notifyListeners();
  }

  Future<void> updateSettings({
    required String broker,
    required int port,
    required String username,
    required String password,
    required bool tls,
    required String endpoint,
    required String reportEndpoint,
  }) async {
    brokerHost = broker.trim();
    brokerPort = port;
    mqttUsername = username.trim();
    mqttPassword = password;
    mqttTls = tls;
    aiEndpoint = endpoint.trim();
    reportServerUrl = reportEndpoint.trim();
    await saveSettings();
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    languageCode = code;
    await saveSettings();
    notifyListeners();
  }

  // ---------------- DELTA-3: hộp cứu hộ, hố ga ----------------

  FloodBeacon? get deepestBeacon {
    final List<FloodBeacon> live = beacons.where((FloodBeacon b) => b.online).toList();
    if (live.isEmpty) return null;
    return live.reduce((FloodBeacon a, FloodBeacon b) => a.depthCm >= b.depthCm ? a : b);
  }

  int get beaconsInDanger => beacons.where((FloodBeacon b) => b.online && b.level == 2).length;
  int get beaconsSos => beacons.where((FloodBeacon b) => b.online && b.sos).length;
  int get manholesTide => manholes.where((Manhole m) => m.online && m.tide).length;
  int get manholesToClean => manholes.where((Manhole m) => m.online && m.needsCleaning).length;

  double? _num(Object? v) => v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '');

  /// Gói từ gateway: {"kind":"beacon","id":"B01","depth":12,"sos":false,"lat":..,"lng":..}
  void _applyBeacon(Map<String, dynamic> json) {
    final String id = json['id']?.toString() ?? '';
    if (id.isEmpty) return;
    final double depth = math.max(0, _num(json['depth']) ?? 0);
    final bool sos = _boolValue(json['sos']);
    final double? lat = _num(json['lat']), lng = _num(json['lng']);
    int i = beacons.indexWhere((FloodBeacon b) => b.id == id);
    if (i < 0) {
      if (lat == null || lng == null) return; // chưa biết vị trí thì chưa vẽ được
      beacons.add(FloodBeacon(id: id, name: 'Hộp cứu hộ $id', latitude: lat, longitude: lng));
      i = beacons.length - 1;
    } else if (lat != null && lng != null) {
      final FloodBeacon b = beacons[i];
      beacons[i] = FloodBeacon(id: b.id, name: b.name, latitude: lat, longitude: lng,
          depthCm: b.depthCm, sos: b.sos, online: b.online, updatedAt: b.updatedAt);
    }
    final int oldLevel = beacons[i].online ? beacons[i].level : 0;
    beacons[i] = beacons[i].copyWith(depthCm: depth, sos: sos, online: true, updatedAt: DateTime.now());
    final FloodBeacon b = beacons[i];
    if (sos) {
      _addAlertOnce('sos_${b.id}', 'SOS tại ${b.name}',
          'Người dân bấm nút SOS. Độ sâu nước tại chỗ: ${b.depthCm.toStringAsFixed(0)} cm.',
          AlertSeverity.critical, b.id);
    }
    if (b.level > oldLevel && b.level >= 1) {
      _addAlertOnce('flood_${b.id}_${b.level}',
          b.level == 2 ? 'Ngập nguy hiểm tại ${b.name}' : 'Nước đang dâng tại ${b.name}',
          'Độ sâu ${b.depthCm.toStringAsFixed(0)} cm. Đèn tháp đã chuyển ${b.level == 2 ? 'ĐỎ' : 'VÀNG'}.',
          b.level == 2 ? AlertSeverity.critical : AlertSeverity.warning, b.id);
    }
    notifyListeners();
  }

  /// Gói từ gateway: {"kind":"manhole","id":"H01","basket":40,"tide":false}
  void _applyManhole(Map<String, dynamic> json) {
    final String id = json['id']?.toString() ?? '';
    final int i = manholes.indexWhere((Manhole m) => m.id == id);
    if (i < 0) return;
    final bool wasTide = manholes[i].online && manholes[i].tide;
    manholes[i] = manholes[i].copyWith(
      basketPct: (_num(json['basket']) ?? manholes[i].basketPct).clamp(0, 100).toDouble(),
      tide: _boolValue(json['tide']),
      online: true,
      updatedAt: DateTime.now(),
    );
    final Manhole m = manholes[i];
    if (m.tide && !wasTide) {
      _addAlertOnce('tide_${m.id}', 'Triều dâng vào cống tại ${m.name}',
          'Ống đo triều báo nước cống chính đã dâng. Hai đường thoát đã đóng một chiều; '
              'hộp cứu hộ khu vực chuyển VÀNG sớm.',
          AlertSeverity.warning, m.id);
    }
    if (m.needsCleaning) {
      _addAlertOnce('basket_${m.id}', 'Giỏ rác ${m.name} đầy ${m.basketPct.toStringAsFixed(0)}%',
          'Cần rút module giỏ rác qua nắp gang trước cơn mưa tiếp theo.', AlertSeverity.info, m.id);
    }
    notifyListeners();
  }

  void _addAlertOnce(String key, String title, String message, AlertSeverity severity, String sourceId) {
    final DateTime now = DateTime.now();
    if (alerts.any((AlertItem a) => a.id.startsWith('${key}_') && now.difference(a.createdAt) < const Duration(minutes: 10))) {
      return;
    }
    alerts.insert(0, AlertItem(id: '${key}_${now.microsecondsSinceEpoch}', stationId: sourceId,
        title: title, message: message, severity: severity, createdAt: now));
  }

  Future<void> setDemoMode(bool value) async {
    demoMode = value;
    if (value) {
      _startDemo();
    } else {
      _demoTimer?.cancel();
      _demoTimer = null;
      beacons = beacons.map((FloodBeacon b) => b.copyWith(online: false, sos: false, depthCm: 0)).toList();
      manholes = manholes.map((Manhole m) => m.copyWith(online: false, tide: false)).toList();
      history = <HistoryPoint>[];
      await _loadHistory(); // bỏ các điểm mô phỏng, lấy lại lịch sử thật đã lưu
    }
    await saveSettings();
    notifyListeners();
  }

  /// Mô phỏng 1 cơn mưa kéo dài 2 phút, lặp lại: nước dâng, triều vào cống, SOS, rồi rút.
  void _startDemo() {
    _demoTimer?.cancel();
    _demoTick = 0;
    _demoTimer = Timer.periodic(const Duration(seconds: 2), (_) => _demoStep());
    _demoStep();
  }

  void _demoStep() {
    _demoTick++;
    final double phase = (_demoTick % 60) / 60; // 0..1 trong 2 phút
    final double rain = math.max(0, math.sin(phase * math.pi)); // lên rồi xuống
    const List<double> lowSpot = <double>[1.0, 0.55, 0.8, 0.35, 0.2, 0.6]; // độ trũng tương đối
    for (int i = 0; i < beacons.length; i++) {
      final double k = i < lowSpot.length ? lowSpot[i] : 0.5;
      final double depth = math.max(0, rain * 48 * k - 4 + math.sin(_demoTick * 0.7 + i) * 1.5);
      _applyBeacon(<String, dynamic>{'id': beacons[i].id, 'depth': depth, 'sos': i == 0 && rain > 0.92});
    }
    for (int i = 0; i < manholes.length; i++) {
      _applyManhole(<String, dynamic>{
        'id': manholes[i].id,
        'basket': math.min(100, 20 + i * 25 + phase * 40),
        'tide': i == 1 && phase > 0.45 && phase < 0.8,
      });
    }
    final bool realRecently = _lastRealStationData != null &&
        DateTime.now().difference(_lastRealStationData!) < const Duration(minutes: 2);
    if (!realRecently) {
      final SensorSnapshot sim = SensorSnapshot(
        temperature: 27.5 + math.sin(_demoTick / 9),
        tds: 160 + 220 * rain * 0.3 + (phase > 0.85 ? 420 : 0), // cuối chu kỳ: giả lập xả thải lén
        turbidity: 4 + 30 * rain,
        waterLevel: 60 + 45 * rain,
        flowRate: 6 + 18 * rain,
        ph: phase > 0.85 ? 5.9 : 7.1 - 0.4 * rain,
        pumpCurrent: 0,
        pumpRunning: phase > 0.85,
        rssi: -78,
        timestamp: DateTime.now(),
      );
      hasTelemetry = true;
      _replaceStationSnapshot(AppConstants.defaultStationId, sim, online: true);
      _evaluateAlerts(sim, stationId: AppConstants.defaultStationId);
      // Lịch sử mô phỏng chỉ giữ trong bộ nhớ (không lưu máy) để tab Quan trắc có biểu đồ khi trình diễn.
      if (_demoTick % 3 == 0) {
        history.add(HistoryPoint(time: sim.timestamp, temperature: sim.temperature, tds: sim.tds,
            turbidity: sim.turbidity, waterLevel: sim.waterLevel, flowRate: sim.flowRate, ph: sim.ph));
        if (history.length > 2000) history.removeAt(0);
      }
    }
  }

  @override
  void dispose() {
    _demoTimer?.cancel();
    _telemetrySubscription?.cancel();
    _alertSubscription?.cancel();
    _pumpAckSubscription?.cancel();
    _mqttService.dispose();
    _aiService.dispose();
    super.dispose();
  }
}
