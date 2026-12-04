# Trạm quan trắc đô thị 3 môi trường: NƯỚC – KHÔNG KHÍ – ĐẤT

Phát triển từ trạm **AquaSentinel AI** (đã chạy thử). Trạm cũ trở thành **trụ NƯỚC**; thêm **trụ KHÔNG KHÍ** và **trụ ĐẤT** dùng chung gateway LoRa, máy chủ MQTT, app Flutter và web quản lý.

![Sơ đồ khối](so_do_khoi.png)

## 1. Câu hỏi nghiên cứu chính (để đề tài không bị chê "rộng mà nông")
> **Bụi tích tụ trong những ngày khô có làm nước mưa đợt đầu ở rãnh, cống bẩn hơn không, và mức độ ra sao?**

Chất ô nhiễm đô thị đi theo một chuỗi: **không khí** (bụi xe cộ, công trình) → lắng xuống **đất**, lá cây, mặt đường → mưa cuốn xuống **nước** (rãnh, cống, kênh). Trạm chỉ đo 1 môi trường không thấy được chuỗi này. Đặt 3 trụ gần nhau tại cùng một điểm thì đo được cả chuỗi.

Biến đo cho mỗi trận mưa sau ≥ 3 ngày khô (`analyze_chain.py`):
- **D** = tổng PM10 trong những ngày khô trước mưa (µg/m³·giờ) – trụ không khí
- **dT** = độ đục cao nhất trong 6 giờ đầu mưa trừ độ đục nền – trụ nước
- Giả thuyết: D và dT tương quan dương. Cần ≥ 8 trận mưa (khoảng 1 mùa mưa).

Kết quả dùng được ngay: dự báo trận mưa nào sẽ cuốn nhiều chất bẩn → báo trước cho hố ga/cửa xả (nối với DELTA-3), báo phun nước rửa đường trước mưa ở tuyến bụi nhiều.

## 2. Vì sao làm dạng "trụ ghép module", không phải 1 hộp kín
| Cảm biến | Yêu cầu vị trí | Nếu nhét chung 1 hộp kín |
|---|---|---|
| Bụi, khí | Không khí lưu thông, che nắng mưa, cao 2,5–3 m | Hộp nóng, khí đứng yên → đo sai |
| Nước | Ngâm trong nước | Không thể |
| Đất | Cắm sâu 10–20 cm trong đất | Không thể |

Mỗi trụ là 1 nút ESP32 + LoRa + pin riêng, đặt đúng chỗ của nó trong bán kính vài chục mét (cùng 1 trụ đèn, bồn cây, rãnh nước). Điểm nào chỉ cần không khí thì chỉ lắp trụ không khí.

## 3. Ba trụ
| Trụ | Đo | Chu kỳ gửi | File |
|---|---|---|---|
| NƯỚC (trạm AquaSentinel có sẵn) | Nhiệt độ, TDS, độ đục, lưu lượng, mực nước, **lượng mưa (vũ lượng kế)**; bơm lấy mẫu bằng chứng | như cũ | code trạm cũ |
| KHÔNG KHÍ | PM1, PM2.5, PM10 (laser), nhiệt độ, độ ẩm, CO2 | 5 phút | [air_node.ino](air_node.ino) |
| ĐẤT | Độ ẩm, nhiệt độ, độ dẫn điện EC, pH | 15 phút | [soil_node.ino](soil_node.ino) |
| Gateway (ESP32 số 2 có sẵn) | Nhận LoRa → JSON → MQTT topic cũ, thêm trường `kind` | liên tục | [gateway_3env.ino](gateway_3env.ino) |

**Định dạng gói LoRa** (CSV, cùng kiểu hộp cứu hộ DELTA-3):
- `A,A01,seq,pm1,pm25,pm10,pm25_hieuchinh,t,rh,co2,vbat`
- `S,S01,seq,do_am,nhiet_do,EC,pH,vbat`

**Lưu ý tần số:** trạm cũ dùng Ra-02 (433 MHz). Cả hệ nên chuyển sang **923 MHz (module Ra-01H)** cho đúng băng tần thiết bị vô tuyến cự ly ngắn được phép ở Việt Nam. Trong lúc chưa đổi, đặt `LORA_FREQ 433E6` ở cả 3 file để khớp gateway cũ.

