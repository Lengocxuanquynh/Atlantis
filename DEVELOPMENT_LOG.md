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

## 2026-12-19 · v0.0.5 · Sentinel và lẩn tránh

- Nền cc7f9b3 sạch. Giữ Godot 4.5.1 Compatibility, 720p, 30 FPS, hai DOCX khớp SHA-256. Thêm một Sentinel, bảy trạng thái, phát hiện theo góc, khoảng cách, tia nhìn, đèn, chuyển động, âm thanh và máy quét. Khu tuần tra có lối tối và lối giữa. Phím C bơi chậm.
- Hồi quy CI, sinh tồn, giải mã, mở cổng và bài Sentinel thời gian thực đều đạt. Kiểm tra ba kích thước HUD, tường và cổng chặn, mất dấu, điều tra, Hành trình, nhật ký tạm dừng, hồi sinh bảo toàn kiến thức và bơi hết nhánh tối không tăng tốc. Thử gây kẹt một lần và xác nhận AI vượt cột.
- Đã sửa Resource cấu hình rỗng, sai số xoay gần song song, khôi phục đúng trạng thái camera khi hồi sinh và khai báo kiểu benchmark. Test tăng tốc bằng fixed-fps báo giữ luồng WAV khi thoát. Không còn cảnh báo ở các lượt chạy thời gian thực.
- Lượt 600 giây đầu 29,999 FPS, p95 34,079 ms, p99 34,718 ms, RSS 231,6 MiB. Không đạt ngưỡng chuyển vùng vì chỉ có 86 lượt, 1 hồi sinh, 0 lần bắt. Ghi thêm vị trí, pin và oxy, không đổi lịch nhập hay ngưỡng. Khi pin hết, vị trí cuối các vòng thay đổi. Chưa tái hiện chính xác nguyên nhân lần hụt.
- Lượt 600 giây tiếp theo có 118 lần chuyển vùng, 17.991 khung, 29,985 FPS, trung bình 33,350 ms, p95 34,127 ms, p99 34,776 ms, RSS 224,6 MiB, AI ngủ, không hồi sinh. Nền v0.0.4 có 120 lần, 29,997 FPS, p95 34,382 ms, p99 35,121 ms và RSS 201 MiB.
- Kịch bản AI 120 giây với vị trí Lena được đặt theo lịch, đèn, scanner và nấp sau vách. 3.592 khung, 29,932 FPS, trung bình 33,409 ms, p95 34,246 ms, p99 35,220 ms, RSS 210,3 MiB. 54 chuyển trạng thái, 8 lần nghi ngờ, 10 lượt đuổi kể cả tái phát hiện, 8 bắt và hồi sinh, 157 tia, 0 lần kẹt. Các lượt đo hoàn tất không crash hoặc lỗi runtime. p95 vẫn vượt mục tiêu 33,3 ms. Chưa đo AI hoạt động liên tục 10 phút. SSD trước và sau 38 GiB. Chưa chạy Cloud Build.
