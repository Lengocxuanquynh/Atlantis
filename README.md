# Atlantis: Echoes of the Deep · v0.0.2

Bản thử điều khiển Lena trong khoang Thalassa. GDD 2.0 quy định nội dung và TDD 1.0 quy định kỹ thuật. Hai DOCX gốc nằm ngoài Git.

## Chạy trên Mac

Từ thư mục chứa README, chạy Godot 4.5.1 Standard bằng lệnh sau.

```sh
.tools/Godot.app/Contents/MacOS/Godot --path game
```

Hoặc mở `game/project.godot` trong Godot và nhấn F5. Bản sao Git cần Godot riêng. Cấu hình mặc định dùng Compatibility, 1280 × 720 và giới hạn 30 FPS.

## Thử điều khiển

Đi theo vạch màu cam qua hành lang. Khi capsule chạm vùng nước ở vạch ngọc, HUD đổi từ WALKING sang SWIMMING. Bơi lên qua khối cam, hướng đến hai vòng ngọc rồi quay về phía hành lang. Đây là khoang ngập toàn chiều cao, không có mặt nước ngang. Vòng và tín hiệu là mốc thị giác.

| Thao tác | Chức năng |
|---|---|
| W A S D | Đi hoặc bơi, W và S theo hướng nhìn khi bơi |
| Chuột | Xoay đầu, giới hạn góc dọc ±85° |
| Space | Nhấn để nhảy trên sàn, giữ để bơi lên |
| Ctrl | Bơi xuống |
| Shift | Giữ khi bơi để tăng tốc từ 3 lên 6 m/s |
| Esc / click trái | Nhả / khóa lại chuột. Mô phỏng vẫn chạy |
| H | Ẩn hoặc hiện HUD kiểm thử |
| B | Bật hoặc tắt tín hiệu vàng từ v0.0.1 |

Đóng cửa sổ để thoát. Trong editor, mở `game/scenes/player/player.tscn`, chọn Camera3D và chỉnh Sensitivity (độ trên mỗi pixel, mặc định 0,12) hoặc Field Of View (75°) trong Inspector trước khi chạy. Tốc độ đi là 4 m/s. Bản này chưa giới hạn thời gian tăng tốc và chưa có pin hoặc oxy.

## Cấu trúc

- Main giữ một Lena, LevelRoot và HUD. Player dùng CharacterBody3D với capsule và camera nằm trong capsule. Camera có mặt phẳng gần 4 cm.
- `game/scripts/gameplay/` tách điều khiển, camera, trạng thái và Area3D. Khi chuyển vùng, Lena giữ vận tốc hiện tại rồi tiến dần tới vận tốc đích.
- `game/scenes/levels/test_chamber.gd` dựng phòng bằng khối hộp, tái sử dụng vật liệu và một đèn không bóng. `game/ui/debug_hud.gd` cập nhật 5 lần/giây và khi đổi trạng thái.
- Đặt dữ liệu và tài nguyên dùng trong game ở `game/data/` và `game/assets/`. Giữ raw_assets, builds và .tools ngoài res:// và Git.

## Kiểm thử

```sh
engine=.tools/Godot.app/Contents/MacOS/Godot
"$engine" --headless --path game --import
"$engine" --headless --path game --script ../tests/smoke.gd --quit-after 60
"$engine" --path game --script ../tests/smoke.gd --quit-after 60
/usr/bin/time -l "$engine" --path game --script ../tests/benchmark.gd
```

Smoke test cần in `ATLANTIS_SMOKE_OK` và thoát với mã 0. Bản có cửa sổ kiểm tra thêm chế độ chuột và xoay camera bằng sự kiện giả lập. Khi chơi thử trực tiếp, kiểm tra độ nhạy, quán tính, góc nhìn ở sát tường và cảm giác đi qua cửa ngập.

Benchmark dùng cửa sổ đồ họa, nhả chuột, chờ 2 giây rồi lặp tuyến 10 giây trong 10 phút. Để cửa sổ chạy và tránh nhấn phím trong lúc đo. FPS tính từ số khung trên thời gian thực. p95/p99 lấy từ khoảng thời gian giữa hai tín hiệu process_frame, bao gồm thời gian chờ giới hạn FPS. RAM lấy từ maximum resident set size của time -l trên macOS.

## Build Windows x64

Workflow Atlantis Windows chạy thủ công trên GitHub Actions khi được xác nhận và còn hạn mức miễn phí. Runner Linux xác minh SHA-512, giải nén template Windows Release, kiểm thử và xuất Atlantis.exe cùng Atlantis.pck. Giữ hai tệp cùng thư mục. Artifact lưu 3 ngày. Máy Mac không cần Export Templates.