## 4. Linh kiện (giá tham khảo, nghìn đồng)
**Trụ KHÔNG KHÍ**
| Linh kiện | SL | Giá |
|---|---|---|
| ESP32 DevKit V1 | 1 | 90–130 |
| LoRa Ra-01H 923 MHz + anten | 1 | 180–260 |
| Cảm biến bụi laser PMS7003 (kèm cáp chuyển) | 1 | 350–450 |
| Cảm biến nhiệt độ, độ ẩm SHT31 | 1 | 80–150 |
| Cảm biến CO2 NDIR MH-Z19C | 1 | 350–500 |
| Lồng che nắng thông gió (chồng đĩa nhựa trắng, ống ren) | 1 | 50–100 |
| 2 pin 18650 + đế, mạch sạc solar CN3791, tấm pin 6 V 5 W | 1 bộ | 250–350 |
| Hộp IP65 nhỏ, ốc siết cáp, đai inox | 1 bộ | 120–180 |
| **Cộng** | | **~1,5–2,1 triệu** |

**Trụ ĐẤT**
| Linh kiện | SL | Giá |
|---|---|---|
| ESP32 + LoRa Ra-01H + anten | 1 | 270–390 |
| Cảm biến đất RS485 4 thông số (độ ẩm, nhiệt độ, EC, pH) | 1 | 700–1.300 |
| Module MAX485 (TTL ↔ RS485) | 1 | 15–30 |
| Mạch tăng áp MT3608 lên 12 V + MOSFET AO3400 cấp điện cảm biến khi đo | 1 | 30–50 |
| Pin, sạc solar, tấm pin 6 V 3–5 W | 1 bộ | 200–300 |
| Hộp IP65, ống bảo vệ cáp | 1 bộ | 100–150 |
| **Cộng** | | **~1,3–2,2 triệu** |

**Trụ NƯỚC:** dùng trạm AquaSentinel có sẵn, chỉ thêm **vũ lượng kế gầu lật** (~300–500) nếu chưa lắp.

→ Một điểm đủ 3 trụ khoảng **4,5–7 triệu đồng** (tính cả trạm nước cũ ~2–3 triệu), so với trạm quan trắc tự động chuẩn có giá rất cao nên thành phố chỉ đặt được vài trạm.

## 5. Đấu nối
**Trụ KHÔNG KHÍ** (ESP32)
| ESP32 | Nối tới |
|---|---|
| GPIO16 (RX2) / GPIO17 (TX2) | TX / RX của PMS7003 (PMS dùng 5 V, tín hiệu 3,3 V) |
| GPIO27 | SET của PMS7003 (bật/tắt quạt) |
| GPIO34 (RX1) / GPIO13 (TX1) | TX / RX của MH-Z19C (nguồn 5 V) |
| GPIO21 SDA / GPIO22 SCL | SHT31 (3,3 V) |
| GPIO5, 14, 26, 18, 19, 23 | LoRa NSS, RST, DIO0, SCK, MISO, MOSI (3,3 V) |
| GPIO35 | Cầu chia 100k/100k từ cực dương pin |

**Trụ ĐẤT** (ESP32)
| ESP32 | Nối tới |
|---|---|
| GPIO16 (RX2) / GPIO17 (TX2) | RO / DI của MAX485 |
| GPIO4 | DE + RE của MAX485 (nối chung) |
| GPIO27 | Cực G của MOSFET cấp 12 V cho cảm biến đất |
| A / B của MAX485 | dây A (vàng) / B (xanh) của cảm biến đất (màu dây theo hãng) |
| LoRa, GPIO35 | như trụ không khí |

## 6. Kế hoạch "hợp thức hóa" 2 trụ mới (chứng minh đo đúng)
Cảm biến giá rẻ chỉ được tin khi đã so với phương pháp chuẩn. Mỗi thí nghiệm lặp lại ≥ 3 lần, ghi nhật ký, có ảnh.

