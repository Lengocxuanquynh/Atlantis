extends Control

signal journey_requested
var oxygen := ProgressBar.new()
var battery := ProgressBar.new()
var status := Label.new()
var hint := Label.new()
var warning := Label.new()
var notice := Label.new()
var prompt := Label.new()
var lens := ColorRect.new()
var scan := Label.new()
var menu := Label.new()
var fade := ColorRect.new()
var timeout := Timer.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	var stack := VBoxContainer.new()
	add_child(stack)
	stack.set_anchors_preset(PRESET_BOTTOM_LEFT)
	stack.position = Vector2(32, size.y - 125)
	stack.custom_minimum_size.x = 260
	stack.add_child(status)
	for bar: ProgressBar in [oxygen, battery]:
		stack.add_child(bar)
		bar.show_percentage = false
		bar.custom_minimum_size.y = 7
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color("66ffed") if bar == oxygen else Color("ffd690")
		bar.add_theme_stylebox_override("fill", fill)
	stack.add_child(hint)
	center(Label.new(), "·", 0.5, 26)
	add_child(lens)
	lens.hide()
	lens.mouse_filter = MOUSE_FILTER_IGNORE
	lens.set_anchors_preset(PRESET_CENTER)
	lens.size = Vector2(240, 240)
	lens.position = (size - lens.size) / 2
	var overlay := ShaderMaterial.new()
	overlay.shader = preload("res://ui/scanner.gdshader")
	lens.material = overlay
	center(prompt, "", 0.68, 19)
	center(scan, "", 0.31, 21)
	scan.modulate = Color("82ffe3")
	center(warning, "", 0.14, 21)
	warning.modulate = Color("ffab67")
	center(notice, "", 0.24, 18)
	center(menu, "TẠM DỪNG     P   Tiếp tục     J   Hành trình", 0.42, 21)
	menu.hide()
	add_child(timeout)
	timeout.one_shot = true
	timeout.timeout.connect(notice.hide)
	add_child(fade)
	fade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	fade.color = Color("00101c")
	fade.modulate.a = 0
	fade.mouse_filter = MOUSE_FILTER_IGNORE


func center(label: Label, caption: String, height: float, font_size: int) -> void:
	add_child(label)
	label.anchor_right = 1
	label.anchor_top = height
	label.anchor_bottom = height
	label.offset_top = -font_size * 0.7
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("outline_size", 5)
	label.text = caption


func notify(message: String) -> void:
	notice.text = message
	notice.show()
	timeout.start(2.5)


func refresh(air: float, power: float, lit: bool, journey: bool, level: int) -> void:
	oxygen.value = air * 100
	battery.value = power * 100
	status.text = "O₂  %d%%    PIN  %d%%    ĐÈN  %s" % [ceili(air * 100), ceili(power * 100), "ON" if lit else "OFF"]
	hint.text = "F  Đèn   Q  Quét   Tab  Nhật ký   P  Tạm dừng" + ("   •   Hành trình" if journey else "")
	warning.text = ["", "OXY THẤP", "KHẨN CẤP   /   TÌM KHOANG KHÍ"][level]


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_game"):
		get_tree().paused = not get_tree().paused
		menu.visible = get_tree().paused
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if menu.visible else Input.MOUSE_MODE_CAPTURED
	elif menu.visible and event.is_action_pressed("journey"):
		journey_requested.emit()
