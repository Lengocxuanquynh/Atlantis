extends Node

signal warning(level: int)
signal depleted
@export var capacity: float = 180.0
@export var refill_rate: float = 30.0
@export var low: float = 0.25
@export var critical: float = 0.10
@onready var remaining: float = capacity
var level := 0


func update(delta: float, submerged: bool, journey: bool) -> void:
	if not submerged:
		remaining = minf(capacity, remaining + delta * refill_rate)
	elif not journey:
		remaining = maxf(0, remaining - delta)
	var ratio := remaining / capacity
	var next := 2 if ratio < critical else (1 if ratio < low else 0)
	if next != level:
		level = next
		warning.emit(level)
	if remaining <= 0:
		depleted.emit()
