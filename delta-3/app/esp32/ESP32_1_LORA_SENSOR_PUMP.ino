/*
  AquaSentinel_AI - ESP32 so 1
  Vai tro:
  - Tao du lieu cam bien gia lap (hoac thay bang cam bien that sau nay).
  - Gui telemetry qua LoRa theo frame CSV:
      temperature,tds,turbidity,flow,depth,pumpRunning,ph   (ph thêm cho DELTA-3; gateway cũ vẫn đọc được 6 trường đầu)
  - Nhan lenh dieu khien bom tu ESP32 so 2 qua LoRa.

  Thu vien: Blynk, LoRa
  Luu y: dien thong tin Wi-Fi/Blynk cua ban vao cac bien ben duoi.
*/

#define BLYNK_TEMPLATE_ID   "YOUR_TEMPLATE_ID"
#define BLYNK_TEMPLATE_NAME "AquaSentinel Sensor Node"
#define BLYNK_AUTH_TOKEN    "YOUR_BLYNK_TOKEN"

#include <WiFi.h>
#include <BlynkSimpleEsp32.h>
#include <SPI.h>
#include <LoRa.h>

char ssid[] = "YOUR_WIFI";
char pass[] = "YOUR_PASSWORD";

#define LORA_SCK   18
#define LORA_MISO  19
#define LORA_MOSI  23
#define LORA_SS     5
#define LORA_RST   14
#define LORA_DIO0  26
#define LORA_FREQUENCY 433E6

#define RELAY_PIN 25
#define RELAY_ON  HIGH
#define RELAY_OFF LOW

float temperature = 27.5f;
float tds = 120.0f;
float turbidity = 5.0f;
float flow = 20.0f;
float depth = 80.0f;
float ph = 7.0f;          // thay bằng giá trị đọc từ cảm biến pH analog (ví dụ PH-4502C) khi lắp thật

bool dirtyMode = false;
bool pumpRunning = false;

String pumpMode = "automatic"; // automatic | manual | off
unsigned long pumpStart = 0;
unsigned long lastSend = 0;
const unsigned long PUMP_RUN_TIME = 10000UL;
const unsigned long SEND_INTERVAL = 2000UL;

void setPump(bool running, const String& reason) {
  pumpRunning = running;
  digitalWrite(RELAY_PIN, running ? RELAY_ON : RELAY_OFF);
  if (running) pumpStart = millis();
  Serial.print("Pump: ");
  Serial.print(running ? "ON" : "OFF");
  Serial.print(" - ");
  Serial.println(reason);
}

void initLoRa() {
  SPI.begin(LORA_SCK, LORA_MISO, LORA_MOSI, LORA_SS);
  LoRa.setPins(LORA_SS, LORA_RST, LORA_DIO0);
  while (!LoRa.begin(LORA_FREQUENCY)) {
    Serial.println("LoRa init failed");
    delay(1000);
  }
  Serial.println("LoRa ready");
}

void updateFakeData() {
  if (!dirtyMode) {
    temperature = 27.0f + random(-5, 6) / 10.0f;
    tds = 110.0f + random(-10, 11);
    turbidity = 4.0f + random(-1, 2);
    flow = pumpRunning ? 20.0f + random(-1, 2) : 0.0f;
    depth = 80.0f + random(-2, 3);
    ph = 7.0f + random(-2, 3) / 10.0f;
  } else {
    temperature = 31.0f + random(-5, 6) / 10.0f;
    tds = 850.0f + random(-40, 41);
    turbidity = 85.0f + random(-5, 6);
    flow = pumpRunning ? 12.0f + random(-1, 2) : 0.0f;
    depth = 75.0f + random(-2, 3);
    ph = 5.8f + random(-2, 3) / 10.0f;
  }
}

void sendTelemetry() {
  String data;
  data.reserve(80);
  data += String(temperature, 1);
  data += ',';
  data += String(tds, 0);
  data += ',';
  data += String(turbidity, 0);
  data += ',';
  data += String(flow, 1);
  data += ',';
  data += String(depth, 0);
  data += ',';
  data += String(pumpRunning ? 1 : 0);
  data += ',';
  data += String(ph, 1);

  LoRa.beginPacket();
  LoRa.print(data);
  LoRa.endPacket();
  Serial.print("LoRa TX telemetry: ");
  Serial.println(data);
}

