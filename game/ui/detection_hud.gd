extends VBoxContainer

const State = preload("../scripts/ai/sentinel_state_machine.gd").State
const TEXT := ["", "◈   Đang bị quan sát", "?   Tín hiệu khả nghi", "◇   Đang điều tra", "!   Đang truy đuổi", "!   Đã bị giữ", "◇   Đang rút lui"]
var title := Label.new()
var meter := ProgressBar.new()
var fill := StyleBoxFlat.new()


func _ready() -> void:
	hide()
	set_anchors_preset(PRESET_CENTER_TOP)
	position = Vector2(498, 16)
	custom_minimum_size.x = 284
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_constant_override("outline_size", 5)
	title.add_theme_font_size_override("font_size", 18)
	add_child(title)
	meter.custom_minimum_size.y = 7
	meter.show_percentage = false
	meter.add_theme_stylebox_override("fill", fill)
	add_child(meter)


func refresh(state: int, value: float, color: Color) -> void:
	visible = state != State.DORMANT and (value > 0 or state in [State.INVESTIGATE, State.CHASE, State.CAPTURE])
	if visible:
		title.text = "%s   %d%%" % [TEXT[state], ceili(value)]
		fill.bg_color = color
		meter.value = value
