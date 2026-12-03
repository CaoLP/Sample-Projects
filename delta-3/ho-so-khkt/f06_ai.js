const { P, C, H1, H2, table, doc, save, blank } = require('./common');
const { TEN, LINHVUC } = require('./info');
const dots = '……………………………';
const TOOL = 'Claude (Anthropic), dùng qua công cụ Claude Code';

const log = [
  ['Mô hình 3D và video mô phỏng hố ga', [
    ['24/11/2026', 'Bây giờ sao không thiết kế bắt đầu từ các hố ga hàm ếch theo mô hình van Tesla + mảng cong hiệu ứng Coanda mini, hay áp dụng các nghiên cứu về cơ khí của phát minh đi trước, gắn thêm các phụ kiện hiện nay để đạt hiệu quả tốt hơn.', 'Đề xuất thiết kế hố ga v1: lưới cong Coanda, bóng phao giữ nước đợt đầu, van Tesla; giải thích nguyên lý.'],
    ['24/11/2026', 'Vẽ bản thiết kế 3D chi tiết, minh họa.', 'Viết trang web dùng thư viện Three.js dựng mô hình 3D mặt cắt hố ga, xoay được, có chú thích bộ phận.'],
    ['24/11/2026', 'Sơ bộ đã hoàn thiện nhưng cần chi tiết và phù hợp thực tế hơn; tính toán tính áp dụng thực tế, khả thi, chi phí, sáng tạo; vẽ lại bản 3D hoàn thiện nhất.', 'Bản v2 theo kích thước thật (hố 1200×1000, ống trữ HDPE D600), bảng tính thủy lực sơ bộ và chi phí.'],
    ['24/11/2026', 'Thiết kế video mô phỏng hoạt động sát thực tế nhất, đủ các giai đoạn đến triều cường chảy ngược hay mở nắp gang xử lý rác.', 'Viết trang mô phỏng động (Three.js) theo từng giai đoạn và ghi lại thành video.'],
    ['25/11/2026', 'Van Tesla tuy hay nhưng so với van mỏ vịt hay van cửa lật thì không thích hợp bằng, hãy nghiên cứu lại mảng này cho thật kỹ…', 'Bản v3 (van mỏ vịt + cửa lật), sau đó v4 tách 2 đường thoát; cập nhật mô hình 3D.'],
    ['25/11/2026', 'Thiết kế video mô phỏng toàn bộ quá trình. / Còn phần hố lắng bùn ở tâm đáy sao không thấy nhắc đến, sao trong video mô phỏng không có.', 'Thêm hố lắng bùn (v4.1) vào mô hình; xuất video 1 phút 48 giây, 7 giai đoạn: trời khô → mưa đầu → bể đầy → mưa cực lớn → tạnh mưa → triều cường → bảo trì.'],
  ]],
  ['Lập trình (code)', [
    ['23/11/2026', 'Giúp hoàn thiện dự án, nâng cấp từ phát hiện xả thải lén sang giải quyết ngập lụt, ô nhiễm nước; giữ chức năng cũ, thêm các hộp thông báo gắn tại các trụ điện…', 'Đề xuất kiến trúc nâng cấp; viết mã mẫu luật phân loại nguồn gây đục (Python) và chương trình ESP32 cho hộp cảnh báo.'],
    ['24/11/2026', 'Hạng mục first flush build lại cho phù hợp với tình hình thực tế tại các cửa xả hiện nay ở Đà Nẵng.', 'Viết chương trình ESP32 điều khiển cửa xả (first_flush.ino) và hướng dẫn.'],
    ['24/11/2026', 'Nghiên cứu lại hộp cột: thay tấm LED thành đèn 3 màu có còi, tăng độ bền, tiết kiệm điện; liệt kê lại danh sách linh kiện.', 'Viết lại chương trình hộp cứu hộ (flood_beacon.ino): đọc siêu âm, điều khiển đèn tháp và còi qua ULN2003, nút SOS, gửi LoRa; sơ đồ đấu nối, danh sách linh kiện.'],
  ]],
];

