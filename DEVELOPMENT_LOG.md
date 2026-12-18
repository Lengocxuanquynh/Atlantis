# Nhật ký phát triển

## 2026-12-18 · v0.0.1 · M0

- Đọc GDD 2.0 và TDD 1.0. SHA-256 cả hai DOCX khớp trước và sau triển khai.
- macOS 27.2.1, Apple M1, RAM 8 GiB, Git 2.53.0. SSD báo trống 40 GiB trước khi tải. Giữ ngưỡng dự phòng 10 GB theo TDD.
- Đặt Godot Standard 4.5.1 stable trong .tools, xác minh SHA-512 và chữ ký ứng dụng. Đã bỏ ZIP sau giải nén. Không tải asset, SDK hoặc template cục bộ.
- Main 3D với tín hiệu Thalassa, 1280 × 720, giới hạn 30 FPS, tắt AA. Import và smoke test đạt trên macOS, gồm camera, viewport, giới hạn FPS, phím cách và chuột trái. Sandbox báo lỗi đọc chứng chỉ macOS, chạy lại ngoài sandbox sạch lỗi.
- Chạy cửa sổ 180 khung hình bằng Godot Standard, OpenGL Compatibility trên M1. Bốn mẫu đều 30 FPS, RSS tối đa 193.560.576 byte theo time -l. Chưa đo p95, độ ổn định dài hạn hoặc bản export.
- Kiểm tra cú pháp YAML và Bash đạt. Chưa kết nối remote, chạy Actions hoặc xác nhận bản Windows. Chưa có gameplay M1. Dừng ở M0.