**TN-A1: Trụ không khí so với trạm chuẩn**
- Đặt trụ không khí cạnh một trạm quan trắc không khí tự động của thành phố (xin phép đơn vị quản lý) 7–14 ngày, hoặc so với số liệu công khai theo giờ của trạm gần nhất.
- So PM2.5 theo giờ: hệ số R², độ dốc, sai số tuyệt đối trung bình (MAE) trước và sau khi hiệu chỉnh độ ẩm.
- Tìm hệ số `KAPPA` cho khí hậu Đà Nẵng (bắt đầu từ 0,62) để MAE nhỏ nhất. Kỳ vọng: hiệu chỉnh độ ẩm giảm rõ sai số trong những giờ ẩm > 80%.
- Lắp 2 cảm biến PMS7003 cạnh nhau để kiểm tra độ lặp lại giữa 2 cảm biến cùng loại.

**TN-S1: Trụ đất so với phương pháp chuẩn**
- Độ ẩm: **phương pháp cân – sấy** (lấy mẫu đất cạnh đầu dò, cân, sấy 105 °C đến khối lượng không đổi, cân lại). Làm ở 3 mức ẩm: khô, vừa, sau khi tưới. Lập đường hiệu chuẩn cho loại đất bồn cây.
- EC, pH: so với máy đo cầm tay hoặc kết quả phòng thí nghiệm (mẫu đất pha nước tỉ lệ 1:2,5).
- Thử độ ổn định: để đầu dò trong đất 4 tuần, mỗi tuần lặp lại phép so sánh để xem số có bị trôi không.

**TN-W1: Trụ nước** – đã chạy thử; bổ sung so sánh độ đục với mẫu gửi phòng thí nghiệm ở 3 mức đục.

**TN-H1: Thí nghiệm hệ thống (câu hỏi chính)** – chạy cả 3 trụ tại 1 điểm suốt mùa mưa, dùng `analyze_chain.py` tính D, dT và hệ số tương quan cho mỗi trận mưa.

`python3 analyze_chain.py --selftest` kiểm tra thuật toán trên dữ liệu giả trước khi dùng dữ liệu thật.

## 7. Điểm sáng tạo
1. **Theo dấu chất ô nhiễm qua 3 môi trường** tại cùng một điểm (không khí → đất → nước), điều trạm 1 môi trường không làm được.
2. **Tự hiệu chuẩn:** hiệu chỉnh bụi theo độ ẩm, so chéo giữa các trụ gần nhau để phát hiện cảm biến bị trôi.
3. **Từ số liệu sang hành động:** đất khô + bụi cao → báo tưới cây, phun dập bụi; bụi cao gần trường học → báo nhà trường; nước bất thường → bơm lấy mẫu bằng chứng.
4. **Mạng dày, giá rẻ trên hạ tầng có sẵn:** gắn trụ đèn, bồn cây, rãnh; pin mặt trời + LoRa, không cần nhà trạm, điện lưới.
5. **Kế thừa và nối với DELTA-3:** cùng gateway, máy chủ, app; dữ liệu bụi dự báo trận mưa nào sẽ bẩn để hố ga, cửa xả chuẩn bị.

## 8. Nói trung thực khi trình bày
- Độ chính xác thấp hơn trạm chuẩn. Vai trò: **phát hiện sớm, khoanh vùng điểm nóng**; trạm chuẩn hoặc phòng thí nghiệm xác nhận.
- Cảm biến khí NO2, O3 giá rẻ sai số lớn nên **chưa đưa vào bản đầu**; CO2 dùng cảm biến NDIR đáng tin hơn.
- Cảm biến đất RS485 giá rẻ có loại ghi cả N, P, K: không nên dùng số NPK này làm kết luận khoa học.
- Code chưa nạp thử trên phần cứng thật; bảng thanh ghi của cảm biến đất phải kiểm tra theo datasheet của hãng.

## 9. Lĩnh vực dự thi gợi ý
- **10. Kỹ thuật điện, điện tử và viễn thông** (Internet vạn vật) nếu nhấn vào hệ thống thiết bị.
- **4. Khoa học trái đất** (khí tượng, môi trường) nếu nhấn vào câu hỏi chuỗi ô nhiễm và phân tích dữ liệu.
