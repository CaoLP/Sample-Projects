# App DELTA-3 (thiết kế lại từ flutterv3 / AquaSentinel_AI)

**Phát hiện sớm · Chặn tận gốc · Cảnh báo kịp thời** – app theo dõi cả 3 lớp của DELTA-3.

## Thay đổi chính
| Phần | Trước | Sau |
|---|---|---|
| Thương hiệu | AquaSentinel_AI, Aqua AI | DELTA-3, DELTA AI, logo DELTA-3 |
| Tab | Tổng quan · Bản đồ · Phân tích · Cảnh báo · Tiện ích | Tổng quan · **Bản đồ ngập** · Quan trắc · Cảnh báo · Tiện ích |
| Tổng quan | Chỉ trạm nước | Thêm **thẻ 3 lớp** (trạm quan trắc – hố ga – hộp cứu hộ), chạm để mở chi tiết |
| Quan trắc | 5 thông số + bơm | **6 thông số: nhiệt độ, độ đục, TDS, pH, mực nước, lưu lượng** + bơm lấy mẫu; biểu đồ lịch sử có pH |
| Bản đồ | Vòng tròn 5,5 km quanh trạm | **Bản đồ ngập trên đất liền** nội suy từ độ sâu nước các hộp cứu hộ đo (vàng ≥ 10 cm, đỏ ≥ 30 cm), điểm SOS, hố ga, trạm; bật/tắt từng lớp |
| Hố ga | – | Màn hình **Hố ga thụ động**: % giỏ rác, ống đo triều (van đã đóng hay chưa) |
| Cảnh báo | Nước | Thêm: nước dâng/ngập nguy hiểm, SOS, triều vào cống, giỏ rác đầy, pH ngoài 6,5–8,5 |
| Trình diễn | – | **Chế độ mô phỏng** một cơn mưa (Cài đặt), dữ liệu thật luôn được ưu tiên |
| Bảo mật | Mật khẩu quản lý, số hotline ghi trong mã | Truyền lúc build bằng `--dart-define` |
| Đã bỏ | Màn hình bản đồ cũ (gộp vào bản đồ ngập) | |

## Dữ liệu MQTT (topic `enviguard/sensor`)
- Trạm quan trắc (như cũ, thêm `ph`): `{"stationId":"station_03","temperature":27.5,"tds":120,"turbidity":4,"ph":7.1,"flow":20,"depth":80,"pumpRunning":false}`
- Hộp cứu hộ: `{"kind":"beacon","id":"B01","depth":12,"sos":false}` (có thể kèm `"lat"`, `"lng"`)
- Hố ga: `{"kind":"manhole","id":"H01","basket":40,"tide":false}`

Gateway `esp32/ESP32_2_LORA_MQTT_GATEWAY.ino` đã được sửa để tự đổi gói LoRa `D,B01,12` / `SOS,B01,12` / `H,H01,40,0` sang JSON trên. Trạm đo `ESP32_1` gửi thêm trường thứ 7 là pH (gateway vẫn đọc được trạm cũ 6 trường).

⚠️ Tần số LoRa của gateway (433 MHz) và hộp cứu hộ (923 MHz trong `flood_beacon.ino`) phải đặt **giống nhau**. Khuyến nghị cả hệ dùng 923 MHz (module Ra-01H).

Vị trí hộp cứu hộ B01–B06 và hố ga H01–H03 đang đặt sẵn ở khu trung tâm Đà Nẵng để minh họa; sửa trong `lib/controllers/app_controller.dart` (`_seedInitialState`) theo vị trí lắp thật, hoặc cho gateway gửi kèm `lat`, `lng`.

## Build
```bash
flutter pub get
flutter test
flutter build apk --release --split-per-abi \
  --dart-define=MANAGER_PASSWORD=<mat_khau_quan_ly> \
  --dart-define=HOTLINE=<so_hotline> \
  --dart-define=DEMO=true      # bật sẵn mô phỏng lần đầu mở app (bỏ đi khi dùng thật)
```
Không truyền `HOTLINE` thì nút gọi khẩn cấp gọi 112. Không truyền `MANAGER_PASSWORD` thì không đăng nhập được quyền quản lý.
