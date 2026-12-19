extends Node

signal empty
@export var capacity: float = 100.0
@export var light_cost: float = 0.6
@export var boost_cost: float = 3.0
@onready var charge: float = capacity
var journey := false


func consume(amount: float) -> void:
	if journey or charge <= 0 or amount <= 0:
		return
	charge = maxf(0, charge - amount)
	if charge == 0:
		empty.emit()


func available() -> bool:
	return journey or charge > 0
