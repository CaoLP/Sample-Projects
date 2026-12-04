// GATEWAY chung cho 3 trụ: nhận LoRa từ trụ NƯỚC (AquaSentinel), trụ KHÔNG KHÍ (A), trụ ĐẤT (S) -> MQTT
// Đây là ESP32 số 2 của AquaSentinel, chỉ thêm phần nhận diện loại gói. Nếu đã có code gateway cũ,
// chỉ cần chép hàm toJson() và gọi nó trước khi publish.
// Thư viện: LoRa (Sandeep Mistry), PubSubClient
#include <SPI.h>
#include <LoRa.h>
#include <WiFi.h>
#include <PubSubClient.h>

#define LORA_FREQ 923E6           // trùng với các trụ
#define LORA_SS 5
#define LORA_RST 14
#define LORA_DIO0 26
const char *WIFI_SSID = "[ten_wifi]", *WIFI_PASS = "[mat_khau]";
const char *MQTT_HOST = "broker.hivemq.com";
const char *TOPIC = "enviguard/sensor";      // cùng topic app đang nghe; app phân biệt bằng trường "kind"

WiFiClient net; PubSubClient mqtt(net);

// Gói dạng CSV "LOẠI,id,..." -> JSON. Gói không nhận ra (ví dụ định dạng cũ của trạm nước) vẫn được gửi nguyên văn trong "raw".
String toJson(const String &p, int rssi) {
  const char *keysA[] = {"seq", "pm1", "pm25", "pm10", "pm25c", "t", "rh", "co2", "vbat"};
  const char *keysS[] = {"seq", "moist", "temp", "ec", "ph", "vbat"};
  int n = 0; String f[12]; int start = 0;
  for (int i = 0; i <= (int)p.length() && n < 12; i++)
    if (i == (int)p.length() || p[i] == ',') { f[n++] = p.substring(start, i); start = i + 1; }
  String kind = n ? f[0] : "";
  const char **keys = nullptr; int nk = 0;
  if (kind == "A" && n == 11) { keys = keysA; nk = 9; }
  else if (kind == "S" && n == 8) { keys = keysS; nk = 6; }
  String j = "{\"rssi\":" + String(rssi) + ",\"raw\":\"" + p + "\"";
  if (keys) {
    j += ",\"kind\":\"" + String(kind == "A" ? "air" : "soil") + "\",\"id\":\"" + f[1] + "\"";
    for (int k = 0; k < nk; k++) j += ",\"" + String(keys[k]) + "\":" + f[k + 2];
  }
  return j + "}";
}

void setup() {
  Serial.begin(115200);
  // tự kiểm tra bộ tách gói
  if (toJson("S,S01,7,23.5,28.1,410,6.8,3.95", -80).indexOf("\"moist\":23.5") < 0) Serial.println("SELFTEST toJson FAIL");
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  mqtt.setServer(MQTT_HOST, 1883);
  LoRa.setPins(LORA_SS, LORA_RST, LORA_DIO0);
  if (!LoRa.begin(LORA_FREQ)) Serial.println("LoRa FAIL");
  LoRa.setSpreadingFactor(10);
}

void loop() {
  if (WiFi.status() == WL_CONNECTED && !mqtt.connected()) mqtt.connect(("gw3env-" + String((uint32_t)ESP.getEfuseMac(), HEX)).c_str());
  mqtt.loop();
  if (LoRa.parsePacket()) {
    String p = LoRa.readString(); p.trim();
    String j = toJson(p, LoRa.packetRssi());
    Serial.println(j);
    if (mqtt.connected()) mqtt.publish(TOPIC, j.c_str());
  }
}
