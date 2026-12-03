// Kế hoạch nghiên cứu – theo đúng mẫu của trường (KẾ HOẠCH NGHIÊN CỨU.docx), mục 1–8 + ký duyệt.
const { P, C, H1, H2, B, table, doc, save, AlignmentType } = require('./common');
const { TEN, LINHVUC } = require('./info');
const L = AlignmentType.LEFT;

const body = [
  C('KẾ HOẠCH NGHIÊN CỨU', { bold: true, size: 30, after: 200 }),
  P('**Tên dự án:** ' + TEN, { align: L }),
  P('**Lĩnh vực nghiên cứu:** ' + LINHVUC, { align: L }),
  P('**Họ và tên học sinh thực hiện:**', { align: L }),
  P('1. [Họ và tên học sinh 1] (nhóm trưởng)', { align: L }),
  P('2. [Họ và tên học sinh 2]', { align: L }),
  P('**Lớp:** [..]', { align: L }),
  P('**Giáo viên hướng dẫn:** [Họ và tên giáo viên hướng dẫn]', { align: L }),
  P('**Đơn vị:** Trường THPT Cao Bá Quát', { align: L, after: 160 }),

  // ---------- 1 ----------
  H1('1. Lý do chọn đề tài'),
  P('Đà Nẵng là đô thị ven biển có tốc độ đô thị hóa nhanh. Mặt đường, vỉa hè bê tông hóa làm nước mưa không thấm xuống đất mà dồn hết vào hệ thống thoát nước, rồi đổ ra sông Hàn, các kênh và bờ biển. Mỗi mùa mưa, thành phố gặp cùng lúc ba vấn đề, xảy ra ở ba thời điểm của *cùng một cơn mưa*:'),
  B('**Trước mưa – ô nhiễm khó phát hiện:** tình trạng xả nước thải chưa xử lý ra kênh, cống thường diễn ra ban đêm hoặc lợi dụng lúc mưa. Khi cơ quan chức năng đến kiểm tra, nước đã trong trở lại nên khó có bằng chứng. Các trạm quan trắc tự động thương mại có giá thành cao nên số điểm đo còn ít.'),
  B('**Khi bắt đầu mưa – rác và nước bẩn đợt đầu:** lượng mưa đầu tiên (first flush) cuốn theo rác, dầu nhớt, bụi kim loại, cặn hữu cơ tích tụ trên mặt đường; nhiều nghiên cứu cho thấy phần nước đầu cơn mưa chứa tỉ lệ chất ô nhiễm cao hơn hẳn phần sau. Hố ga hàm ếch hiện nay chỉ có song chắn rác thô, nên toàn bộ phần nước bẩn nhất này chảy thẳng ra kênh, biển; rác còn làm tắc cống, gây ngập cục bộ.'),
  B('**Khi mưa lớn, triều cường – ngập nhanh:** ở các tuyến gần cửa xả, triều cường đẩy nước ngược vào cống làm nước mưa không thoát được. Nước có thể lên rất nhanh (điển hình là trận mưa lịch sử ngày 14/10/2022), trong khi người già, trẻ em, người đi đường thường không có điện thoại thông minh hoặc không kịp xem cảnh báo.'),
  P('Các giải pháp hiện có thường chỉ xử lý **một khâu riêng lẻ**: trạm quan trắc chỉ đo, hố ga chỉ thu nước, cảnh báo chỉ qua ứng dụng hoặc loa. Chưa có giải pháp nào theo dõi *một dòng nước mưa* từ mặt đường ra biển và xử lý nó ở cả ba thời điểm.'),
  P('Nhóm đã chế tạo và chạy thử một trạm quan trắc chất lượng nước dùng ESP32 và LoRa. Khi vận hành trong mùa mưa, trạm báo động giả nhiều lần vì nước đục lên tự nhiên do mưa. Từ thực tế đó, nhóm nhận ra bài toán không chỉ là “đo”, mà phải hiểu được cơn mưa và hành động ở từng giai đoạn của nó. Đề tài DELTA-3 được chọn với mong muốn tạo ra một hệ thống **chi phí thấp, dễ lắp đặt, không phụ thuộc điện lưới cho phần cốt lõi**, phù hợp điều kiện của Đà Nẵng và các đô thị ven biển, ven sông của Việt Nam.'),
  P('**Ý nghĩa:** đề tài góp phần giảm ô nhiễm nước ngay tại nguồn, giảm tắc cống và ngập cục bộ, giúp người dân nhận cảnh báo kịp thời ngay tại chỗ, đồng thời cung cấp dữ liệu để cơ quan quản lý ra quyết định chính xác hơn.'),

  // ---------- 2 ----------
  H1('2. Mục tiêu nghiên cứu'),
  H2('2.1. Mục tiêu chính'),
  P('Thiết kế, chế tạo và kiểm tra hệ thống **DELTA-3** gồm 3 lớp nối tiếp theo diễn biến cơn mưa, liên kết với nhau bằng dữ liệu qua mạng LoRa:'),
  B('**Lớp 1 – Phát hiện sớm:** nâng cấp trạm quan trắc bằng vũ lượng kế và luật phân loại để phân biệt *nước mưa chảy tràn* với *xả thải lén*, tự lấy mẫu nước làm bằng chứng.'),
  B('**Lớp 2 – Chặn tận gốc:** hố ga thụ động v4.1 lọc rác bằng lưới hiệu ứng Coanda, giữ lại nước bẩn đợt đầu, lắng cát, chặn triều ngược bằng van một chiều trên 2 đường thoát, báo triều sớm – phần thủy lực hoàn toàn không dùng điện và không làm giảm khả năng thoát nước.'),
  B('**Lớp 3 – Cảnh báo kịp thời:** hộp cứu hộ gắn trên trụ điện đo độ sâu ngập, báo bằng đèn tháp 3 màu và còi cho cả người không có điện thoại, có nút SOS, chạy pin mặt trời khi mất điện.'),
  H2('2.2. Những vấn đề cần tìm hiểu, nghiên cứu, giải quyết'),
  B('Đặc điểm nước mưa đô thị, hiện tượng nước mưa đợt đầu; cấu tạo hố ga hàm ếch đang dùng tại Đà Nẵng.'),
  B('Nguyên lý lưới lọc hiệu ứng Coanda; các loại van chống dòng ngược (van Tesla, van mỏ vịt, cửa lật); nguyên lý bình thông nhau; lắng trọng lực.'),
  B('Phương pháp tính lưu lượng mưa (phương pháp cường độ giới hạn), lưu lượng qua lỗ, tốc độ lắng của hạt cát để định kích thước hố ga.'),
  B('Cảm biến chất lượng nước, vũ lượng kế, cảm biến siêu âm; truyền dữ liệu LoRa băng 920–923 MHz và giao thức MQTT; quy tắc phân loại dữ liệu.'),
  B('Cách cảnh báo phù hợp cho mọi người (màu sắc, âm thanh), nguồn năng lượng mặt trời cho thiết bị ngoài trời.'),
  H2('2.3. Kết quả dự kiến đạt được'),
  B('Trạm quan trắc nâng cấp giảm rõ rệt số lần báo động giả khi trời mưa so với trạm cũ.'),
  B('Mô hình hố ga tỉ lệ 1:5 chứng minh: lưới Coanda lọc rác tốt hơn lưới phẳng; cấu hình 2 đường có van một chiều chặn dòng ngược tốt hơn van Tesla mà không giảm lưu lượng thoát; nước ra cống giảm độ đục khi có ống trữ nước đợt đầu.'),
  B('Hộp cứu hộ đổi màu đèn đúng ngưỡng 10 cm và 30 cm, gửi được tín hiệu SOS, hoạt động nhiều ngày không cần điện lưới.'),

  // ---------- 3 ----------
  H1('3. Câu hỏi nghiên cứu/vấn đề cần giải quyết'),
  P('**Vấn đề chính:** Làm thế nào để quản lý nước mưa đô thị theo cả ba giai đoạn của cơn mưa (trước mưa, khi mưa lớn, khi ngập) bằng một hệ thống chi phí thấp, lắp được vào hạ tầng có sẵn và vẫn hoạt động khi mất điện?'),
  P('**Các câu hỏi cụ thể:**', { after: 40 }),
  B('Có thể dùng thêm dữ liệu lượng mưa để trạm quan trắc phân biệt được nước mưa chảy tràn với xả thải, giảm báo động giả hay không?'),
  B('Thiết kế hố ga như thế nào để vừa lọc rác, giữ nước bẩn đợt đầu, chặn triều ngược, vừa **không làm giảm** khả năng thoát nước so với hố ga thường?'),
  B('Van chống dòng ngược nào phù hợp nhất (van Tesla, cửa lật, van mỏ vịt, kết hợp)? Khi áp suất hai bên cân bằng hoặc có rác, van có bị rò ngược không?'),
  B('Làm sao để cảnh báo ngập đến được cả người không có điện thoại, và thiết bị vẫn hoạt động khi bão làm mất điện, mất sóng di động?'),
  B('Ba lớp trao đổi dữ liệu với nhau như thế nào để tạo thành một hệ thống thống nhất?'),

  // ---------- 4 ----------
  H1('4. Nội dung và phương pháp nghiên cứu'),
  P('**Nội dung nghiên cứu:**', { after: 40 }),
  B('Nội dung 1: Nâng cấp trạm quan trắc – lắp vũ lượng kế kiểu gầu lật, xây dựng luật phân loại 4 đại lượng (lượng mưa, mực nước, độ đục, TDS), chạy thử và so sánh với trạm cũ.'),
  B('Nội dung 2: Thiết kế hố ga thụ động qua các phiên bản (v1 → v4.1), tính toán thủy lực, dựng mô hình 3D và mô phỏng 7 giai đoạn hoạt động; chế tạo mô hình tỉ lệ 1:5.'),
  B('Nội dung 3: Thiết kế, chế tạo hộp cứu hộ (ESP32, cảm biến siêu âm, đèn tháp 3 màu có còi, nút SOS, pin LiFePO4 và tấm pin mặt trời).'),
  B('Nội dung 4: Kết nối dữ liệu 3 lớp qua LoRa – máy chủ MQTT – ứng dụng di động và cổng quản lý web.'),
  P('**Phương pháp nghiên cứu:** nghiên cứu tài liệu (tiêu chuẩn thoát nước TCVN 7957:2008, tài liệu về lưới Coanda, nước mưa đợt đầu, quy định tần số LoRa); khảo sát thực trạng qua báo chí và quan sát thực địa (không mở nắp hố ga, không xuống cống); tính toán – mô hình hóa (công thức Q = C·i·A, Q = Cd·A·√(2gh), tốc độ lắng); thiết kế – chế tạo – thử nghiệm lặp (mỗi phiên bản sửa nhược điểm của bản trước).'),
  P('**Phương pháp thu thập, xử lý số liệu/thông tin:** số liệu từ trạm và hộp cứu hộ được ghi tự động lên máy chủ (thời gian, lượng mưa, mực nước, độ đục, TDS, độ sâu ngập); số liệu thí nghiệm ghi vào nhật ký nghiên cứu ngay khi đo, có ảnh minh chứng. Mỗi phép đo lặp lại ít nhất 3 lần, tính giá trị trung bình và sai lệch; vẽ biểu đồ bằng Microsoft Excel để so sánh các cấu hình.'),
  P('**Phương pháp thực nghiệm:** trên mô hình hố ga tỉ lệ 1:5 (mica trong suốt, ống PVC, van cỡ nhỏ, lưới inox uốn cong, bơm chìm 12 V giả lập mưa và triều):'),
  B('**TN1 – Chống dòng ngược:** so sánh 5 cấu hình (van Tesla in 3D / chỉ cửa lật / chỉ van mỏ vịt / van mỏ vịt có lưới lọc trước / tách 2 đường); tạo cột nước ngược 10–20–40 cm, đo lượng rò (lít/phút); lặp lại khi có rác; đo lưu lượng thoát tối đa của từng cấu hình.'),
  B('**TN2 – Lọc rác:** lưới Coanda cong so với lưới phẳng, dùng nước có lá cây, cát, giấy vụn; cân rác giữ lại, ghi thời gian lưới bị tắc.'),
  B('**TN3 – Giữ nước đợt đầu:** đổ nước pha màu (giả lập đợt đầu) rồi nước sạch; so sánh độ đục nước ra cống khi có và không có ống trữ.'),
  B('**TN4 – Hộp cứu hộ:** dâng nước trong khay, so sánh độ sâu đo được với thước, ghi thời gian đèn đổi màu; thử nút SOS; đo thời gian chạy bằng pin.'),

  // ---------- 5 ----------
  H1('5. Kế hoạch thực hiện'),
  table(['STT', 'Nội dung công việc', 'Thời gian thực hiện', 'Người thực hiện', 'Sản phẩm dự kiến'], [
    ['1', 'Xác định đề tài, vấn đề nghiên cứu', '[01/02] – 14/02/2026', 'Cả nhóm, GVHD', 'Tên đề tài, câu hỏi nghiên cứu, kế hoạch được phê duyệt'],
    ['2', 'Thu thập tài liệu, xây dựng cơ sở lý luận', '14/02 – 25/02/2026', 'Nguyễn Tấn Tuệ', 'Tổng quan tài liệu, bảng so sánh các loại van, lưới lọc'],
    ['3', 'Xây dựng phương án và thiết kế nghiên cứu', '25/02 – 20/04/2026', 'Nguyễn Tấn Tuệ', 'Bản tính thủy lực, mô hình 3D hố ga v1 → v4.1, sơ đồ mạch hộp cứu hộ'],
    ['4', 'Tiến hành khảo sát/thực nghiệm', '20/04 – 05/06/2026', 'Cả nhóm', 'Trạm nâng cấp, mô hình hố ga 1:5, hộp cứu hộ; số liệu TN1–TN4'],
    ['5', 'Thu thập, xử lý và phân tích kết quả', '05/06 – 15/08/2026', 'Nguyễn Tấn Tường', 'Bảng số liệu, biểu đồ, nhận xét'],
    ['6', 'Hoàn thiện sản phẩm/dự án', '15/08 – 23/10/2026', 'Cả nhóm', 'Hệ thống 3 lớp chạy thử liên kết dữ liệu'],
    ['7', 'Viết báo cáo nghiên cứu', '23/10 – 08/11/2026', 'Nguyễn Tấn Tường', 'Báo cáo kết quả, báo cáo tóm tắt'],
    ['8', 'Hoàn thiện hồ sơ, chuẩn bị báo cáo dự thi', '18/11/2026', 'Cả nhóm, GVHD', 'Hồ sơ dự thi, poster, nhật ký nghiên cứu, bài thuyết trình'],
  ], [1.1, 4.4, 3.2, 2.6, 4.7], { aligns: [AlignmentType.CENTER, L, AlignmentType.CENTER, AlignmentType.CENTER, L] }),
  P('*Mốc thời gian dự kiến, điều chỉnh theo lịch của nhà trường và Sở GDĐT.*', { before: 40 }),

  // ---------- 6 ----------
  H1('6. Dự kiến kết quả và sản phẩm nghiên cứu'),
  P('**Sản phẩm cụ thể:**', { after: 40 }),
  B('**Trạm quan trắc nâng cấp** có vũ lượng kế: đo 5 thông số chất lượng nước và lượng mưa theo thời gian thực, tự lấy mẫu bằng chứng; luật phân loại giúp trạm hoạt động được cả mùa mưa mà không báo động giả liên tục.'),
  B('**Thiết kế hố ga thụ động v4.1** (bản vẽ 3D kích thước thật, bản tính thủy lực, mô phỏng 7 giai đoạn) và **mô hình tỉ lệ 1:5**. Theo tính toán cho 1 hố ga thu nước 300 m² mặt đường: lưới Coanda có công suất 90–135 L/s, gấp khoảng 10 lần lưu lượng đỉnh 7,5–11 L/s; giữ khoảng 0,85 m³ nước bẩn đợt đầu; đường tràn dự phòng thoát khoảng 100 L/s; phần thủy lực không dùng điện.'),
  B('**Hộp cứu hộ:** đo độ sâu ngập, đèn tháp 3 màu (xanh – vàng ≥ 10 cm – đỏ ≥ 30 cm) và còi, nút SOS gửi vị trí và độ sâu nước; pin LiFePO4 12,8 V 6 Ah kèm tấm pin 10 W giữ được khoảng 8–10 ngày không có nắng; chi phí linh kiện khoảng 1,9–2,7 triệu đồng.'),
  B('**Hệ thống liên kết:** ba lớp trao đổi dữ liệu qua LoRa và máy chủ; ứng dụng di động cho người dân, cổng web cho cơ quan quản lý.'),
  B('**Bộ số liệu thí nghiệm** TN1–TN4 có nhật ký và ảnh minh chứng; báo cáo, poster, video mô phỏng.'),
  P('**Ý nghĩa thực tiễn:** hệ thống dạng module, lắp được vào hố ga và trụ điện có sẵn, không cần đào đường; thành phố có thể thí điểm theo từng tuyến (1 trạm, 5 hố ga, 2 hộp cứu hộ), đánh giá trong 1 mùa mưa rồi nhân rộng cho Đà Nẵng và các đô thị chịu triều, ngập như TP. Hồ Chí Minh, Cần Thơ, Huế.'),

  // ---------- 7 ----------
  H1('7. Tài liệu tham khảo dự kiến'),
  P('1. Bộ Xây dựng (2008), *TCVN 7957:2008 Thoát nước – Mạng lưới và công trình bên ngoài – Tiêu chuẩn thiết kế*.'),
  P('2. Bộ Thông tin và Truyền thông (2021), *Thông tư 08/2021/TT-BTTTT* về danh mục thiết bị vô tuyến điện được miễn giấy phép sử dụng tần số.'),
  P('3. Wahl, T. L. (2003), *Design Guidance for Coanda-Effect Screens*, Report R-03-03, U.S. Bureau of Reclamation.'),
  P('4. Lee, J. H. và cộng sự (2002), First flush analysis of urban storm runoff, *Science of the Total Environment*, 293, 163–175.'),
  P('5. Tesla, N. (1920), *Valvular Conduit*, U.S. Patent 1,329,559.'),
  P('6. Tài liệu kỹ thuật của Espressif (ESP32), Semtech (SX1276), các cảm biến DS18B20, JSN-SR04T.'),
  P('7. Các bài báo về tình trạng ngập, xả thải tại Đà Nẵng [ghi tên báo, tên bài, ngày đăng].'),

  // ---------- 8 ----------
  H1('8. Cam kết thực hiện'),
  P('Chúng em cam kết thực hiện dự án nghiên cứu đúng kế hoạch, bảo đảm tính trung thực, khoa học; không sao chép sản phẩm của người khác; tuân thủ các quy định về đạo đức nghiên cứu, an toàn trong quá trình thực hiện và chịu trách nhiệm về nội dung nghiên cứu của mình.', { after: 200 }),
  table(null, [[
    [C('**Học sinh thực hiện**'), C('*(Ký và ghi rõ họ tên)*'), P(''), P(''), P('')],
    [C('**Giáo viên hướng dẫn**'), C('*(Ký và ghi rõ họ tên)*'), P(''), P(''), P('')],
  ]], [8, 8]),
  P('', { after: 160 }),
  C('**PHÊ DUYỆT CỦA NGƯỜI ĐỨNG ĐẦU CƠ SỞ GIÁO DỤC**', { after: 80 }),
  P('☐ Đồng ý phê duyệt kế hoạch nghiên cứu.', { align: L }),
  P('☐ Yêu cầu điều chỉnh, bổ sung.', { align: L }),
  P('Ý kiến: ........................................................................................................................', { align: L }),
  P('........................................................................................................................................', { align: L, after: 120 }),
  table(null, [[
    [P('')],
    [C('*Ngày ...... tháng ...... năm 2026*'), C('**HIỆU TRƯỞNG**'), C('*(Ký, ghi rõ họ tên và đóng dấu)*')],
  ]], [7, 9]),
];

save(doc(body), process.argv[2] || 'out/01_Ke_hoach_nghien_cuu.docx');
