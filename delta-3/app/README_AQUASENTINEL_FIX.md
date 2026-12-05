# AquaSentinel_AI – bản sửa tổng hợp

Gói này chỉ sửa và nâng cấp các hạng mục đã được phản ánh, đồng thời giữ nguyên những phần đang hoạt động tốt.

## 1. Những lỗi đã xử lý

- Tên `AquaSentinel_AI` trên Splash Screen luôn nằm trên một dòng.
- Trang Tổng quan không còn màn hình trống; luôn hiển thị khung giao diện và trạng thái chờ MQTT.
- Bản đồ mở được trang Chi tiết trạm, không còn chuyển sang màn hình trắng.
- Flutter không tự tạo số liệu cảm biến. Dữ liệu chỉ được cập nhật từ MQTT.
- Trang Phân tích dùng lịch sử MQTT đã lưu, có trục thời gian `t` và trục giá trị, chọn Ngày/Tuần/Tháng, lưu thủ công và xóa lịch sử.
- Thẻ cảnh báo được bố trí lại để không bị tràn ngang.
- Các ô Tiện ích không còn lỗi `BOTTOM OVERFLOWED`.
- Đã xóa nội dung liên quan đến chế độ mô phỏng và phần giới thiệu phiên bản dự thi.
- Phản ánh hiện trường có thể gửi mô tả, ảnh hoặc video tới web quản lý trên máy tính.
- Mini game có nhiều câu hỏi hơn, phản hồi đúng/sai, hiệu ứng chúc mừng và khu vực hình ảnh/thông điệp môi trường.
- Có phân quyền Người dân và Cục quản lý môi trường. Quyền Người dân không nhìn thấy chức năng máy bơm.
- Thêm banner hệ sinh thái dưới nước chuyển động cho các màn hình phù hợp.

## 2. Luồng dữ liệu chính thức

```text
ESP32 số 1
  -> tạo/đọc dữ liệu cảm biến
  -> LoRa
ESP32 số 2
  -> nhận LoRa
  -> MQTT broker.hivemq.com:1883
  -> topic enviguard/sensor
Ứng dụng Flutter
  -> chỉ nhận và hiển thị dữ liệu MQTT
```

JSON mà ứng dụng đọc:

```json
{
  "temperature": 27.5,
  "tds": 120,
  "turbidity": 5,
  "ph": 7.2,
  "flow": 20,
  "depth": 80,
  "pumpRunning": false
}
```

Có thể thêm `stationId: "station_03"`. Nếu ESP32 không gửi `stationId`, ứng dụng mặc định gán gói dữ liệu cho Trạm Tam Xuân.

Các topic:

```text
enviguard/sensor
enviguard/alert
enviguard/pump/set
enviguard/pump/ack
```

## 3. Cài bản sửa vào project hiện tại

Giải nén gói ZIP. Mở PowerShell trong thư mục đã giải nén và chạy:

```powershell
powershell -ExecutionPolicy Bypass -File .\APPLY_FIX_TO_EXISTING_PROJECT.ps1 -ProjectPath "D:\flutterv3"
```

Script sẽ:

- sao lưu mã nguồn hiện tại;
- thay thư mục `lib` và `assets`;
- cập nhật `pubspec.yaml` và `AndroidManifest.xml`;
- tự đặt `minSdk = 24` nếu project dùng `build.gradle.kts` hoặc `build.gradle`;
- chép web quản lý và code ESP32 tham khảo vào project.

Sau đó chạy:

```powershell
cd D:\flutterv3
flutter clean
flutter pub get
dart run flutter_native_splash:create
flutter analyze
flutter run
```

`flutter_native_splash` được khóa ở phiên bản `2.4.7` để phù hợp Flutter SDK đang dùng.

## 4. Phân quyền

Khi kết thúc Splash Screen, ứng dụng yêu cầu chọn cấp truy cập:

- **Người dân:** không cần mật khẩu; dùng các chức năng công khai; không thấy mục điều khiển máy bơm.
- **Cục quản lý môi trường:** đăng nhập bằng thông tin đã được cấu hình theo yêu cầu; có thêm quyền điều khiển máy bơm.

Lưu ý: mật khẩu đang nằm trong mã ứng dụng để chạy mô hình. Khi triển khai thật, cần chuyển xác thực sang máy chủ vì dữ liệu cứng trong APK có thể bị trích xuất.

## 5. Web quản lý trên máy tính

Thư mục:

```text
management_portal
```

Máy tính và điện thoại phải cùng mạng Wi-Fi.

Chạy:

```text
management_portal\start_server.bat
```

Cửa sổ sẽ hiển thị địa chỉ tương tự:

```text
http://192.168.1.10:8080
```

Trong app vào:

```text
Tiện ích -> Cài đặt -> Web quản lý trên máy tính
```

Nhập địa chỉ đó và lưu. Web tiếp nhận:

- nội dung phản ánh;
- ảnh hiện trường;
- video hiện trường;
- thông tin trạm và người gửi;
- yêu cầu gọi khẩn;
- trạng thái xử lý.

Cuộc gọi thật vẫn được thực hiện qua ứng dụng gọi điện của điện thoại. Web chỉ ghi nhận yêu cầu liên hệ, không truyền âm thanh cuộc gọi.

## 6. Điều khiển máy bơm

Hai code ESP32 ban đầu chỉ truyền dữ liệu một chiều nên app chỉ có thể xem trạng thái bơm. Muốn điều khiển bơm từ tài khoản quản lý, dùng hai file tham khảo trong thư mục `esp32`:

```text
ESP32_1_LORA_SENSOR_PUMP.ino
ESP32_2_LORA_MQTT_GATEWAY.ino
```

Đọc thêm:

```text
esp32\README_PUMP_CONTROL.txt
```

Trước khi nạp, phải sửa Wi-Fi, Blynk token, chân LoRa, chân relay và mức kích relay theo phần cứng thực tế.

## 7. Kiểm tra sau khi cài

- Kết nối điện thoại Android và chạy `flutter run`.
- Chọn quyền Người dân: không được thấy Máy bơm.
- Chọn quyền quản lý: phải thấy Máy bơm sau khi đăng nhập đúng.
- Bật ESP32 số 2 và quan sát trạng thái MQTT trên Tổng quan.
- Chuyển chế độ nước sạch/ô nhiễm ở ESP32 số 1 và kiểm tra Dashboard, Phân tích, Cảnh báo.
- Khởi động web quản lý, nhập URL trong Cài đặt và gửi thử một ảnh.

Gói mã nguồn đã được kiểm tra cú pháp Dart, đường dẫn import, cấu trúc asset, cú pháp Python của web quản lý và các lỗi giao diện đã phản ánh. Việc build Android cuối cùng vẫn cần thực hiện bằng Flutter SDK và Android SDK trên máy của bạn.
