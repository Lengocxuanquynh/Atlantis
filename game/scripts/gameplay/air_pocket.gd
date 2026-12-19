extends Area3D

const PlayerController = preload("res://scripts/gameplay/player_controller.gd")
signal arrived(id: StringName, spawn: Vector3)
@export var checkpoint_id: StringName = &"archive"


func _ready() -> void:
	body_entered.connect(contact.bind(1))
	body_exited.connect(contact.bind(-1))


func contact(body: Node3D, amount: int) -> void:
	if body is PlayerController:
		body.change_water_count(0, amount)
		if amount > 0:
			arrived.emit(checkpoint_id, Vector3(global_position.x, 0.91, global_position.z))
