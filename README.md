# Atlantis: Echoes of the Deep · v0.0.5

Bản thử giải mã Cổng Triều Tịch và vượt qua một Sentinel sau ARCHIVE. GDD 2.0 quy định nội dung và TDD 1.0 quy định kỹ thuật. Hai DOCX gốc nằm ngoài Git.

## Chạy trên Mac

Từ thư mục chứa README, chạy Godot 4.5.1 Standard bằng lệnh sau.

```sh
.tools/Godot.app/Contents/MacOS/Godot --path game
```

Hoặc mở `game/project.godot` trong Godot và nhấn F5. Bản sao Git cần Godot riêng. Cấu hình mặc định dùng Compatibility, 1280 × 720 và giới hạn 30 FPS.

## Thử điều khiển

Trạm sạc có ba vạch vàng nằm bên trái điểm xuất phát. Nhìn sang hai bên hành lang từ trước vạch ngọc. Quét bia, đọc văn khắc trước khối đá giữa lối đi và giải lệnh tại tâm cổng. Vượt vạch vàng sau vòng để tới khoang khí ARCHIVE. Quay lại THALASSA để sạc. Khoang ngập toàn chiều cao, không có mặt nước ngang.

| Thao tác | Chức năng |
|---|---|
| W A S D | Đi hoặc bơi, W và S theo hướng nhìn khi bơi |
| Chuột | Xoay đầu, giới hạn góc dọc ±85° |
| Space | Nhấn để nhảy trên sàn, giữ để bơi lên |
| Ctrl | Bơi xuống |
| C | Giữ để bơi chậm 1,3 m/s, ưu tiên hơn Shift |
| Shift | Giữ khi bơi để tăng tốc từ 3 lên 6 m/s |
| Esc / click trái | Nhả / khóa lại chuột. Mô phỏng vẫn chạy |
| F | Bật/tắt đèn lặn |
| Q | Bật/tắt Resonance Scanner |
| E | Tương tác với vật đang ngắm trong 3,5 m, kể cả trạm sạc |
| Tab | Mở nhật ký hoặc đóng bảng đang xem. Esc cũng đóng bảng |
| P | Tạm dừng hoặc tiếp tục |
| J | Khi tạm dừng, bật/tắt Hành trình |
| H | Ẩn hoặc hiện HUD kiểm thử |
| B | Bật hoặc tắt tín hiệu vàng từ v0.0.1 |

Đóng cửa sổ để thoát. Trong editor, mở `game/scenes/player/player.tscn`, chọn Camera3D và chỉnh Sensitivity (độ trên mỗi pixel, mặc định 0,12) hoặc Field Of View (75°) trong Inspector trước khi chạy. Tốc độ đi là 4 m/s. Tăng tốc phụ thuộc pin.

## Cách giải mã

1. Bật Q, giữ tâm ngắm trên một bia trong 1,2 giây. Khi ngắm lệch, tiến trình trở về 0. Chỉ trong lúc thực sự quét bằng chứng mới, máy dùng 2 điểm pin/giây. Pin hết thì trở về trạm ở THALASSA. Hành trình cho phép dùng thiết bị không tốn pin.
2. Tìm cùng hình ở phía đối diện. Có tám cặp bia dọc hành lang và hang. Nhấn Tab hoặc ngắm bia đã quét rồi nhấn E. Khi mở bảng, mô phỏng dừng và chuột được giải phóng.
3. Chọn ký hiệu để xem các ngữ cảnh đã thu thập. Dấu hỏi là chưa phát hiện. Gán một nghĩa và sửa tùy ý trước khi xác nhận. Cần hai nguồn độc lập và nghĩa đúng để khóa kiến thức. Mỗi dấu vàng đã xác nhận đóng góp 12,5% cho riêng bộ thử tám dấu.
4. Đọc văn khắc, tới gần cổng và hướng tâm ngắm vào dòng chữ ở giữa. Nhấn E, chọn ba dấu đã xác nhận theo thứ tự suy luận. Có thể xóa lệnh đang nhập. Lệnh sai được đặt lại để thử tiếp. Nút Gợi ý tăng dần ba cấp theo yêu cầu.
5. Khi vòng sáng đổi màu và cửa nâng lên, bơi vào ARCHIVE. Hồi sinh giữ kiến thức và kết quả câu đố. Đóng game sẽ kết thúc phiên, chưa có lưu xuống đĩa.

## Hành lang Canh Giữ

Sau khi mở cổng, ghé ARCHIVE để lấy checkpoint rồi tiếp tục đi thẳng, rời khoang khô. Sentinel thức khi bạn vào khu tuần tra. Mục tiêu thử nghiệm là tới biển 03 ở cuối hành lang.

- Tuyến kín đáo đi về bên trái ngay sau cửa, trước khi tới vách chắn dài. Tắt F và Q nếu đang bật. Giữ C, bơi dọc vạch ngọc phía sau vách rồi vòng ra ở đầu bên kia.
- Tuyến ngắn đi theo vạch vàng giữa sảnh. Quan sát hướng mắt Sentinel, tận dụng các cột và chờ nó quay đi. Tiếng động có thể khiến nó điều tra kể cả khi bạn đã khuất tầm nhìn.
- Khi có nguy cơ, phía trên màn hình hiện phần trăm, biểu tượng và cảnh báo. Vòng ngọc báo tuần tra, vàng báo nghi ngờ, cam báo điều tra và đỏ báo truy đuổi. Âm báo thay đổi theo trạng thái.
- Nếu bị bắt, Lena quay lại checkpoint với đầy oxy. Mức pin và kiến thức trong phiên được giữ. Bảo vệ sau hồi sinh kéo dài 5 giây xử lý AI. Trong Hành trình, Sentinel vẫn quan sát, tốc độ phát hiện còn 45%, tốc độ đuổi còn 55% và không bắt Lena.