const body = [
  C('PHIẾU KHAI BÁO SỬ DỤNG CÔNG NGHỆ SỐ, TRÍ TUỆ NHÂN TẠO', { bold: true, size: 28 }),
  C('*(Kê khai đối với các trường hợp sử dụng công nghệ số, trí tuệ nhân tạo thuộc diện phải khai báo theo Quy chế Cuộc thi)*', { after: 120 }),
  H1('I. THÔNG TIN CHUNG'),
  P('Tên dự án dự thi: **' + TEN + '**'),
  P('Lĩnh vực dự thi: **' + LINHVUC + '**'),
  P('Họ và tên học sinh/nhóm trưởng: [' + dots + ']'),
  P('Họ và tên thành viên (nếu có): [' + dots + ']'),
  P('Họ và tên người hướng dẫn nghiên cứu: [' + dots + ']'),
  P('Cơ sở giáo dục: [' + dots + ']'),
  P('Đơn vị dự thi: [' + dots + ']'),
  H1('II. KÊ KHAI SỬ DỤNG CÔNG NGHỆ SỐ, TRÍ TUỆ NHÂN TẠO'),
  H2('1. Công cụ sử dụng'),
  table(['TT', 'Tên công cụ công nghệ số, AI', 'Mục đích sử dụng; công việc/nội dung sử dụng', 'Mức độ sử dụng', 'Ghi chú'], [
    ['1', TOOL, 'Lập trình: chương trình ESP32 cho hộp cứu hộ (đọc cảm biến siêu âm, điều khiển đèn tháp, còi, nút SOS, gửi LoRa); chương trình cửa xả; luật phân loại nguồn gây đục (nước mưa chảy tràn / nghi xả thải).', 'AI viết bản mã mẫu đầu tiên theo yêu cầu của nhóm. Nhóm [đọc hiểu, nạp, chạy thử trên phần cứng, chỉnh ngưỡng, chân kết nối – ghi rõ phần đã tự sửa].', 'Mã mẫu chưa được AI chạy thử trên phần cứng thật'],
    ['2', TOOL + '; thư viện Three.js', 'Dựng mô hình 3D các phiên bản hố ga (v1 → v4.1) và video mô phỏng hoạt động hố ga v4.1 (7 giai đoạn, 1 phút 48 giây).', 'Nhóm đưa ý tưởng, nguyên lý, yêu cầu từng giai đoạn và nhận xét để sửa; AI viết mã dựng hình, tạo chuyển động và xuất video.', 'Hình 2 trong báo cáo lấy từ mô hình này'],
    ['3', TOOL, 'Vẽ sơ đồ đấu nối hộp cứu hộ (HTML/SVG).', 'AI vẽ theo danh sách linh kiện và chân kết nối; nhóm kiểm tra khi đấu thật.', 'Hình 3 trong báo cáo'],
    ['4', TOOL, 'Hỗ trợ biên soạn bản nháp báo cáo, tóm tắt, poster, kế hoạch nghiên cứu, bộ câu hỏi phản biện từ tài liệu và yêu cầu của nhóm.', 'AI soạn bản nháp; nhóm [đọc, sửa, bổ sung số liệu đo thật – ghi rõ].', 'Số liệu thí nghiệm do học sinh tự đo'],
  ], [1.0, 2.8, 5.0, 4.6, 2.6], { size: 22 }),
  H2('2. Minh chứng sử dụng trí tuệ nhân tạo'),
  P('Tên công cụ: **' + TOOL + '**'),
  P('Nhật ký câu lệnh (tóm tắt các câu lệnh chính và phản hồi liên quan đến lập trình và video mô phỏng; đã lược bỏ thông tin nhận dạng cá nhân):'),
  ...log.flatMap(([title, rows]) => [
    P('**' + title + '**', { before: 60 }),
    table(['Ngày', 'Câu lệnh của nhóm (tóm tắt)', 'Phản hồi/sản phẩm của AI (tóm tắt)'], rows, [2.4, 6.8, 6.8], { size: 22 }),
  ]),
  P('*[Có thể đính kèm thêm trang phụ: ảnh chụp đoạn trao đổi gốc.]*', { before: 60 }),
  C('*...........,  ngày     tháng     năm 202...*', { before: 120 }),
  table(null, [[[C('**Người hướng dẫn nghiên cứu**'), C('*(Ký, ghi rõ họ tên)*'), ...blank(3)], [C('**Học sinh/Trưởng nhóm**'), C('*(Ký, ghi rõ họ tên)*'), ...blank(3)]]], [8, 8]),
  C('**Thành viên**'), C('*(Ký, ghi rõ họ tên)*'),
];
save(doc(body), process.argv[2]);
