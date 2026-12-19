extends CanvasLayer

signal command(action: String, slot: int)
var panel := ColorRect.new()
var rows := VBoxContainer.new()
var info := Label.new()
var heading := Label.new()
var home := true
var loading := false
var page := ""
var game: Node


func _ready() -> void:
	layer = 20
	process_mode = PROCESS_MODE_ALWAYS
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.color = Color("021625f5")
	panel.draw.connect(draw_compass)
	panel.add_child(rows)
	rows.position = Vector2(240, 92)
	rows.custom_minimum_size.x = 800
	rows.add_theme_constant_override("separation", 10)
	rows.add_child(heading)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 33)
	heading.modulate = Color("8ffff0")
	rows.add_child(info)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.modulate = Color("ffda92")
	info.custom_minimum_size.y = 42
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hide()


func option(text: String, action: String, index: int = -1, enabled: bool = true) -> void:
	var b := Button.new()
	b.text = text
	b.clip_text = true
	b.tooltip_text = text
	var base := StyleBoxFlat.new()
	base.bg_color = Color("0a3040")
	base.border_width_left = 3
	base.border_color = Color("37a89e")
	base.set_corner_radius_all(6)
	b.add_theme_stylebox_override("normal", base)
	var hover := base.duplicate() as StyleBoxFlat
	hover.bg_color = Color("135566")
	hover.border_color = Color("ffda92")
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_color_override("font_hover_color", Color("ffda92"))
	b.disabled = not enabled
	b.custom_minimum_size.y = 48
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(func() -> void: command.emit(action, index))
	rows.add_child(b)


func draw_page(section: String, message: String = "") -> void:
	page = section
	panel.color = Color("021625") if section in ["home","loading"] else Color("021625fa")
	for i in range(rows.get_child_count() - 1, 1, -1):
		var child := rows.get_child(i)
		rows.remove_child(child)
		child.queue_free()
	show()
	get_tree().paused = true
	game.journal.set_process_input(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	info.text = message
	heading.text = "A T L A N T I S    /    ECHOES OF THE DEEP"
	match section:
		"home":
			home = true
			var latest: int = game.saves.latest()
			option("Tiếp tục", "load", latest, latest >= 0)
			option("Chơi mới", "new")
			option("Tải trò chơi", "slots")
			option("Cài đặt", "settings")
			option("Thoát", "exit")
		"pause":
			home = false
			heading.text = "TẠM DỪNG    /    " + game.state.level
			if not game.safe() and message.is_empty():
				info.text = "Chỉ lưu thủ công tại THALASSA hoặc ARCHIVE."
			option("Tiếp tục    [P]", "resume")
			option("Lưu trò chơi", "save", -1, game.safe())
			option("Tải trò chơi", "slots")
			option("Cài đặt", "settings")
			option("Hành trình    [J]    " + ("BẬT" if game.battery.journey else "TẮT"), "journey")
			option("Về menu chính", "return")
		"slots", "save":
			heading.text = "TẢI TRÒ CHƠI" if section == "slots" else "LƯU TRÒ CHƠI"
			for i in range(0 if section == "slots" else 1, 4):
				var data: Dictionary = game.saves.read(i)
				var detail: String = game.saves.message
				if not data.is_empty():
					var stamp := Time.get_datetime_string_from_unix_time(int(data.saved_at), true)
					detail = "%s   •   %s UTC   •   %d phút   %s" % [game.registry[data.level_id].name, stamp, int(data.play_time_seconds / 60), detail]
				var title := "Tự động" if i == 0 else "Ô %d" % i
				option(title + "    /    " + detail, "load" if section == "slots" else "write", i, section == "save" or not data.is_empty())
			option("Quay lại", "back")
		"settings":
			heading.text = "CÀI ĐẶT"
			option("Độ nhạy chuột     %.2f    /    Điều chỉnh" % game.player.camera.sensitivity, "sensitivity")
			option("Góc nhìn     %d°    /    Điều chỉnh" % game.player.camera.fov, "fov")
			option("Quay lại", "back")
		"new_confirm", "return_confirm":
			heading.text = "XÁC NHẬN"
			option("Đồng ý", "start" if section == "new_confirm" else "home")
			option("Hủy", "back")
		"loading":
			heading.text = "◇    CỔNG ÁP SUẤT    ◇"


func resume() -> void:
	hide()
	home = false
	game.journal.set_process_input(true)
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if game.journal.visible:
		return
	if loading or game.checkpoint.returning:
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause_game") and not home:
		if visible:
			resume()
		else:
			draw_page("pause")
	elif visible and event.is_action_pressed("journey") and page == "pause":
		command.emit("journey", -1)
	elif visible and event.is_action_pressed("release_mouse"):
		if page == "pause":
			resume()
		elif page != "home":
			command.emit("back", -1)
	else:
		return
	get_viewport().set_input_as_handled()


func draw_compass() -> void:
	var center := panel.size / 2
	for radius in [425, 460, 469, 526]:
		panel.draw_arc(center, radius, 0, TAU, 144, Color("134053"), 1.5, true)
	for i in 72:
		var direction := Vector2.from_angle(TAU * i / 72)
		panel.draw_line(center + direction * 470, center + direction * (493 if i % 6 == 0 else 478), Color("287079"), 2)
	for side in [-1, 1]:
		var p := center + Vector2(side * 460, 0)
		panel.draw_polyline(PackedVector2Array([p + Vector2.UP * 18, p + Vector2.RIGHT * 11,
			p + Vector2.DOWN * 18, p + Vector2.LEFT * 11, p + Vector2.UP * 18]), Color("ffda92"), 2, true)
