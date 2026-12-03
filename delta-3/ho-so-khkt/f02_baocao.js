const { P, C, H1, H2, B, BR, table, figure, doc, save, AlignmentType } = require('./common');
const { TEN, LINHVUC, IMG } = require('./info');
const AI = 'có sự hỗ trợ của công cụ AI, xem Phiếu khai báo sử dụng AI';

const body = [
  // ---- Bìa (không tên trường, tên HS, logo) ----
  C('BÁO CÁO KẾT QUẢ THỰC HIỆN DỰ ÁN DỰ THI', { bold: true, size: 30, before: 1600, after: 400 }),
  C('Cuộc thi nghiên cứu khoa học, kỹ thuật cấp thành phố dành cho học sinh THCS và THPT năm học 2026–2027', { after: 1200 }),
  C('Tên dự án:', { bold: true }),
  C(TEN, { bold: true, size: 30, after: 600 }),
  C('Lĩnh vực dự thi: **' + LINHVUC + '**', { after: 200 }),
  C('Loại dự án: **Dự án kỹ thuật**', { after: 3000 }),
  C('Đà Nẵng, tháng [..] năm 202[.]'),

  // ---- 1 ----
  H1('1. VẤN ĐỀ NGHIÊN CỨU CẦN GIẢI QUYẾT', { pageBreakBefore: true }),
  H2('1.1. Đòi hỏi của thực tế'),
  P('Đà Nẵng là đô thị ven biển, mỗi mùa mưa đều gặp cùng lúc ba vấn đề xảy ra ở ba thời điểm của *cùng một cơn mưa*:'),
  B('**Trước mưa:** tình trạng xả thải lén ra kênh, cống thường diễn ra ban đêm; khi cơ quan chức năng kiểm tra thì nước đã trong trở lại, không còn bằng chứng.'),
  B('**Trong mưa:** nước mưa đợt đầu (first flush) cuốn rác, dầu nhớt, cặn bẩn trên mặt đường chảy thẳng ra kênh và biển; rác làm tắc cống. Ở các cửa xả ven biển, triều cường còn đẩy nước ngược vào hệ thống thoát nước.'),
  B('**Khi ngập:** nước lên rất nhanh (điển hình là trận mưa lịch sử ngày 14/10/2022), trong khi người già, trẻ em, người đi đường thường không có điện thoại thông minh để nhận cảnh báo.'),
  P('Ba vấn đề này có chung một nguồn gốc: **dòng nước mưa đi từ mặt đường, qua hố ga, ra kênh và biển**. Mặt đường bê tông hóa làm gần như toàn bộ nước mưa chảy tràn vào cống; mỗi hố ga hàm ếch là cửa ngõ đầu tiên của dòng nước này nhưng hiện chỉ có song chắn rác thô. Vì vậy, nếu xử lý được dòng nước ngay tại hố ga và theo dõi được nó trước – trong – sau cơn mưa, ta giải quyết được cả ba vấn đề ở gốc.'),
  P('Các giải pháp hiện có thường chỉ xử lý một khâu riêng lẻ (trạm quan trắc chỉ đo, hố ga chỉ thu nước, cảnh báo chỉ qua ứng dụng). Nhóm đặt vấn đề: **thiết kế một hệ thống quản lý nước mưa đô thị theo đúng diễn biến cơn mưa**, trong đó các lớp trao đổi dữ liệu với nhau.'),
  H2('1.2. Tiêu chí của giải pháp'),
  table(['TT', 'Tiêu chí', 'Yêu cầu định lượng / kiểm chứng'], [
    ['1', 'Phát hiện sớm ô nhiễm, phân biệt nước mưa chảy tràn với xả thải', 'Đo liên tục ≥ 5 thông số; tự lấy mẫu nước khi vượt ngưỡng'],
    ['2', 'Không làm hố ga thoát nước kém đi', 'Công suất lọc ≥ 5 lần lưu lượng đỉnh; luôn có đường tràn an toàn'],
    ['3', 'Chặn rác và giữ nước bẩn đợt đầu tại nguồn', 'Giữ ≈ 0,9 m³ nước đợt đầu mỗi hố ga; rác lớn giữ lại trong giỏ'],
    ['4', 'Chặn nước triều chảy ngược', 'Van một chiều trên mọi đường ra; đo lượng rò trên mô hình'],
    ['5', 'Cảnh báo cho cả người không có điện thoại', 'Đèn 3 màu nhìn thấy từ xa, có còi; hoạt động khi mất điện, mất sóng 4G'],
    ['6', 'Chi phí phù hợp, lắp dần theo ngân sách', 'Thiết kế dạng module; lắp được vào hố ga có sẵn'],
  ], [1.2, 6.8, 8.0]),

  // ---- 2 ----
  H1('2. THIẾT KẾ VÀ PHƯƠNG PHÁP NGHIÊN CỨU'),
  H2('2.1. Ý tưởng tổng thể: một cơn mưa – một dòng nước – ba thời điểm'),
  P('DELTA-3 gồm 3 lớp nối tiếp theo thời gian của cơn mưa, dùng chung mạng truyền dữ liệu LoRa (băng 920–923 MHz), máy chủ xử lý (giao thức MQTT), ứng dụng di động và cổng quản lý web:'),
  table(['Lớp', 'Thời điểm', 'Thiết bị', 'Nhiệm vụ'], [
    ['1 – Phát hiện sớm', 'Trước mưa', 'Trạm quan trắc (nâng cấp từ trạm đã chạy thử)', 'Đo chất lượng nước, lượng mưa; phát hiện xả thải; lấy mẫu bằng chứng'],
    ['2 – Chặn tận gốc', 'Trong mưa', 'Hố ga thụ động v4.1 (không dùng điện cho phần thủy lực)', 'Lọc rác, giữ nước bẩn đợt đầu, lắng cát, chặn triều ngược, báo triều sớm'],
    ['3 – Cảnh báo kịp thời', 'Khi ngập', 'Hộp cứu hộ trên trụ điện', 'Đo độ sâu ngập; đèn 3 màu + còi; nút SOS'],
  ], [3.2, 2.3, 4.5, 6.0]),
  P('**Liên kết dữ liệu giữa các lớp** – điểm làm DELTA-3 là *một hệ thống* chứ không phải ba thiết bị rời: mỗi lớp vừa làm nhiệm vụ riêng, vừa cung cấp dữ liệu để lớp khác hành động sớm hơn hoặc chính xác hơn.', { before: 60 }),
  table(['Lớp gửi', 'Dữ liệu', 'Lớp nhận / hành động'], [
    ['1 – Trạm quan trắc', 'Bắt đầu mưa (vũ lượng kế), mực nước kênh tăng nhanh', 'AI chuyển sang chế độ mùa mưa (không báo nhầm xả thải); hộp cứu hộ tăng tần suất đo, sẵn sàng chuyển vàng'],
    ['2 – Hố ga', 'Ống đo triều báo cống chính đầy; giỏ rác đầy 75%', 'Hộp cứu hộ chuyển vàng trước khi nước lên mặt đường; tạo lệnh dọn giỏ trước cơn mưa tiếp theo'],
    ['3 – Hộp cứu hộ', 'Độ sâu ngập thực tế theo thời gian, vị trí SOS', 'Bản đồ điểm ngập → chọn nơi ưu tiên lắp hố ga; điều phối cứu hộ đúng chỗ'],
    ['1 – Trạm quan trắc', 'Độ đục, TDS ở hạ lưu khi có / không có hố ga', 'Đánh giá hiệu quả giữ nước bẩn của hố ga; truy ngược cống nhánh khi phát hiện xả thải'],
  ], [3.0, 5.6, 7.4]),

  H2('2.2. Lớp 1 – Trạm quan trắc'),
  P('Trạm dùng vi điều khiển ESP32 đọc 5 cảm biến: nhiệt độ (DS18B20), tổng chất rắn hòa tan (TDS), độ đục, lưu lượng (YF-S201) và mực nước (siêu âm chống nước JSN-SR04T). Khi vượt ngưỡng, rơ-le bật bơm 12 V lấy mẫu nước làm bằng chứng. Dữ liệu gửi qua LoRa tới một ESP32 thứ hai có Internet, đẩy lên máy chủ bằng MQTT. Buồng đo bằng inox có tấm đồng chống bám bẩn.'),
  P('**Điểm nâng cấp:** thêm vũ lượng kế kiểu gầu lật (mỗi lần gầu lật tạo 1 xung vào chân ngắt của ESP32). Vấn đề của trạm cũ là mùa mưa nước đục lên tự nhiên gây báo động giả. Luật phân loại mới kết hợp 4 đại lượng: *đang mưa + nước dâng + độ đục tăng + TDS loãng ra* → nước mưa chảy tràn; *không mưa + TDS tăng vọt vào ban đêm* → nghi xả thải, báo động và lấy mẫu. Khuyến nghị đổi module LoRa 433 MHz sang băng 920–923 MHz cho đúng quy định tại Việt Nam.'),
  table(['Tình huống', 'Lượng mưa', 'Mực nước', 'Độ đục', 'TDS', 'Kết luận của hệ thống'], [
    ['A', 'Có mưa', 'Tăng', 'Tăng', 'Giảm (bị pha loãng)', 'Nước mưa chảy tràn – ghi nhận, không báo động'],
    ['B', 'Không mưa', 'Ổn định', 'Tăng', 'Tăng vọt', 'Nghi xả thải – báo động, bơm lấy mẫu'],
    ['C', 'Có mưa', 'Tăng', 'Tăng', 'Không giảm hoặc tăng', 'Bất thường (nghi xả thải trà trộn khi mưa) – lấy mẫu'],
    ['D', 'Không mưa', 'Ổn định', 'Ổn định', 'Ổn định', 'Bình thường'],
  ], [1.6, 2.0, 2.0, 1.8, 2.8, 5.8], { size: 24 }),
  P('*Bảng 1. Luật phân loại nguồn gây đục của trạm quan trắc nâng cấp (ngưỡng cụ thể hiệu chỉnh theo dữ liệu từng điểm đặt).*', { align: AlignmentType.CENTER, after: 80 }),
  ...figure(IMG + 'image-6-1.png', 470, 'Hình 1. Sơ đồ đấu nối trạm quan trắc', 'Nguồn: [ghi rõ người vẽ và phần mềm sử dụng]'),

  H2('2.3. Lớp 2 – Hố ga thụ động: các phương án đã nghiên cứu'),
  P('Nhóm nghiên cứu qua 5 phiên bản, mỗi phiên bản sửa một nhược điểm của bản trước:'),
  table(['Bản', 'Giải pháp', 'Nhược điểm phát hiện → hướng sửa'], [
    ['v1', 'Lưới cong hiệu ứng Coanda + bóng phao giữ nước đợt đầu + van Tesla chống triều', 'Chưa có kích thước thật'],
    ['v2', 'Kích thước thật: hố ga 1200×1000, ống trữ HDPE D600 (0,85 m³), tính thủy lực, chi phí', 'Van Tesla chỉ cản bớt dòng ngược, vẫn rò khi triều; kênh hẹp dễ tắc rác'],
    ['v3', 'Bỏ van Tesla; dùng van mỏ vịt cao su EPDM + cửa lật composite nối tiếp, lưới Coanda lọc trước để bảo vệ van', '2 van nối tiếp trên 1 ống làm tổn thất cộng dồn, mưa cực lớn thoát chậm'],
    ['v4', 'Tách dòng 2 đường: đường A (van mỏ vịt) cho mưa thường; đường B (cửa tràn cao hơn ống ra 300 mm + cửa lật) cho mưa cực lớn; ống đo triều', 'Cát, bùn lọt lưới đọng ở đáy hố, lấp dần ống ra'],
    ['v4.1', 'Thêm hố lắng bùn ở tâm đáy, xô inox đục lỗ nhấc lên được', 'Phương án được chọn'],
  ], [1.3, 8.2, 6.5]),
  ...figure(IMG + 'hoga_v41_3d.png', 560, 'Hình 2. Thiết kế 3D hố ga thụ động v4.1 và thứ tự dòng chảy ① → ② → ③', 'Nguồn: Mô hình dựng bằng thư viện Three.js, ' + AI),

  H2('2.4. Nguyên lý hoạt động của hố ga v4.1'),
  B('**Lọc rác bằng hiệu ứng Coanda:** nước bám theo mặt lưới inox cong (bán kính 740 mm, khe 1 mm) và lọt qua khe; rác trượt xuống giỏ inox ~115 lít. Lưới tự làm sạch nhờ chính dòng nước.'),
  B('**① Giữ nước bẩn đợt đầu:** toàn bộ nước qua lưới rơi xuống khay hứng, chảy về ống đứng D200 vào ống trữ HDPE D600 dài 3 m dưới vỉa hè. Ống trữ xả chậm qua lỗ Ø8 có rọ lọc về cống bao, đưa về nhà máy xử lý.'),
  B('**② Bể đầy → đường A:** bóng phao Ø150 nổi lên bịt đế côn; nước sau (sạch hơn) tràn qua gờ khay cao 80 mm xuống hố thu, ra cống chính qua van mỏ vịt D300.'),
  B('**③ Mưa cực lớn → đường B; chống triều:** đường A không thoát kịp, nước dâng tới cửa tràn và tự chảy sang đường B qua cửa lật. Khi triều lên, môi van mỏ vịt bị ép khít, cửa lật bị ép vào gioăng: cả 2 đường đều một chiều. Khi áp suất hai bên cân bằng, không có chênh lệch cột nước nên không có dòng chảy; van mỏ vịt ở trạng thái khép sẵn, cửa lật đóng nhờ trọng lượng.'),
  B('**Báo triều sớm:** ống PVC Ø21 nối với ống ra phía cống chính theo nguyên lý bình thông nhau; triều dâng làm nước trong ống dâng, nâng công tắc phao → ESP32 gửi LoRa cho hộp cứu hộ.'),
  B('**Lắng cát:** đáy dốc 5% về hố lắng Ø400 sâu 300 mm (~38 lít); đáy ống ra cao hơn đáy 200 mm để cát kịp chìm.'),
  B('**An toàn chống ngập:** khi mưa vượt thiết kế, nước tràn qua mép lưới → giỏ → hố thu → ống ra, nên hố ga không bao giờ thoát kém hơn hố ga thường.'),

  H2('2.5. Lớp 3 – Hộp cứu hộ trên trụ điện'),
  P('ESP32 đọc cảm biến siêu âm JSN-SR04T chĩa xuống mặt đường (chân ECHO qua mạch chia áp 1 kΩ/2 kΩ hạ 5 V xuống 3,3 V), nên mỗi hộp là một điểm đo ngập. ESP32 điều khiển đèn tháp 3 màu có còi 12 VDC qua mạch đệm ULN2003. Mức cảnh báo: **xanh** – an toàn; **vàng** – nước ≥ 10 cm hoặc trung tâm dự báo; **đỏ** – nước ≥ 30 cm, không nên đi qua. Nút SOS gửi vị trí và độ sâu nước về trung tâm. Nguồn: pin LiFePO4 12,8 V 6 Ah + tấm pin mặt trời 10 W, có TVS và cầu chì bảo vệ; ước tính giữ được 8–10 ngày không có nắng.'),
  table(['Mức', 'Điều kiện', 'Đèn', 'Còi'], [
    ['An toàn', 'Nước < 10 cm', 'Xanh chớp 0,1 s mỗi 5 s (báo hộp đang hoạt động)', 'Tắt'],
    ['Chú ý', 'Nước ≥ 10 cm hoặc trung tâm, ống đo triều báo trước', 'Vàng nháy 1 Hz', 'Bíp dồn 10 s khi vừa chuyển mức, sau đó 1 bíp / 2 phút'],
    ['Nguy hiểm', 'Nước ≥ 30 cm', 'Đỏ nháy 2 Hz', 'Kêu dồn 10 s, sau đó 3 bíp / 30 s'],
    ['SOS', 'Vừa bấm nút SOS', '3 màu chạy vòng 30 s (báo đã gửi)', 'Bíp ngắn mỗi 2 s'],
  ], [2.2, 4.6, 5.0, 4.2], { size: 24 }),
  P('*Bảng 2. Các mức cảnh báo của hộp cứu hộ. Độ sâu đo lấy trung vị 5 lần đo để lọc nhiễu do mưa, xe chạy qua.*', { align: AlignmentType.CENTER, after: 60 }),
  P('**Tính toán năng lượng:** ESP32 và LoRa ở chế độ nghe tiêu thụ khoảng 0,25–0,3 W; đèn chớp và còi thưa trung bình dưới 0,1 W → khoảng 7–9 Wh/ngày. Pin LiFePO4 12,8 V × 6 Ah ≈ 77 Wh nên giữ được khoảng 8–10 ngày không có nắng; tấm pin 10 W sạc bù đủ trong một ngày nắng. Pin LiFePO4 được chọn thay pin 18650 vì chịu nóng tốt trong hộp phơi nắng, không phồng cháy, tuổi thọ khoảng 2000 chu kỳ.'),
  ...figure(IMG + 'hop_daunoi.png', 560, 'Hình 3. Sơ đồ đấu nối hộp cứu hộ', 'Nguồn: Sơ đồ vẽ bằng HTML/SVG, ' + AI),

  H2('2.6. Phương pháp nghiên cứu'),
  B('Phân tích tài liệu, khảo sát thực trạng thoát nước, xả thải tại Đà Nẵng qua báo chí và quan sát thực địa.'),
  B('Tính toán thủy lực sơ bộ: lưu lượng theo phương pháp cường độ giới hạn Q = C·i·A; lưu lượng qua lỗ Q = Cd·A·√(2gh); tốc độ lắng của hạt cát.'),
  B('Mô hình hóa 3D và mô phỏng hoạt động hố ga qua 7 giai đoạn (trời khô → mưa đầu → bể đầy → mưa cực lớn → tạnh mưa → triều cường → bảo trì).'),
  B('Chế tạo, chạy thử trạm quan trắc và hộp cứu hộ; chế tạo mô hình hố ga tỉ lệ 1:5 và thí nghiệm định lượng (mục 3.3).'),

  H2('2.7. Điểm mới và sáng tạo của dự án'),
  table(['Khâu', 'Cách làm hiện nay', 'DELTA-3'], [
    ['Phát hiện ô nhiễm', 'Trạm quan trắc tự động thương mại giá cao, ít điểm đo; kiểm tra thủ công thường đến muộn; mùa mưa khó phân biệt nước đục do mưa', 'Trạm giá thấp tự lấy mẫu bằng chứng; vũ lượng kế + luật phân loại 4 đại lượng tách nước mưa chảy tràn với xả thải'],
    ['Xử lý tại hố ga', 'Song chắn rác thô; nước bẩn đợt đầu và rác nhỏ chảy thẳng ra kênh, biển; triều chảy ngược vào phố', 'Lưới Coanda tự làm sạch, giữ nước đợt đầu, lắng cát, 2 đường thoát một chiều, báo triều sớm – không dùng điện'],
    ['Cảnh báo ngập', 'Qua tin nhắn, ứng dụng, loa: cần điện thoại, sóng di động, điện lưới', 'Đèn 3 màu + còi ngay tại điểm ngập, nút SOS có độ sâu nước; chạy pin mặt trời và LoRa'],
  ], [2.6, 6.4, 7.0]),
  P('**Các điểm sáng tạo chính:**', { before: 60, after: 40 }),
  B('**Tách dòng theo lưu lượng bằng chính độ cao:** cửa tràn đường B đặt cao hơn ống ra 300 mm nên chỉ làm việc khi mưa cực lớn. Độ cao thay cho đối trọng hay cảm biến điều khiển: rẻ, không cần chỉnh, không thể hỏng do mất điện.'),
  B('**Thứ tự ưu tiên dòng chảy tự động:** nước bẩn nhất (đợt đầu) luôn vào ống trữ trước; bóng phao tự bịt khi đầy rồi nước sạch hơn mới đi đường A; đường B chỉ mở khi cần chống ngập. Ba “quyết định” này đều do trọng lực và lực đẩy nổi thực hiện.'),
  B('**Lưới lọc bảo vệ van:** điểm yếu chung của van chống triều là kẹt rác; đặt lưới Coanda trước van biến bộ lọc rác thành “lá chắn” cho van, giải quyết hai vấn đề bằng một bộ phận.'),
  B('**Hố ga biết “nói”:** ống đo triều dùng nguyên lý bình thông nhau và công tắc phao – không có cảm biến đắt tiền dưới nước – nhưng đủ để báo sớm cho hộp cứu hộ.'),
  B('**Cảnh báo không cần điện thoại:** dùng ngôn ngữ màu sắc mà ai cũng hiểu (xanh – vàng – đỏ) kết hợp âm thanh, đặt đúng ở nơi nguy hiểm; mỗi hộp đồng thời là một điểm đo ngập.'),
  B('**Nghiên cứu lặp có phản biện:** nhóm không giữ ý tưởng ban đầu (van Tesla) mà tự tìm điểm yếu và sửa qua 5 phiên bản; mỗi thay đổi đều có lý do kỹ thuật và được kiểm chứng bằng tính toán, mô phỏng, thí nghiệm.'),
  P('*Nói đúng mức:* từng nguyên lý (hiệu ứng Coanda, van một chiều, đèn tháp) đã được dùng trong công nghiệp; điểm mới là **cách tích hợp** cho hố ga hàm ếch Việt Nam và việc ghép ba lớp thành một chuỗi theo diễn biến cơn mưa.', { before: 40 }),

  // ---- 3 ----
  H1('3. THỰC HIỆN, CHẾ TẠO VÀ KIỂM TRA'),
  H2('3.1. Tính toán sơ bộ cho 1 hố ga (khoảng cách 30 m)'),
  table(['Hạng mục', 'Cách tính', 'Kết quả'], [
    ['Diện tích thu nước', '30 m × nửa mặt đường 10 m', '300 m²'],
    ['Lưu lượng đỉnh', 'Q = C·i·A/3600; C = 0,9; i = 100–150 mm/h', '7,5–11 L/s'],
    ['Công suất lưới Coanda', '~100–150 L/s cho mỗi mét rộng (số liệu nhà sản xuất), rộng 0,9 m', '90–135 L/s (dư ~10 lần)'],
    ['Thể tích đợt đầu cần giữ', '3 mm mưa × 300 m²', '0,9 m³'],
    ['Ống trữ HDPE D600 dài 3 m', 'π·0,3²·3', '0,85 m³ (≈ 2,8 mm mưa)'],
    ['Thời gian ống trữ tự rỗng', 'Lỗ Ø8, Cd = 0,6, cột nước 0,6 m', '~4,5 giờ'],
    ['Khả năng thoát đường B', 'D300, cột nước 0,3 m: Q = 0,6·A·√(2gh)', '~100 L/s'],
    ['Kiểm tra lắng cát', 'Tốc độ dâng 0,011/1,2 ≈ 9 mm/s; cát 0,2 mm chìm 20–25 mm/s', 'Cát lắng được'],
  ], [4.6, 7.4, 4.0]),
  P('*Các số trên là tính toán lý thuyết; tổn thất qua van mỏ vịt (ước tính 2–5 cm cột nước) và công suất lưới phải được kiểm chứng bằng thí nghiệm.*', { before: 60 }),

  H2('3.2. Chế tạo và chạy thử trạm quan trắc, hộp cứu hộ'),
  P('Trạm quan trắc đã được chế tạo và chạy thử thực tế. [Mô tả: thời gian, địa điểm đặt trạm, số ngày chạy, số bản tin nhận được, các lần lấy mẫu.] Vũ lượng kế: [mô tả lắp đặt, cách hiệu chuẩn thể tích mỗi lần gầu lật].'),
  table(['Thông số', 'Giá trị đo', 'Ghi chú'], [
    ['Số ngày trạm hoạt động liên tục', '[..]', ''],
    ['Tỉ lệ bản tin LoRa nhận được', '[..] %', 'Khoảng cách trạm – gateway: [..] m'],
    ['Số lần báo động / báo động giả trước nâng cấp', '[..] / [..]', ''],
    ['Số lần báo động / báo động giả sau khi thêm vũ lượng kế', '[..] / [..]', ''],
    ['Hộp cứu hộ: sai số đo độ sâu nước', '± [..] cm', 'So với thước đo'],
    ['Hộp cứu hộ: thời gian từ khi đạt ngưỡng đến khi đèn đổi màu', '[..] s', ''],
  ], [7.5, 3.5, 5.0]),

  H2('3.3. Thí nghiệm trên mô hình hố ga tỉ lệ 1:5'),
  P('**Cơ sở tương tự:** dòng chảy trong hố ga là dòng có mặt thoáng, chịu tác dụng chủ yếu của trọng lực, nên mô hình được thiết kế theo **tiêu chuẩn tương tự Froude**. Với tỉ lệ chiều dài 1:5: tỉ lệ vận tốc là √5 ≈ 2,24; tỉ lệ lưu lượng là 5^2,5 ≈ 55,9. Lưu lượng đỉnh 7,5–11 L/s ngoài thực tế tương ứng 0,13–0,20 L/s (khoảng 8–12 lít/phút) trên mô hình, nên chọn bơm chìm 12 V có lưu lượng tối đa ≥ 20 lít/phút để thử cả trường hợp mưa cực lớn. Kích thước mô hình: thân hố ga 240 × 200 × 240 mm; ống trữ PVC Ø114 dài 600 mm (D600 dài 3 m thu nhỏ 1:5); ống ra Ø60; cửa tràn đường B cao hơn ống ra 60 mm.'),
  P('Mô hình làm bằng tấm mica trong suốt, ống PVC, van mỏ vịt và van lá lật cỡ nhỏ, lưới inox uốn cong, bơm chìm 12 V giả lập mưa và triều. Kế hoạch 3 thí nghiệm:'),
  B('**TN1 – Chống dòng ngược:** so sánh 5 cấu hình (van Tesla in 3D / chỉ cửa lật / chỉ van mỏ vịt / van mỏ vịt có lưới lọc trước / tách 2 đường v4). Tạo cột nước ngược 10–20–40 cm, đo lượng rò (lít/phút) bằng cốc chia vạch; lặp lại khi thả lá, nilon, que vào dòng chảy thuận trước đó. Đo thêm lưu lượng thoát tối đa của từng cấu hình.'),
  B('**TN2 – Lọc rác:** so sánh lưới Coanda cong và lưới phẳng với 10 xô nước có lá, cát, giấy vụn; cân rác trong giỏ, ghi thời gian lưới bị tắc.'),
  B('**TN3 – Giữ nước đợt đầu:** đổ nước pha màu (đợt đầu) rồi nước sạch; đo độ đục nước ra cống khi có và không có ống trữ.'),
  table(['Cấu hình (TN1)', 'Rò ở 10 cm (L/ph)', 'Rò ở 20 cm (L/ph)', 'Rò ở 40 cm (L/ph)', 'Có rác (L/ph)'], [
    ['Van Tesla', '[..]', '[..]', '[..]', '[..]'],
    ['Chỉ cửa lật', '[..]', '[..]', '[..]', '[..]'],
    ['Chỉ van mỏ vịt', '[..]', '[..]', '[..]', '[..]'],
    ['Mỏ vịt + lưới lọc trước', '[..]', '[..]', '[..]', '[..]'],
    ['Tách 2 đường (v4)', '[..]', '[..]', '[..]', '[..]'],
  ], [4.4, 2.9, 2.9, 2.9, 2.9], { aligns: [AlignmentType.LEFT, AlignmentType.CENTER, AlignmentType.CENTER, AlignmentType.CENTER, AlignmentType.CENTER] }),
  P('[Nhận xét kết quả TN1, TN2, TN3 sau khi đo; chèn biểu đồ so sánh, ghi chú nguồn “Đồ thị được tạo bởi phần mềm Microsoft Excel và do học sinh tự thực hiện”.]', { before: 60 }),

  H2('3.4. Hoàn thiện thiết kế qua kiểm tra'),
  P('Các thay đổi chính rút ra từ phân tích và mô phỏng: bỏ van Tesla làm van chính (v3); tách dòng 2 đường để không giảm khả năng thoát khi mưa cực lớn (v4); thêm hố lắng bùn (v4.1); với hộp cứu hộ, thay tấm LED chạy chữ bằng đèn tháp 3 màu có còi (nhìn thấy từ xa, ai cũng hiểu, tiết kiệm điện), thay pin 18650 bằng pin LiFePO4 chịu nóng tốt hơn. [Bổ sung thay đổi sau thí nghiệm mô hình.]'),

  H2('3.5. Đánh giá tính khả thi'),
  table(['Rủi ro thực tế', 'Cách thiết kế xử lý'], [
    ['Mùa mưa nước đục, dễ báo động giả', 'Vũ lượng kế + luật phân loại theo lượng mưa, mực nước, độ đục, TDS'],
    ['Rác làm kẹt van chống triều', 'Lưới Coanda lọc trước; van mỏ vịt không bản lề; kiểm tra qua nắp gang'],
    ['Mưa vượt thiết kế, sợ ngập thêm', 'Lưới dư ~10 lần lưu lượng; tràn qua mép lưới; đường B thoát thêm ~100 L/s'],
    ['Áp suất hai bên cân bằng', 'Không có chênh cột nước nên không có dòng; van mỏ vịt thường đóng, cửa lật đóng nhờ trọng lượng'],
    ['Bão làm mất điện, mất sóng 4G', 'Phần thủy lực không dùng điện; hộp cứu hộ chạy pin LiFePO4 + tấm pin 10 W, LoRa không phụ thuộc mạng di động, tự quyết định màu đèn tại chỗ'],
    ['Bảo trì nặng nhọc, nguy hiểm', 'Giỏ rác và khung lưới là module rút lên qua nắp gang; xô hố lắng nhấc ra; cảm biến báo giỏ đầy'],
    ['Chi phí và thi công', 'Lắp vào hố ga, trụ điện có sẵn, không đào đường; làm dần từng lớp, từng điểm theo dữ liệu ngập'],
  ], [5.4, 10.6]),

  // ---- 4 ----
  H1('4. KẾT QUẢ, KẾT LUẬN VÀ KHẢ NĂNG ỨNG DỤNG'),
  H2('4.1. Kết quả đạt được'),
  B('Thiết kế hoàn chỉnh hệ thống 3 lớp có liên kết dữ liệu; trạm quan trắc đã chạy thử, được nâng cấp vũ lượng kế và luật phân loại giảm báo động giả.'),
  B('Thiết kế hố ga thụ động v4.1 sau 5 phiên bản: phần thủy lực không dùng điện, có lọc rác, giữ ≈ 0,85 m³ nước đợt đầu, chặn triều trên cả 2 đường, lắng cát, luôn có đường tràn an toàn.'),
  B('Hộp cứu hộ cảnh báo tại chỗ cho cả người không có điện thoại, chạy pin mặt trời và LoRa khi mất điện, mất sóng.'),
  B('[Kết quả định lượng chính từ thí nghiệm mô hình.]'),
  H2('4.2. Chi phí ước tính'),
  table(['Hạng mục', 'Chi phí (triệu đồng)'], [
    ['Hộp cứu hộ (1 hộp, linh kiện)', '1,9–2,7'],
    ['Hố ga – bản tối thiểu (module lưới Coanda + giỏ rác)', '12–18'],
    ['Hố ga – lắp vào hố ga có sẵn (không đào vỉa hè)', '23–40'],
    ['Hố ga – bản đầy đủ (có ống trữ HDPE D600)', '36–60'],
    ['Mô hình demo hố ga tỉ lệ 1:5', '1,5–2'],
  ], [11.5, 4.5], { aligns: [AlignmentType.LEFT, AlignmentType.CENTER] }),
  P('*Giá tham khảo; khoảng giá rộng chủ yếu vì van mỏ vịt EPDM D300 chưa có báo giá.*', { before: 60 }),
  H2('4.3. Khả năng ứng dụng và nhân rộng'),
  P('Tại Đà Nẵng: trạm quan trắc đặt ở kênh, cửa xả hay bị phản ánh ô nhiễm; hố ga lắp ở tuyến hay ngập, gần chợ, nhà hàng, cửa xả ra biển; hộp cứu hộ ở hẻm trũng, chợ, trường học. Lộ trình đề xuất: thí điểm 1 tuyến (1 trạm, 5 hố ga, 2 hộp), đo trong 1 mùa mưa rồi nhân rộng. Hệ thống dạng module nên địa phương lắp dần theo ngân sách; các đô thị chịu triều như TP. Hồ Chí Minh, Cần Thơ cần lớp hố ga chống triều; Huế, Hội An cần hộp cứu hộ chạy pin khi bão.'),
  H2('4.4. Kết luận và hướng phát triển'),
  P('DELTA-3 trả lời được các câu hỏi nghiên cứu đặt ra: dữ liệu lượng mưa giúp trạm quan trắc phân biệt nước mưa với xả thải; hố ga thụ động v4.1 lọc rác, giữ nước bẩn, chặn triều mà vẫn bảo đảm khả năng thoát nước nhờ đường tràn an toàn; hộp cứu hộ đưa cảnh báo đến mọi người kể cả khi mất điện. Hệ thống không phải ba thiết bị rời mà giải quyết một bài toán – nước mưa đô thị – theo ba thời điểm của cơn mưa, các lớp liên kết bằng dữ liệu. Từng nguyên lý (hiệu ứng Coanda, van một chiều, đèn tháp) đã có trong công nghiệp; điểm mới là cách tích hợp cho hố ga hàm ếch Việt Nam và cho bài toán của Đà Nẵng. Hướng phát triển: hoàn thành thí nghiệm mô hình 1:5; lấy mẫu nước 3–5 cơn mưa tại 1 hố ga thật để vẽ đường cong first flush; huấn luyện mô hình học máy khi có đủ dữ liệu; đề xuất thí điểm với đơn vị quản lý thoát nước.'),

  H1('TÀI LIỆU THAM KHẢO'),
  P('1. Bộ Xây dựng (2008), *TCVN 7957:2008 Thoát nước – Mạng lưới và công trình bên ngoài – Tiêu chuẩn thiết kế*.'),
  P('2. Bộ Thông tin và Truyền thông (2021), *Thông tư 08/2021/TT-BTTTT quy định danh mục thiết bị vô tuyến điện được miễn giấy phép sử dụng tần số vô tuyến điện, điều kiện kỹ thuật và khai thác kèm theo*.'),
  P('3. Wahl, T. L. (2003), *Design Guidance for Coanda-Effect Screens*, Report R-03-03, U.S. Bureau of Reclamation.'),
  P('4. Lee, J. H., Bang, K. W., Ketchum, L. H., Choe, J. S., Yu, M. J. (2002), First flush analysis of urban storm runoff, *Science of the Total Environment*, 293, 163–175.'),
  P('5. Tesla, N. (1920), *Valvular Conduit*, U.S. Patent 1,329,559.'),
  P('6. [Bổ sung các bài báo về tình trạng xả thải, ngập tại Đà Nẵng đã tham khảo: tên báo, tên bài, ngày đăng – không ghi đường dẫn.]'),
];

save(doc(body), process.argv[2] || 'out/02_Bao_cao_ket_qua.docx');
