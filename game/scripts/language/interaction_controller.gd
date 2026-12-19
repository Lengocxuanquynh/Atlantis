extends RayCast3D

const Target = preload("interactable.gd")
signal activated(item: Target)
signal focused(item: Target)
var current: Target


func _ready() -> void:
	target_position = Vector3(0, 0, -3.5)
	collision_mask = 1 | 4
	enabled = true


func detect() -> void:
	var item := get_collider() as Target
	if item != current:
		current = item
		focused.emit(item)


func _physics_process(_delta: float) -> void:
	detect()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		force_raycast_update()
		detect()
		if current:
			activated.emit(current)
