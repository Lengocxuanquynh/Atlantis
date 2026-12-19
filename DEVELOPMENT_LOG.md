# Nhật ký phát triển

## 2026-12-18 · v0.0.1 · M0

- Đọc GDD 2.0 và TDD 1.0. SHA-256 cả hai DOCX khớp trước và sau triển khai.
- macOS 27.2.1, Apple M1, RAM 8 GiB, Git 2.53.0. SSD báo trống 40 GiB trước khi tải. Giữ ngưỡng dự phòng 10 GB theo TDD.
- Đặt Godot Standard 4.5.1 stable trong .tools, xác minh SHA-512 và chữ ký ứng dụng. Đã bỏ ZIP sau giải nén. Không tải asset, SDK hoặc template cục bộ.
- Main 3D với tín hiệu Thalassa, 1280 × 720, giới hạn 30 FPS, tắt AA. Import và smoke test đạt trên macOS, gồm camera, viewport, giới hạn FPS, phím cách và chuột trái. Sandbox báo lỗi đọc chứng chỉ macOS, chạy lại ngoài sandbox sạch lỗi.
- Chạy cửa sổ 180 khung hình bằng Godot Standard, OpenGL Compatibility trên M1. Bốn mẫu đều 30 FPS, RSS tối đa 193.560.576 byte theo time -l. Chưa đo p95, độ ổn định dài hạn hoặc bản export.
- Kiểm tra cú pháp YAML và Bash đạt. Chưa kết nối remote, chạy Actions hoặc xác nhận bản Windows. Chưa có gameplay M1. Dừng ở M0.

## 2026-12-19 · v0.0.1 · Cloud Build Windows

- Run #1 dừng với mã 2 vì unzip không tạo được thư mục đích khi thiếu thư mục cha. Runner nay chạy mkdir -p, chỉ giải nén windows_release_x86_64.exe từ gói TPZ chính thức, liệt kê thư mục 4.5.1.stable và kiểm tra tệp có dữ liệu.
- Giữ cả hai SHA-512, kích hoạt thủ công và thời hạn artifact 3 ngày. Chuyển sang checkout v5 và upload-artifact v6 dùng Node.js 24.
- YAML, bash -n cho cả ba bước, đường dẫn project và preset Windows Desktop x86_64 đều đạt. ZIP giả lập xác nhận đường dẫn, loại tệp thừa và từ chối tệp rỗng. Chưa chạy build mới hoặc kiểm tra artifact thật.

## 2026-12-19 · v0.0.2 · Điều khiển Lena

- Giữ Main, LevelRoot và tín hiệu thử (phím B). Thêm capsule, camera góc nhìn thứ nhất có smoothing, WALKING, SWIMMING, vùng ngập Area3D, hành lang và HUD thử nghiệm. Shift tăng tốc khi bơi, chưa áp giới hạn pin hay thời gian. Esc nhả chuột.
- Sửa lỗi cú pháp Input Map trong lần chạy đầu. Godot gặp lỗi ghi log trong sandbox nên kiểm thử lại ngoài sandbox. Điều chỉnh thời điểm gửi phím nhảy và khoảng trống dưới capsule trong bài thử lặn.
- Smoke test đạt ở headless và cửa sổ M1 với sự kiện mô phỏng, gồm WASD, đi chéo, nhảy, sàn và tường, hai chiều qua vùng nước, bơi dọc và theo camera, tăng tốc, lực cản, HUD, tín hiệu và viewport. Cửa sổ có thêm kiểm tra xoay, giới hạn góc dọc, khóa và nhả chuột.
- Godot 4.5.1 Standard, Compatibility, 1280 × 720, 10 phút sau 2 giây khởi động. Đo 18.001 khung, 118 lần chuyển trạng thái, 30,000 FPS trung bình, p95 33,971 ms và p99 34,470 ms. RSS tối đa 211.353.600 byte (201,6 MiB). Khoảng cách giữa khung gồm thời gian chờ giới hạn FPS. p95 vượt mục tiêu 33,3 ms của TDD 0,671 ms. Chưa xác định nguyên nhân. Đây là phép đo chạy bằng engine trên Mac, chưa đo bản export.
- Cần chơi thử trực tiếp để đánh giá độ mượt, độ nhạy và góc sát tường. Giữ nguyên workflow, chưa kích hoạt Cloud Build v0.0.2. Hai DOCX khớp SHA-256 ban đầu.
