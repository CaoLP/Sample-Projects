/*
  AquaSentinel_AI - ESP32 so 2 (LoRa <-> MQTT gateway)
  Vai tro:
  - Nhan telemetry CSV tu ESP32 so 1 qua LoRa.
  - Publish JSON len broker HiveMQ topic enviguard/sensor.
  - Nhan lenh bom tu app qua enviguard/pump/set.
  - Chuyen lenh ve ESP32 so 1 qua LoRa va publish ACK len enviguard/pump/ack.

  Thu vien: PubSubClient, ArduinoJson, LoRa
*/

#include <WiFi.h>
#include <PubSubClient.h>
#include <ArduinoJson.h>
#include <SPI.h>
#include <LoRa.h>

const char* WIFI_SSID = "YOUR_WIFI";
const char* WIFI_PASSWORD = "YOUR_PASSWORD";

const char* MQTT_HOST = "broker.hivemq.com";
const int MQTT_PORT = 1883;
const char* TOPIC_TELEMETRY = "enviguard/sensor";
const char* TOPIC_ALERT = "enviguard/alert";
const char* TOPIC_PUMP_SET = "enviguard/pump/set";
const char* TOPIC_PUMP_ACK = "enviguard/pump/ack";

#define LORA_SCK   18
#define LORA_MISO  19
#define LORA_MOSI  23
#define LORA_SS     5
#define LORA_RST   14
#define LORA_DIO0  26
#define LORA_FREQUENCY 433E6

WiFiClient wifiClient;
PubSubClient mqtt(wifiClient);

float temperature = 0.0f;
float tds = 0.0f;
float turbidity = 0.0f;
float flow = 0.0f;
float depth = 0.0f;
bool pumpRunning = false;
bool hasValidData = false;
float ph = 0.0f;
bool hasPh = false;

unsigned long lastMqttAttempt = 0;
unsigned long lastWiFiAttempt = 0;
const unsigned long MQTT_RETRY_INTERVAL = 2000UL;
const unsigned long WIFI_RETRY_INTERVAL = 5000UL;

void initLoRa() {
  SPI.begin(LORA_SCK, LORA_MISO, LORA_MOSI, LORA_SS);
  LoRa.setPins(LORA_SS, LORA_RST, LORA_DIO0);
  while (!LoRa.begin(LORA_FREQUENCY)) {
    Serial.println("LoRa init failed");
    delay(1000);
  }
  Serial.println("LoRa ready");
}

void maintainWiFi() {
  if (WiFi.status() == WL_CONNECTED) return;
  if (millis() - lastWiFiAttempt < WIFI_RETRY_INTERVAL) return;
  lastWiFiAttempt = millis();
  WiFi.disconnect();
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
}

void reconnectMqtt() {
  if (WiFi.status() != WL_CONNECTED || mqtt.connected()) return;
  if (millis() - lastMqttAttempt < MQTT_RETRY_INTERVAL) return;
  lastMqttAttempt = millis();

  const uint64_t chipId = ESP.getEfuseMac();
  const String clientId = "AquaSentinelGateway_" +
                          String(static_cast<uint32_t>(chipId), HEX);
  if (mqtt.connect(clientId.c_str())) {
    mqtt.subscribe(TOPIC_PUMP_SET, 1);
    Serial.println("MQTT connected");
  } else {
    Serial.print("MQTT connect failed: ");
    Serial.println(mqtt.state());
  }
}

bool parseTelemetryCsv(const String& packet) {
  // 6 trường (trạm cũ) hoặc 7 trường (thêm pH): temperature,tds,turbidity,flow,depth,pump[,ph]
  float values[7];
  int count = 0, start = 0;
  while (true) {
    int comma = packet.indexOf(',', start);
    const bool last = comma < 0;
    if (last) comma = packet.length();
    String value = packet.substring(start, comma);
    value.trim();
    if (value.isEmpty() || count == 7) return false;   // trường rỗng hoặc quá 7 trường
    const char first = value.charAt(0);
    if (!(isDigit(first) || first == '-' || first == '.')) return false;  // gói chữ (D,/SOS,/H,) không phải trạm nước
    values[count++] = value.toFloat();
    if (last) break;
    start = comma + 1;
  }
  if (count < 6) return false;
  hasPh = count == 7;
  ph = hasPh ? values[6] : 0;

  temperature = values[0];
  tds = values[1];
  turbidity = values[2];
  flow = values[3];
  depth = values[4];
  pumpRunning = values[5] >= 0.5f;
  return true;
}

void publishTelemetry() {
  if (!mqtt.connected() || !hasValidData) return;
  StaticJsonDocument<320> doc;
  doc["stationId"] = "station_03";
  doc["temperature"] = temperature;
  doc["tds"] = tds;
  doc["turbidity"] = turbidity;
  if (hasPh) doc["ph"] = ph;   // trước đây gửi cố định 7.2, nay chỉ gửi khi trạm đo thật
  doc["flow"] = flow;
  doc["depth"] = depth;
  doc["pumpRunning"] = pumpRunning;
  doc["rssi"] = LoRa.packetRssi();

  char buffer[320];
  const size_t length = serializeJson(doc, buffer, sizeof(buffer));
  mqtt.publish(
    TOPIC_TELEMETRY,
    reinterpret_cast<const uint8_t*>(buffer),
    static_cast<unsigned int>(length),
    false
  );
  Serial.print("MQTT TX telemetry: ");
  Serial.println(buffer);
}

