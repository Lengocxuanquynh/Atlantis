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

## 2026-12-19 · v0.0.6 · Lưu tiến độ và chuyển khu

- Nền a608347 sạch, SSD 38 GiB, workspace 355.392 KiB. Godot 4.5.1 Standard, Compatibility, 1280×720, 30 FPS. Đã đối chiếu SHA-256 GDD và TDD. Giữ nguyên workflow thủ công. Không export cục bộ.
- GameState tập trung trạng thái, SaveManager quản lý schema 1, autosave và ba slot. Ghi tạm, đọc lại, giữ backup hợp lệ và chặn phiên bản không hỗ trợ. Menu chung cho trang chủ, pause, cài đặt và lưu/tải. L01 và L02 dùng chung vùng đệm ARCHIVE, chỉ một Area hoạt động. Năm khu sau chỉ có metadata.
- Chẩn đoán v0.0.5 trước tích hợp. AI liên tục trong Hành trình 600 giây, 17.997/17.998 khung hoạt động, 59 lượt đuổi, 0 kẹt, 29,995 FPS, p95 34,771 ms, RSS 240,89 MiB. Thử 60 vòng cố định cho 120 chuyển vùng. Khi làm lệch 0–2 khung, pin đầy kết thúc 0 vòng dưới nước, pin hết kết thúc 4 vòng dưới nước kể cả khi cố định oxy. Chưa tái hiện chính xác 86 lần. Đã cho bộ trộn âm thanh thời gian dừng thực khi chạy tăng tốc, không còn cảnh báo WAV ở lượt thử lại.
- Đã sửa thời gian bảo vệ không trôi lúc Sentinel ngủ, tọa độ test khi tách bản đồ và kiểm tra thông báo phiên bản. Tái dùng vật liệu theo màu và sáu âm báo. Bài C đầu p95 134,670 ms, lượt chính thức sau chỉnh sửa 34,919 ms, chưa thể tách ảnh hưởng của cache nóng.
- Hồi quy đạt với ATLANTIS_SMOKE_OK, SENTINEL_OK, STREAM_OK và SAVE_OK trong hai tiến trình. Thử 3 slot, thiếu tệp, lỗi JSON, thiếu schema, bản mới hơn, sai giá trị và checkpoint, đường ghi tạm bị chặn, khôi phục backup, New Game, xác nhận, autosave, Continue, tải L02, lỗi loader mô phỏng, chuyển trùng, chuyển bằng phím cả hai chiều. Test chỉ ghi user://tests/. Chạy --dev trong user://developer/.
- A 600 giây. 117 chuyển vùng, không hồi sinh, 29,990 FPS, trung bình 33,344 ms, p95 34,184 ms, p99 35,133 ms, cực đại 168,271 ms, RSS đỉnh 198,84 MiB. Process 8,456 ms, physics 1,789 ms, viewport CPU 2,353 ms, 142,1 draw calls. 430 node, 2.127 object, 50 resource.
- B 600 giây. 29,989 FPS, trung bình 33,345 ms, p95 34,379 ms, p99 35,461 ms, cực đại 151,767 ms, RSS đỉnh 224,33 MiB. Process 9,126 ms, physics 2,064 ms, viewport CPU 1,407 ms, 35,5 draw calls. 139 node, 1.761 object, 47 resource. 236 chuyển trạng thái, 37 lượt nghi ngờ, truy đuổi, bắt và hồi sinh, 449 tia, 0 kẹt. Kịch bản đặt vị trí Lena theo lịch. Swap toàn máy A+B từ 4.153,81 tới 4.177,56 MiB; memory_pressure -Q báo 42% trống tại hai đầu.
- C 30 lượt chuyển. Tải nền và instantiate trung bình 33,409 ms, toàn lượt 71,668 ms. 29,999 FPS, trung bình 33,334 ms, p95 34,919 ms, p99 35,557 ms, cực đại 37,775 ms. RSS trước 181,42 MiB, cao nhất lấy mẫu trong chuyển 183,67 MiB, cuối 175,44 MiB, đỉnh tiến trình 201,12 MiB. L01 430/2.136/50 và L02 139/1.752/47 node/object/resource tại các mốc kiểm tra, không có node mồ côi, PackedScene cũ không còn trong cache. Lần chạy bổ sung qua cửa bằng phím cũng đạt.
- D. Ba lần ghi trung bình 1,867 ms, bản L02 577 byte ghi 3,592 ms, đọc 0,229 ms, Continue sau khởi động lại 74,088 ms. Đỉnh RSS 216,12/210,97 MiB. Phiên ngắn tính cả khởi tạo nên p99 320,257/303,799 ms không đại diện riêng cho thao tác lưu. Chạy lại sau bổ sung kiểm tra thiếu schema đạt, bản 578 byte. Swap C+D toàn máy 4.177,81 xuống 4.153,81 MiB, tỷ lệ trống 46% xuống 37%.
- Kiểm tra cùng góc nhìn 12 giây mỗi mức giới hạn. p95 34,031 ms ở 30 FPS và 17,224 ms ở 60 FPS, CPU viewport 2,273/2,129 ms. Giữ mục tiêu 33,3 ms của TDD, chưa đạt p95. Bộ đếm GPU trả 0 trên Compatibility nên chưa xác định GPU riêng. Không đo riêng script hoặc áp lực bộ nhớ liên tục. Không có crash hay lỗi runtime trong các bài chính thức. SSD sau 37 GiB. Chưa xác nhận bản xuất Windows/macOS.
