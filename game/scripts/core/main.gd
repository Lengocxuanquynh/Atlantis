extends Node3D

@onready var beacon: MeshInstance3D = $LevelRoot/Signal


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_signal"):
		beacon.visible = not beacon.visible
	elif event.is_action_pressed(&"ui_cancel"):
		get_tree().quit()
