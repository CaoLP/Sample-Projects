// TRỤ KHÔNG KHÍ – trạm quan trắc đô thị 3 môi trường (dùng chung gateway LoRa với trạm AquaSentinel)
// ESP32 + PMS7003 (bụi PM1/PM2.5/PM10) + SHT31 (nhiệt độ, độ ẩm) + MH-Z19C (CO2) + LoRa SX1276
// Chu kỳ: thức dậy -> bật quạt PMS 30 s -> đo trung bình -> gửi 1 gói LoRa -> ngủ sâu. Pin + tấm pin mặt trời.
// Thư viện: LoRa (Sandeep Mistry), Adafruit SHT31
#include <SPI.h>
#include <LoRa.h>
#include <Wire.h>
#include <Adafruit_SHT31.h>
#include <math.h>

#define NODE_ID     "A01"
#define LORA_FREQ   923E6        // PHẢI trùng tần số gateway. Trạm cũ dùng Ra-02 433 MHz thì đặt 433E6 (khuyến nghị cả hệ chuyển 923 MHz, module Ra-01H)
#define LORA_SS 5
#define LORA_RST 14
#define LORA_DIO0 26
#define PMS_RX 16                // ESP32 RX2 <- TX của PMS7003
#define PMS_TX 17                // ESP32 TX2 -> RX của PMS7003
#define PMS_SET 27               // HIGH = chạy, LOW = ngủ (tắt quạt, tiết kiệm ~100 mA)
#define CO2_RX 34                // ESP32 RX1 <- TX của MH-Z19C (chân 34 chỉ vào, đủ cho RX)
#define CO2_TX 13                // ESP32 TX1 -> RX của MH-Z19C
#define VBAT_PIN 35              // cầu chia 100k/100k từ pin
#define SLEEP_S 270              // + ~30 s đo = gửi mỗi 5 phút

// Hiệu chỉnh bụi theo độ ẩm (mô hình kappa-Köhler). KAPPA hiệu chỉnh lại khi đặt cạnh trạm chuẩn (xem README).
const float KAPPA = 0.62;

RTC_DATA_ATTR uint32_t seq = 0;  // giữ qua các lần ngủ sâu
Adafruit_SHT31 sht;
HardwareSerial PMS(2), CO2S(1);

float pmCorrect(float pm, float rhPercent) {
  float rh = constrain(rhPercent, 0, 95) / 100.0;   // trên 95% công thức tăng vọt, không tin cậy
  return pm / (1.0 + (KAPPA / 1.65) / (1.0 / rh - 1.0));
}

// Đọc 1 khung 32 byte của PMS7003: 0x42 0x4D ... ; trả về true nếu checksum đúng
bool readPMS(uint16_t &pm1, uint16_t &pm25, uint16_t &pm10) {
  uint8_t b[32];
  unsigned long t0 = millis();
  while (millis() - t0 < 2000) {
    if (PMS.available() && PMS.read() == 0x42 && PMS.peek() == 0x4D) {
      b[0] = 0x42;
      if (PMS.readBytes(b + 1, 31) != 31) return false;
      uint16_t sum = 0; for (int i = 0; i < 30; i++) sum += b[i];
      if (sum != ((b[30] << 8) | b[31])) return false;
      pm1 = (b[10] << 8) | b[11]; pm25 = (b[12] << 8) | b[13]; pm10 = (b[14] << 8) | b[15]; // giá trị "khí quyển"
      return true;
    }
  }
  return false;
}

int readCO2() {   // lệnh 0x86 của MH-Z19C, trả ppm hoặc -1
  const uint8_t cmd[9] = {0xFF, 0x01, 0x86, 0, 0, 0, 0, 0, 0x79};
  while (CO2S.available()) CO2S.read();
  CO2S.write(cmd, 9);
  uint8_t r[9];
  if (CO2S.readBytes(r, 9) != 9 || r[0] != 0xFF || r[1] != 0x86) return -1;
  uint8_t c = 0; for (int i = 1; i < 8; i++) c += r[i];
  if ((uint8_t)(0xFF - c + 1) != r[8]) return -1;
  return r[2] * 256 + r[3];
}

void setup() {
  Serial.begin(115200);
  // tự kiểm tra công thức hiệu chỉnh: RH 0 -> giữ nguyên; RH 90% -> giảm rõ
  if (fabs(pmCorrect(50, 0.001) - 50) > 0.1 || pmCorrect(50, 90) > 40) Serial.println("SELFTEST pmCorrect FAIL");

  pinMode(PMS_SET, OUTPUT); digitalWrite(PMS_SET, HIGH);
  PMS.begin(9600, SERIAL_8N1, PMS_RX, PMS_TX);
  CO2S.begin(9600, SERIAL_8N1, CO2_RX, CO2_TX);
  CO2S.setTimeout(500);
  Wire.begin(21, 22);
  bool shtOk = sht.begin(0x44);

  delay(30000);                                     // quạt PMS chạy 30 s cho luồng khí ổn định
  float s1 = 0, s25 = 0, s10 = 0; int n = 0;
  for (int i = 0; i < 10; i++) {
    uint16_t a, b, c;
    if (readPMS(a, b, c)) { s1 += a; s25 += b; s10 += c; n++; }
    delay(1000);
  }
  digitalWrite(PMS_SET, LOW);                       // tắt quạt ngay sau khi đo

  float t = shtOk ? sht.readTemperature() : NAN, rh = shtOk ? sht.readHumidity() : NAN;
  if (isnan(t)) t = -99;                            // không để "nan" lọt vào gói (gateway đổi sang JSON)
  bool rhOk = !isnan(rh); if (!rhOk) rh = -1;
  int co2 = readCO2();
  float vbat = analogReadMilliVolts(VBAT_PIN) * 2 / 1000.0;
  float pm1 = n ? s1 / n : -1, pm25 = n ? s25 / n : -1, pm10 = n ? s10 / n : -1;
  float pm25c = (n && rhOk) ? pmCorrect(pm25, rh) : -1;

  // Gói: A,id,seq,pm1,pm25,pm10,pm25_hieuchinh,t,rh,co2,vbat
  String msg = String("A,") + NODE_ID + "," + seq++ + "," + String(pm1, 0) + "," + String(pm25, 0) + "," + String(pm10, 0) + ","
             + String(pm25c, 1) + "," + String(t, 1) + "," + String(rh, 0) + "," + co2 + "," + String(vbat, 2);
  Serial.println(msg);

  LoRa.setPins(LORA_SS, LORA_RST, LORA_DIO0);
  if (LoRa.begin(LORA_FREQ)) {
    LoRa.setSpreadingFactor(10);
    LoRa.beginPacket(); LoRa.print(msg); LoRa.endPacket();
    LoRa.sleep();
  } else Serial.println("LoRa FAIL");

  esp_sleep_enable_timer_wakeup((uint64_t)SLEEP_S * 1000000ULL);
  esp_deep_sleep_start();
}

void loop() {}
