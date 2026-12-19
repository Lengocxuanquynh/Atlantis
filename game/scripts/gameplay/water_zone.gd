extends Area3D

const Player = preload("res://scripts/gameplay/player_controller.gd")


func _ready() -> void:
	body_entered.connect(_contact.bind(1))
	body_exited.connect(_contact.bind(-1))


func _contact(body: Node3D, amount: int) -> void:
	if body is Player:
		body.change_water_count(amount)
