# Atlantis: Echoes of the Deep · v0.0.1

Mốc M0 kiểm tra khởi động 3D, bàn phím và chuột. Hai tài liệu gốc tại thư mục gốc được giữ ngoài Git. Dùng GDD 2.0 cho nội dung, TDD 1.0 cho kỹ thuật và ngân sách hiệu năng.

## Chạy trên Mac

Dùng Godot Standard 4.5.1 stable. Từ thư mục chứa README, chạy các lệnh sau lần lượt để mở game, mở editor hoặc kiểm thử.

```sh
engine=.tools/Godot.app/Contents/MacOS/Godot
"$engine" --path game
"$engine" --path game --editor
"$engine" --headless --path game --script ../tests/smoke.gd --quit-after 60
```

Nếu dùng bản sao Git, đặt đường dẫn engine theo máy. Có thể mở trực tiếp `game/project.godot` rồi nhấn F5. Phím cách hoặc chuột trái bật/tắt tín hiệu vàng giữa hai vòng ngọc. Esc thoát. Kiểm thử thành công khi có `ATLANTIS_SMOKE_OK` và mã thoát 0.

## Cấu trúc

- `game/` là res://. Main chứa Camera3D, LevelRoot và HUD. Cảnh thử dùng chung mesh vòng, vật liệu unshaded, không có đèn động, bóng, GI, hạt hay xử lý script mỗi khung hình.
- `game/scenes/` chia theo main, player, levels, actors và interactables. `game/scripts/` chia core và gameplay. Dữ liệu, tài nguyên và giao diện nằm trong data, assets và ui.
- `tests/`, `raw_assets/`, `builds/` và `.tools/` nằm ngoài res://. Chỉ tests được quản lý bằng Git.

## Build Windows x64

Workflow Atlantis Windows chỉ chạy thủ công trên GitHub Actions. Chỉ kích hoạt sau khi được phép dùng kho riêng và xác nhận còn hạn mức miễn phí. Runner Linux xác minh SHA-512, giải nén template Windows Release, kiểm thử và xuất Atlantis.exe cùng Atlantis.pck. Giữ hai tệp cùng thư mục. Artifact lưu 3 ngày. Máy Mac không cần Export Templates.
