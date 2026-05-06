-- 1. ĐỀ XUẤT ĐA GIẢI PHÁP

-- Giải pháp 1: Sử dụng liên tiếp toán tử = kết hợp với logic OR
SELECT * 
FROM Orders 
WHERE cancel_reason = 'KHACH_HUY' 
   OR cancel_reason = 'QUAN_DONG_CUA' 
   OR cancel_reason = 'KHONG_CO_TAI_XE' 
   OR cancel_reason = 'BOM_HANG';

-- Giải pháp 2: Sử dụng toán tử tập hợp IN (...)
SELECT * 
FROM Orders 
WHERE cancel_reason IN ('KHACH_HUY', 'QUAN_DONG_CUA', 'KHONG_CO_TAI_XE', 'BOM_HANG');


-- 2. BẢNG SO SÁNH ƯU ĐIỂM / NHƯỢC ĐIỂM

-- | Tiêu chí               | Giải pháp 1 (OR)                          | Giải pháp 2 (IN)                             |
-- |------------------------|-------------------------------------------|----------------------------------------------|
-- | Mức độ code sạch       | Thấp (Dễ rối mắt, lặp lại tên cột nhiều)  | Cao (Ngắn gọn, dễ đọc như ngôn ngữ tự nhiên) |
-- | Khả năng mở rộng       | Kém (Code sẽ rất dài khi danh sách tăng)  | Tốt (Chỉ cần thêm giá trị vào trong ngoặc)   |
-- | Hiệu năng biên dịch    | Chậm hơn (Phải duyệt từng biểu thức)      | Nhanh hơn (Optimizer xử lý như một hằng số)  |


-- 3. XỬ LÝ BẪY & CHỐT CODE

-- Xử lý bẫy mảng rỗng tại Backend:
-- - Trước khi thực thi truy vấn, kiểm tra độ dài (length/size) của mảng nguyên nhân.
-- - Nếu mảng rỗng (size == 0):
--     + Phương án 1: Trả về kết quả rỗng ngay lập tức ở tầng Backend mà không gọi vào CSDL (Tối ưu nhất).
--     + Phương án 2: Nếu bắt buộc phải gọi SQL, gán một giá trị "không bao giờ tồn tại" vào mảng (ví dụ: ['EMPTY_FILTER']) để tránh lỗi Syntax "IN ()".
--     + Phương án 3: Chặn logic bằng câu điều kiện if/else để không thực hiện nối chuỗi SQL khi danh sách tham số trống.

-- Triển khai câu truy vấn theo giải pháp tốt nhất (Giải pháp 2 - Toán tử IN):

-- Lấy danh sách các đơn hàng không thành công dựa trên tập hợp nguyên nhân
SELECT 
    order_id, 
    customer_name, 
    cancel_reason, 
    created_at
FROM Orders
-- Sử dụng IN để tối ưu hiệu năng và giữ code sạch sẽ
-- Truy vấn chỉ thực thi khi danh sách tham số đã được Backend kiểm tra là không rỗng
WHERE cancel_reason IN ('KHACH_HUY', 'QUAN_DONG_CUA', 'KHONG_CO_TAI_XE', 'BOM_HANG')
-- Sắp xếp đơn mới nhất lên đầu để phòng CSKH tiện theo dõi
ORDER BY created_at DESC;