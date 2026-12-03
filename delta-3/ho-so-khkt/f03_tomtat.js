// Báo cáo tóm tắt (Phụ lục 4): tối đa 300 chữ tính từ "Tóm tắt kết quả", không tính tên dự án và lĩnh vực.
const { P, C, doc, save } = require('./common');
const { TEN, LINHVUC } = require('./info');

const TOMTAT = [
  ['Mục tiêu', 'Mùa mưa ở Đà Nẵng có xả thải lén, nước mưa đợt đầu cuốn rác và chất bẩn ra biển, triều chảy ngược và ngập nhanh. Dự án xây dựng hệ thống quản lý nước mưa đô thị 3 lớp theo diễn biến cơn mưa, các lớp liên kết bằng dữ liệu.'],
  ['Phương pháp nghiên cứu', 'Tính toán thủy lực, mô hình hóa 3D, mô phỏng, chế tạo thiết bị dùng ESP32, cảm biến, mạng LoRa 920–923 MHz; thí nghiệm trên mô hình hố ga tỉ lệ 1:5.'],
  ['Quá trình thực hiện', 'Lớp 1: trạm quan trắc đã vận hành thử, thêm vũ lượng kế và luật phân loại để tách nước mưa chảy tràn với xả thải. Lớp 2: hố ga thụ động qua 5 phiên bản, bỏ van Tesla vì vẫn rò ngược; bản v4.1 gồm lưới Coanda tự làm sạch, ống trữ nước bẩn đợt đầu, 2 đường thoát có van một chiều, ống đo triều, hố lắng bùn. Lớp 3: hộp cứu hộ có đèn 3 màu, còi, nút SOS, chạy pin mặt trời.'],
  ['Kết quả chính', 'Mỗi hố ga giữ khoảng 0,85 m³ nước bẩn đợt đầu; lưới lọc có công suất gấp khoảng 10 lần lưu lượng đỉnh; đường tràn dự phòng thoát thêm khoảng 100 L/s nên không gây ngập thêm; phần thủy lực không dùng điện. Hộp cứu hộ hoạt động 8–10 ngày không nắng, cảnh báo cả người không có điện thoại.'],
  ['Ý nghĩa', 'Hệ thống chặn ô nhiễm ngay tại nguồn, giảm tắc cống và cảnh báo kịp thời. Thiết kế dạng module, lắp vào hố ga có sẵn, chi phí phù hợp để thí điểm từng tuyến rồi nhân rộng cho các đô thị ven biển, ven sông.'],
];

// Đếm "chữ" = tiếng (tách theo khoảng trắng), tính cả nhãn mục và tiêu đề "Tóm tắt kết quả".
const all = 'Tóm tắt kết quả: ' + TOMTAT.map(([k, v]) => k + ': ' + v).join(' ');
const words = all.split(/\s+/).filter(w => /[\p{L}\p{N}]/u.test(w)).length;
console.log('so chu (tu muc Tom tat ket qua):', words);
if (words > 300) throw new Error('Vượt 300 chữ');

const body = [
  C('BÁO CÁO TÓM TẮT KẾT QUẢ THỰC HIỆN DỰ ÁN DỰ THI', { bold: true, size: 28, after: 240 }),
  P('**Tên dự án dự thi:** ' + TEN),
  P('**Lĩnh vực dự thi:** ' + LINHVUC, { after: 160 }),
  P('**Tóm tắt kết quả:**'),
  ...TOMTAT.map(([k, v]) => P('**' + k + ':** ' + v)),
];
save(doc(body), process.argv[2] || 'out/03_Bao_cao_tom_tat.docx');
