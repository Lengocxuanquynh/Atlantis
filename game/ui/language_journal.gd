extends PanelContainer

const Language = preload("../scripts/language/language_manager.gd")
const Puzzle = preload("../scripts/language/puzzle_controller.gd")
const Hints = preload("../scripts/language/hint_system.gd")
const GOLD := Color("ffdb94")
const TEAL := Color("84ffea")
var language: Language
var puzzle: Puzzle
var hints := Hints.new()
var selected := ""
var page := ""
var content := VBoxContainer.new()
var previous_mouse: Input.MouseMode


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("041b29fa")
	panel.border_color = Color("29888b")
	panel.set_border_width_all(2)
	panel.set_corner_radius_all(15)
	panel.set_content_margin_all(26)
	add_theme_stylebox_override("panel", panel)
	add_child(content)
	content.add_theme_constant_override("separation", 12)
	set_anchors_and_offsets_preset(PRESET_CENTER)
	custom_minimum_size = Vector2(920, 536)
	position = Vector2(180, 92)
	hide()


func _input(event: InputEvent) -> void:
	if visible:
		if event.is_action_pressed("journal") or event.is_action_pressed("release_mouse"):
			close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("pause_game") or event.is_action_pressed("journey"):
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("journal") and not get_tree().paused:
		open("journal")
		get_viewport().set_input_as_handled()


func open(section: String) -> void:
	if get_tree().paused:
		return
	page = section
	previous_mouse = Input.mouse_mode
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show()
	rebuild()


func close() -> void:
	hide()
	get_tree().paused = false
	Input.mouse_mode = previous_mouse


func line(caption: String, color: Color = Color.WHITE, font_size: int = 19) -> Label:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.text = caption
	label.modulate = color
	label.add_theme_font_size_override("font_size", font_size)
	content.add_child(label)
	return label


func row() -> HBoxContainer:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	content.add_child(box)
	return box


func button(parent: Control, caption: String, action: Callable) -> Button:
	var control := Button.new()
	control.text = caption
	control.custom_minimum_size = Vector2(128, 40)
	control.add_theme_font_size_override("font_size", 18)
	control.add_theme_color_override("font_color", TEAL)
	control.pressed.connect(action)
	parent.add_child(control)
	return control


func rebuild(message: String = "") -> void:
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()
	var total := language.glyphs.size()
	var score := language.score
	line("ATLANTIS    /    %s" % ("NHẬT KÝ NGÔN NGỮ" if page == "journal" else "CỔNG TRIỀU TỊCH"), TEAL, 25)
	line("Thấu hiểu bộ thử    %d / %d     •     %.1f%%" % [score.confirmed.size(), total, score.percentage(total)], GOLD)
	if page != "journal":
		line(language.data.clue)
	if page != "record":
		var scroll := ScrollContainer.new()
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.custom_minimum_size.y = 98
		content.add_child(scroll)
		var strip := HBoxContainer.new()
		strip.add_theme_constant_override("separation", 10)
		scroll.add_child(strip)
		for id: String in language.glyphs:
			var discovered := language.evidence.has(id)
			var confirmed := score.confirmed.has(id)
			var tile := button(strip, "", select.bind(id))
			tile.custom_minimum_size = Vector2(96, 82)
			tile.disabled = not discovered or (page == "panel" and (not confirmed or puzzle.solved))
			if discovered:
				tile.icon = language.glyphs[id].icon
				tile.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
				tile.add_theme_constant_override("icon_max_width", 56)
				tile.modulate = GOLD if confirmed else Color.WHITE
				if confirmed:
					tile.text = "✓"
					tile.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
				tile.tooltip_text = language.guesses.get(id, "Chưa gán nghĩa")
				tile.self_modulate.a = 1.0 if id == selected or page == "panel" else 0.77
			else:
				tile.text = "?"
	if page == "journal":
		details()
	elif page == "panel":
		var words: PackedStringArray = []
		for id: String in puzzle.sequence:
			words.append(language.guesses[id])
		line("Cổng đã mở" if puzzle.solved else "Chọn ba dấu đã xác nhận    /    " + "   →   ".join(words), TEAL)
	line(message, GOLD)
	var footer := row()
	if page == "panel" and not puzzle.solved:
		button(footer, "Xóa lệnh", reset)
	button(footer, "Gợi ý  %d/3" % hints.level, suggest)
	button(footer, "Đóng   [Tab]", close)


func details() -> void:
	if not language.evidence.has(selected):
		if language.evidence.is_empty():
			line("Bật Q và giữ tâm ngắm trên một bia. Tìm dấu tương ứng ở phía đối diện.")
			return
		selected = language.evidence.keys()[0]
	var clues: Array = language.evidence[selected]
	var locked := language.score.confirmed.has(selected)
	var state := "Đã xác nhận" if locked else ("Giả thuyết" if language.guesses.has(selected) else "Chưa biết")
	line("%s   /   %s      •      Bằng chứng %d/2" % [state, language.guesses.get(selected, "—"), clues.size()], TEAL, 21)
	for key: String in clues:
		line(language.glyphs[selected].contexts[key])
	if not locked:
		var options := row()
		for word: String in language.glyphs[selected].choices:
			button(options, word, guess.bind(word))
		button(options, "Xác nhận", confirm).disabled = clues.size() < 2 or not language.guesses.has(selected)


func select(id: String) -> void:
	if page == "panel":
		puzzle.choose(id, language)
		if puzzle.solved:
			close()
		elif puzzle.sequence.is_empty():
			rebuild("Sai trình tự. Kiểm tra lại văn khắc rồi thử lại.")
		else:
			rebuild()
	else:
		selected = id
		rebuild()


func guess(word: String) -> void:
	language.propose(selected, word)
	rebuild()


func confirm() -> void:
	rebuild("Đã xác nhận." if language.confirm(selected) else "Chưa khớp với bằng chứng.")


func reset() -> void:
	puzzle.sequence.clear()
	rebuild()


func suggest() -> void:
	rebuild(hints.request(language.data.hints))
