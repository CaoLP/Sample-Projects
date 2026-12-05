# AquaSentinel_AI – Runtime Fix V3

Bản vá theo từng file, không ghi đè các phần khác của ứng dụng. Bản vá chỉ tập trung vào ba lỗi được phản ánh sau bản V2:

1. **Đăng nhập Cục quản lý môi trường**
   - Không còn tự điền tên thành viên.
   - Người dùng phải tự nhập cả tên và mật khẩu.
   - Chuyển biểu mẫu đăng nhập từ bottom sheet sang màn hình riêng để tránh lỗi vòng đời Flutter `dependents.isEmpty` và lỗi tràn khi bàn phím mở.
   - Chấp nhận chữ `K` đầu mật khẩu viết hoa hoặc viết thường; toàn bộ chuỗi còn lại vẫn phải đúng.

2. **Trang Tổng quan bị trắng**
   - `MainShell` không còn dựng đồng thời cả 5 màn hình bằng `IndexedStack`.
   - Chỉ màn hình đang chọn mới được dựng, tránh lỗi hoặc tác vụ của bản đồ/tiện ích ẩn làm ảnh hưởng trang Tổng quan.
   - Khi chọn vai trò, tab được đưa về Tổng quan.

3. **Xem chi tiết trạm chỉ có AppBar hoặc màn hình trắng**
   - Sửa luồng đóng bottom sheet rồi mở trang chi tiết bằng cách chờ bottom sheet đóng hoàn toàn.
   - Viết lại nội dung trang chi tiết bằng các widget ổn định: banner trạm, trạng thái MQTT, thẻ thông số, thao tác AI/phản ánh và điều khiển bơm theo quyền.

## Cài vào project hiện tại

Mở PowerShell trong thư mục chứa bản vá rồi chạy:

```powershell
powershell -ExecutionPolicy Bypass -File ".\APPLY_RUNTIME_FIX_V3.ps1" -ProjectPath "D:\flutterv3"
```

Bản sao lưu được tạo ngoài project tại:

```text
D:\_aquasentinel_backups\
```

Sau đó chạy từng lệnh:

```powershell
cd D:\flutterv3
flutter clean
flutter pub get
dart run flutter_native_splash:create
flutter analyze
flutter run
```

Không dùng Hot Reload để kiểm tra lại luồng chọn vai trò và đăng nhập. Hãy Stop app rồi Run lại hoàn toàn.
