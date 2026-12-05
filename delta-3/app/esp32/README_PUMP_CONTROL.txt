AquaSentinel_AI - Luu y ve dieu khien bom

1. Hai code ESP32 ban dau cua ban chi truyen telemetry mot chieu:
   ESP32 #1 -> LoRa -> ESP32 #2 -> MQTT -> Flutter.
   Vi vay app co the xem trang thai bom, nhung chua the dieu khien bom tu xa.

2. De tai khoan Cục quan ly moi truong dieu khien bom, can nap hai file tham khao:
   - ESP32_1_LORA_SENSOR_PUMP.ino
   - ESP32_2_LORA_MQTT_GATEWAY.ino

3. Cac topic phai giu dung:
   enviguard/sensor
   enviguard/pump/set
   enviguard/pump/ack
   enviguard/alert

4. Truoc khi nap:
   - Dien Wi-Fi, Blynk token.
   - Kiem tra GPIO LoRa va relay.
   - Kiem tra relay kich HIGH hay LOW.
   - Thu relay voi tai nho truoc khi noi bom that.

5. App khong tu sinh du lieu cam bien. So lieu gia lap van duoc tao tai ESP32 #1,
   truyen LoRa qua ESP32 #2 va phat MQTT len app.