String partAt(const String& text, int partIndex) {
  int start = 0;
  for (int index = 0; index < partIndex; index++) {
    start = text.indexOf('|', start);
    if (start < 0) return "";
    start++;
  }
  int end = text.indexOf('|', start);
  if (end < 0) end = text.length();
  return text.substring(start, end);
}

void publishAckFromLoRa(const String& packet) {
  // ACK|requestId|mode|running|message
  StaticJsonDocument<320> doc;
  doc["requestId"] = partAt(packet, 1);
  doc["mode"] = partAt(packet, 2);
  doc["running"] = partAt(packet, 3).toInt() == 1;
  doc["message"] = partAt(packet, 4);
  char buffer[320];
  const size_t length = serializeJson(doc, buffer, sizeof(buffer));
  mqtt.publish(
    TOPIC_PUMP_ACK,
    reinterpret_cast<const uint8_t*>(buffer),
    static_cast<unsigned int>(length),
    false
  );
  Serial.print("MQTT TX ack: ");
  Serial.println(buffer);
}

String csvPart(const String& text, int partIndex) {
  int start = 0;
  for (int i = 0; i < partIndex; i++) {
    start = text.indexOf(',', start);
    if (start < 0) return "";
    start++;
  }
  int end = text.indexOf(',', start);
  if (end < 0) end = text.length();
  return text.substring(start, end);
}

void publishDelta3(const String& packet) {
  StaticJsonDocument<256> doc;
  if (packet.startsWith("H,")) {
    doc["kind"] = "manhole";
    doc["id"] = csvPart(packet, 1);
    doc["basket"] = csvPart(packet, 2).toFloat();
    doc["tide"] = csvPart(packet, 3).toInt() == 1;
  } else {
    doc["kind"] = "beacon";
    doc["id"] = csvPart(packet, 1);
    doc["depth"] = csvPart(packet, 2).toFloat();
    doc["sos"] = packet.startsWith("SOS,");
  }
  doc["rssi"] = LoRa.packetRssi();
  char buffer[256];
  const size_t length = serializeJson(doc, buffer, sizeof(buffer));
  mqtt.publish(TOPIC_TELEMETRY, reinterpret_cast<const uint8_t*>(buffer), static_cast<unsigned int>(length), false);
  Serial.print("MQTT TX delta3: ");
  Serial.println(buffer);
}

void receiveLoRa() {
  const int packetSize = LoRa.parsePacket();
  if (packetSize <= 0) return;
  String packet;
  while (LoRa.available()) packet += static_cast<char>(LoRa.read());
  packet.trim();
  Serial.print("LoRa RX: ");
  Serial.println(packet);

  if (packet.startsWith("ACK|")) {
    if (mqtt.connected()) publishAckFromLoRa(packet);
    return;
  }

  // DELTA-3: hộp cứu hộ "D,B01,doSau" / "SOS,B01,doSau" và hố ga "H,H01,gioRac%,trieu(0/1)"
  if (packet.startsWith("D,") || packet.startsWith("SOS,") || packet.startsWith("H,")) {
    if (mqtt.connected()) publishDelta3(packet);
    return;
  }

  if (parseTelemetryCsv(packet)) {
    hasValidData = true;
    publishTelemetry();
  } else {
    Serial.println("Invalid LoRa packet ignored");
  }
}

void sendPumpCommandLoRa(
  const String& requestId,
  const String& mode,
  bool power
) {
  const String command = "CMD|" + requestId + "|" + mode + "|" +
                         String(power ? 1 : 0);
  LoRa.beginPacket();
  LoRa.print(command);
  LoRa.endPacket();
  Serial.print("LoRa TX command: ");
  Serial.println(command);
}

void onMqttMessage(char* topic, byte* payload, unsigned int length) {
  if (String(topic) != TOPIC_PUMP_SET) return;
  String body;
  body.reserve(length);
  for (unsigned int index = 0; index < length; index++) {
    body += static_cast<char>(payload[index]);
  }

  StaticJsonDocument<384> doc;
  const DeserializationError error = deserializeJson(doc, body);
  if (error) return;

  String requestId = doc["requestId"].as<String>();
  if (requestId.length() == 0) requestId = String(millis());
  String mode = doc["mode"].as<String>();
  if (mode.length() == 0) mode = "manual";
  const bool power = doc["power"] | false;
  sendPumpCommandLoRa(requestId, mode, power);
}

void setup() {
  Serial.begin(115200);
  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  mqtt.setServer(MQTT_HOST, MQTT_PORT);
  mqtt.setCallback(onMqttMessage);
  mqtt.setBufferSize(512);
  initLoRa();
}

void loop() {
  maintainWiFi();
  reconnectMqtt();
  if (mqtt.connected()) mqtt.loop();
  receiveLoRa();
}
