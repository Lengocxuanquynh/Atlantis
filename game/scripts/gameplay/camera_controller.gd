extends Camera3D

@export_range(0.01, 0.5, 0.01) var sensitivity: float = 0.12
@export_range(55, 100) var field_of_view: float = 75
@onready var body: Node3D = get_parent()
var target := Vector2.ZERO


func _ready() -> void:
	fov = field_of_view
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("release_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event.is_action_pressed("recapture"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		target -= event.screen_relative * deg_to_rad(sensitivity)
		target.y = clampf(target.y, -deg_to_rad(85), deg_to_rad(85))


func _process(delta: float) -> void:
	var weight := 1.0 - exp(-24.0 * delta)
	body.rotation.y = lerp_angle(body.rotation.y, target.x, weight)
	rotation.x = lerpf(rotation.x, target.y, weight)
