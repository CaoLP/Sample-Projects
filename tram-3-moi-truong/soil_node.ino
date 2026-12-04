// TRỤ ĐẤT – trạm quan trắc đô thị 3 môi trường (đặt ở bồn cây, dải cây xanh ven đường)
// ESP32 + cảm biến đất RS485 4 thông số (độ ẩm, nhiệt độ, EC, pH) qua MAX485 + LoRa SX1276
// Cảm biến chỉ được cấp điện khi đo (qua MOSFET) để tiết kiệm pin. Gửi mỗi 15 phút.
// Thư viện: LoRa (Sandeep Mistry)
#include <SPI.h>
#include <LoRa.h>

#define NODE_ID     "S01"
#define LORA_FREQ   923E6        // PHẢI trùng tần số gateway (xem air_node.ino)
#define LORA_SS 5
#define LORA_RST 14
#define LORA_DIO0 26
#define RS485_RX 16              // ESP32 RX2 <- RO của MAX485
#define RS485_TX 17              // ESP32 TX2 -> DI của MAX485
#define RS485_DE 4               // DE + RE nối chung: HIGH = gửi, LOW = nhận
#define SENSOR_PWR 27            // MOSFET cấp 12V (từ mạch tăng áp) cho cảm biến đất
#define VBAT_PIN 35
#define SLEEP_S 900

// Bảng thanh ghi phổ biến của cảm biến đất RS485 giá rẻ: 0 = độ ẩm x10 (%), 1 = nhiệt độ x10 (°C), 2 = EC (µS/cm), 3 = pH x10.
// shortcut: bảng thanh ghi khác nhau theo hãng, kiểm tra datasheet của cảm biến mua về và sửa 4 dòng chia tỉ lệ bên dưới.
#define SOIL_ADDR 0x01
#define SOIL_BAUD 4800

RTC_DATA_ATTR uint32_t seq = 0;
HardwareSerial RS(2);

uint16_t crc16(const uint8_t *d, int n) {        // CRC Modbus RTU
  uint16_t c = 0xFFFF;
  for (int i = 0; i < n; i++) { c ^= d[i]; for (int b = 0; b < 8; b++) c = (c & 1) ? (c >> 1) ^ 0xA001 : c >> 1; }
  return c;
}

// Đọc 4 thanh ghi từ 0x0000 (lệnh 0x03). Trả true nếu phản hồi hợp lệ.
bool readSoil(uint16_t reg[4]) {
  uint8_t q[8] = {SOIL_ADDR, 0x03, 0x00, 0x00, 0x00, 0x04, 0, 0};
  uint16_t c = crc16(q, 6); q[6] = c & 0xFF; q[7] = c >> 8;
  while (RS.available()) RS.read();
  digitalWrite(RS485_DE, HIGH); RS.write(q, 8); RS.flush(); digitalWrite(RS485_DE, LOW);
  uint8_t r[13];                                   // addr, fc, bytecount=8, 8 byte dữ liệu, crc 2 byte
  if (RS.readBytes(r, 13) != 13 || r[0] != SOIL_ADDR || r[1] != 0x03 || r[2] != 8) return false;
  if (crc16(r, 11) != (r[11] | (r[12] << 8))) return false;
  for (int i = 0; i < 4; i++) reg[i] = (r[3 + 2 * i] << 8) | r[4 + 2 * i];
  return true;
}

void setup() {
  Serial.begin(115200);
  // tự kiểm tra CRC: khung chuẩn "01 03 00 00 00 04" phải có CRC 44 09
  const uint8_t t[6] = {1, 3, 0, 0, 0, 4};
  if (crc16(t, 6) != 0x0944) Serial.println("SELFTEST crc16 FAIL");

  pinMode(SENSOR_PWR, OUTPUT); digitalWrite(SENSOR_PWR, HIGH);
  pinMode(RS485_DE, OUTPUT); digitalWrite(RS485_DE, LOW);
  RS.begin(SOIL_BAUD, SERIAL_8N1, RS485_RX, RS485_TX);
  RS.setTimeout(1000);
  delay(3000);                                     // cảm biến cần vài giây ổn định sau khi cấp điện

  float moist = -1, temp = -99, ec = -1, ph = -1;
  uint16_t reg[4];
  for (int k = 0; k < 3; k++) {                    // thử tối đa 3 lần
    if (readSoil(reg)) { moist = reg[0] / 10.0; temp = (int16_t)reg[1] / 10.0; ec = reg[2]; ph = reg[3] / 10.0; break; }
    delay(500);
  }
  digitalWrite(SENSOR_PWR, LOW);
  float vbat = analogReadMilliVolts(VBAT_PIN) * 2 / 1000.0;

  // Gói: S,id,seq,do_am_%,nhiet_do_C,EC_uS/cm,pH,vbat
  String msg = String("S,") + NODE_ID + "," + seq++ + "," + String(moist, 1) + "," + String(temp, 1) + ","
             + String(ec, 0) + "," + String(ph, 1) + "," + String(vbat, 2);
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