void sendAck(
  const String& requestId,
  const String& message
) {
  // ACK|requestId|mode|running|message
  String packet = "ACK|" + requestId + "|" + pumpMode + "|" +
                  String(pumpRunning ? 1 : 0) + "|" + message;
  LoRa.beginPacket();
  LoRa.print(packet);
  LoRa.endPacket();
  Serial.print("LoRa TX ack: ");
  Serial.println(packet);
}

void processPumpCommand(const String& packet) {
  // CMD|requestId|mode|power
  if (!packet.startsWith("CMD|")) return;

  const int p1 = packet.indexOf('|');
  const int p2 = packet.indexOf('|', p1 + 1);
  const int p3 = packet.indexOf('|', p2 + 1);
  if (p1 < 0 || p2 < 0 || p3 < 0) return;

  const String requestId = packet.substring(p1 + 1, p2);
  String requestedMode = packet.substring(p2 + 1, p3);
  const bool requestedPower = packet.substring(p3 + 1).toInt() == 1;
  requestedMode.trim();

  if (requestedMode != "automatic" &&
      requestedMode != "manual" &&
      requestedMode != "off") {
    sendAck(requestId, "invalid_mode");
    return;
  }

  pumpMode = requestedMode;
  if (pumpMode == "off") {
    setPump(false, "mode_off");
  } else if (pumpMode == "manual") {
    if (requestedPower && depth < 15.0f) {
      setPump(false, "low_water_lock");
    } else {
      setPump(requestedPower, "manual_command");
    }
  } else {
    // Che do tu dong: bom chay khi nuoc o nhiem, dung sau 10 giay.
    if (!dirtyMode || depth < 15.0f) {
      setPump(false, "automatic_waiting");
    } else if (!pumpRunning) {
      setPump(true, "automatic_dirty_water");
    }
  }

  updateFakeData();
  sendAck(requestId, "accepted");
  sendTelemetry();
}

void receiveLoRaCommand() {
  const int packetSize = LoRa.parsePacket();
  if (packetSize <= 0) return;

  String packet;
  while (LoRa.available()) packet += static_cast<char>(LoRa.read());
  packet.trim();
  Serial.print("LoRa RX: ");
  Serial.println(packet);
  processPumpCommand(packet);
}

void updatePumpAutomatic() {
  if (pumpMode == "off") {
    if (pumpRunning) setPump(false, "mode_off");
    return;
  }

  if (pumpMode == "manual") return;

  if (depth < 15.0f || !dirtyMode) {
    if (pumpRunning) setPump(false, "automatic_stop");
    return;
  }

  if (!pumpRunning) {
    setPump(true, "automatic_dirty_water");
  }

  if (pumpRunning && millis() - pumpStart >= PUMP_RUN_TIME) {
    setPump(false, "automatic_cycle_complete");
  }
}

void updateBlynk() {
  Blynk.virtualWrite(V1, temperature);
  Blynk.virtualWrite(V2, tds);
  Blynk.virtualWrite(V3, turbidity);
  Blynk.virtualWrite(V4, flow);
  Blynk.virtualWrite(V5, depth);
  Blynk.virtualWrite(V6, dirtyMode ? "NUOC O NHIEM" : "NUOC SACH");
  Blynk.virtualWrite(V7, pumpRunning ? 1 : 0);
}

BLYNK_WRITE(V0) {
  if (param.asInt() != 1) return;
  dirtyMode = !dirtyMode;
  updateFakeData();
  updatePumpAutomatic();
  updateBlynk();
  sendTelemetry();
  Blynk.virtualWrite(V0, 0);
}

void setup() {
  Serial.begin(115200);
  pinMode(RELAY_PIN, OUTPUT);
  digitalWrite(RELAY_PIN, RELAY_OFF);
  randomSeed(micros());

  Blynk.begin(BLYNK_AUTH_TOKEN, ssid, pass);
  initLoRa();
  updateFakeData();
  updateBlynk();
  sendTelemetry();
  lastSend = millis();
}

void loop() {
  Blynk.run();
  receiveLoRaCommand();
  updatePumpAutomatic();

  if (millis() - lastSend >= SEND_INTERVAL) {
    lastSend = millis();
    updateFakeData();
    updateBlynk();
    sendTelemetry();
  }
}