Các thông số ở `game/scripts/ai/sentinel_config.gd`. Sentinel dùng CharacterBody3D, quan sát tối đa một tia mỗi 0,15 giây, tuần tra theo bốn điểm trong không gian. Nếu bị chặn liên tục 1 giây, nó chuyển sang tầng trống phía trên cột. Giới hạn điều hướng này dành riêng cho hành lang thử nghiệm.

## Sinh tồn

- Oxy có 180 giây. Khi còn dưới 25% hoặc 10%, HUD cảnh báo kèm âm báo. Vùng khô hồi 30 giây oxy mỗi giây. Hết oxy sẽ mờ màn hình, đưa Lena về khoang gần nhất đã ghé và nạp đầy oxy. Không tải lại scene. Checkpoint chỉ tồn tại trong phiên.
- Đèn tiêu hao 0,6 điểm pin/giây và tăng tốc tiêu hao thêm 3 điểm/giây. Cạn pin vẫn bơi được. Hành trình ngừng tiêu hao cả hai tài nguyên và cho phép dùng thiết bị kể cả khi pin hết. Tắt chế độ này để tiếp tục với lượng còn lại.
- Chọn Oxygen, Battery trong Main để chỉnh thông số trong Inspector. Chọn Camera3D/Lamp trong scene Lena để chỉnh Spot Range. HUD chính cập nhật định kỳ 5 Hz và khi tương tác. Debug mặc định ẩn.

## Cấu trúc

- Main giữ một Lena, LevelRoot và HUD. Player dùng CharacterBody3D với capsule và camera nằm trong capsule. Camera có mặt phẳng gần 4 cm.
- `game/scripts/gameplay/` tách điều khiển, camera, trạng thái và Area3D. Khi chuyển vùng, Lena giữ vận tốc hiện tại rồi tiến dần tới vận tốc đích.
- `game/scenes/levels/test_chamber.gd` tái sử dụng đá và vật liệu, dùng một đèn hướng và một đèn lặn không bóng. Shader caustics chỉ chạy trên vật liệu chọn lọc. Âm thanh tổng hợp tại chỗ bằng GDScript. `game/ui/debug_hud.gd` cập nhật 5 lần/giây và khi đổi trạng thái.
- Đặt dữ liệu và tài nguyên dùng trong game ở `game/data/` và `game/assets/`. Giữ raw_assets, builds và .tools ngoài res:// và Git.

- Các script core điều phối chuyển cảnh, âm thanh và checkpoint. Các script gameplay quản lý oxy, pin, đèn và khoang khí. HUD chính ở game/ui/player_hud.gd.

- `game/data/glyphs.json` chứa ID, nét SVG, nghĩa, lựa chọn, ngữ cảnh, lệnh và gợi ý. `game/scripts/language/` giữ logic tương tác, quét, kiến thức và cổng. `game/ui/language_journal.gd` dùng chung bảng nhật ký và điều khiển. Dữ liệu được đọc khi tạo phiên. Preset Windows bao gồm `data/*.json`.

## Kiểm thử

```sh
engine=.tools/Godot.app/Contents/MacOS/Godot
"$engine" --headless --path game --import
"$engine" --headless --path game --script ../tests/smoke.gd --quit-after 60
"$engine" --path game --script ../tests/smoke.gd --quit-after 60
"$engine" --path game --script ../tests/smoke.gd --quit-after 1800 -- --survival --language
"$engine" --path game --script ../tests/sentinel.gd --quit-after 3200
/usr/bin/time -l "$engine" --path game --script ../tests/benchmark.gd
/usr/bin/time -l "$engine" --path game --script ../tests/benchmark.gd -- --sentinel
```

Smoke test cần in `ATLANTIS_SMOKE_OK` và thoát với mã 0. Bản có cửa sổ kiểm tra thêm chế độ chuột và xoay camera bằng sự kiện giả lập. Khi chơi thử trực tiếp, kiểm tra độ nhạy, quán tính, góc nhìn ở sát tường và cảm giác đi qua cửa ngập.

Thêm `-- --short` sau benchmark.gd để đo 60 giây. Benchmark dùng cửa sổ đồ họa, nhả chuột, chờ 2 giây rồi lặp tuyến 10 giây trong 10 phút. Để cửa sổ chạy và tránh nhấn phím trong lúc đo. FPS tính từ số khung trên thời gian thực. p95/p99 lấy từ khoảng thời gian giữa hai tín hiệu process_frame, bao gồm thời gian chờ giới hạn FPS. RAM lấy từ maximum resident set size của time -l trên macOS.

## Build Windows x64

Workflow Atlantis Windows chạy thủ công trên GitHub Actions khi được xác nhận và còn hạn mức miễn phí. Runner Linux xác minh SHA-512, giải nén template Windows Release, kiểm thử và xuất Atlantis.exe cùng Atlantis.pck. Giữ hai tệp cùng thư mục. Artifact lưu 3 ngày. Máy Mac không cần Export Templates.


Bài Sentinel cần in `SENTINEL_OK` và thoát mã 0. Chạy từng benchmark riêng. Tuyến gốc ở trước cổng nên AI ngủ. Kịch bản `--sentinel` kéo dài 120 giây, tự mở cổng, đặt Lena luân phiên ở chỗ nấp và trên tuyến tuần tra, bật tắt đèn và máy quét. AI tự chuyển trạng thái và checkpoint tự hồi sinh. Bộ đếm suspicions ghi lần vào SUSPICIOUS, chases ghi lần vào CHASE kể cả tái phát hiện, stalls ghi lần kích hoạt thoát kẹt.
