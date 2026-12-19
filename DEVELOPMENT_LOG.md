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

## 2026-12-19 · v0.0.3 · Hang ngập và sinh tồn

- Kiểm thử v0.0.2 trước khi sửa bằng headless và cửa sổ OpenGL đều đạt. Hai DOCX vẫn khớp SHA-256. Giữ workflow và export preset.
- Thêm sương theo khoảng cách và độ cao, shader vân nước, đá và hành lang, 72 hạt và 18 bọt, âm thanh PCM tự tạo, oxy, pin, đèn, khoang khí và checkpoint trong phiên, sạc, pause và Hành trình. Debug mặc định ẩn.
- Đã sửa lỗi kiểu preload, dừng luồng âm thanh trước khi kết thúc bài thử và sửa phép đo tọa độ HUD. Smoke CI và smoke --survival có cửa sổ đều đạt. Kiểm tra cạn oxy bằng đặt lượng gần ngưỡng, hồi sinh tại ARCHIVE, trở lại THALASSA, sạc và pin cạn, đèn, tăng tốc, cảnh báo, pause, Journey, đổi fog và âm lượng. Thanh và nhãn tài nguyên nằm trong cửa sổ 960×540, 1024×768, 1280×720. Chưa đánh giá âm thanh bằng tai hoặc chơi thử thủ công.
- M1 720p Compatibility, 60 giây sau khởi động, 1.799 khung, 12 lần đổi vùng, 29,976 FPS, trung bình 33,360 ms, p95 33,863 ms, p99 34,587 ms, RSS tối đa 236.896.256 byte. So với lần đo 10 phút trước, p95 giảm 0,108 ms, p99 tăng 0,117 ms, RSS tăng 24,4 MiB. p95 còn cao hơn mục tiêu 0,563 ms. Chưa đo dài hạn hoặc bản export. SSD trước 39 GiB, sau kiểm thử 38 GiB theo df.

## 2026-12-19 · v0.0.4 · Cổng Triều Tịch

- Kiểm tra nền ea35454. Smoke headless đạt. Bài thử cửa sổ ban đầu báo lỗi góc nhìn, đã đặt lại hướng và nhả chuột ngay sau sự kiện mô phỏng để tránh nhiễu rồi chạy lại đạt. Giữ nguyên logic di chuyển và camera.
- Thêm RayCast3D 3,5 m cho E và Q, trạm sạc dùng chung tia. Quét 1,2 giây với pin dùng chung, 8 hình SVG gốc được tạo từ JSON, 16 bia ở hai dãy. Nhật ký Tab tạm dừng, cần hai nguồn và giả thuyết đúng. Điểm chỉ tính bộ thử, giữ trong phiên cùng tiến độ cổng. Ba gợi ý theo yêu cầu. Thêm data/*.json vào preset, giữ nguyên workflow.
- Kiểm thử đạt với Godot Standard 4.5.1 trên M1. Đã thử lệnh headless của CI và bài mở rộng trong cửa sổ gồm hồi quy sinh tồn, sạc có ngắm, ngoài tầm, pin cạn, Hành trình, gián đoạn, 16 lượt quét theo thời gian, chống trùng, giả thuyết đúng/sai, điểm, gợi ý, đọc bia, nhập sai và sửa, cổng chặn/mở, qua ARCHIVE và hồi sinh giữ kiến thức. Kiểm tra biên nhật ký tại 960×540, 1024×768 và 1280×720 cùng thao tác chuột mô phỏng. Chưa đánh giá độ khó với người chơi hoặc chạy bản Windows.
- Benchmark 10 phút mỗi bản, cùng tuyến đi/bơi, 720p Compatibility, 30 FPS, 120 lần chuyển vùng mỗi bản. v0.0.3 đạt 18.000 khung, 29,998 FPS, trung bình 33,335 ms, p95 34,097 ms, p99 34,966 ms, RSS tối đa 223,8 MiB. v0.0.4 đạt 17.999 khung, 29,997 FPS, trung bình 33,336 ms, p95 34,382 ms, p99 35,121 ms, RSS tối đa 201,0 MiB. p95 vượt mục tiêu TDD 1,082 ms. Bài đo gồm thời gian chờ giới hạn FPS, không thao tác máy quét. Trong lượt v0.0.3 có chạy kiểm thử khác song song nên không suy ra mức cải thiện bộ nhớ từ hai mẫu.
- SSD trước và sau kiểm thử đều 38 GiB theo df. Đã kiểm tra SHA-256 hai DOCX. Chưa kích hoạt Cloud Build.
