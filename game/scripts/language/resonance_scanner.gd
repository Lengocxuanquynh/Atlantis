extends RefCounted

const Target = preload("interactable.gd")
const Language = preload("language_manager.gd")
const Battery = preload("../gameplay/battery_system.gd")
const SECONDS := 1.2
const COST := 2.0
var active := false
var progress := 0.0
var target: Target


func focus(item: Target) -> void:
	target = item
	progress = 0


func toggle(power: Battery) -> void:
	active = not active and power.available()
	progress = 0


func step(delta: float, language: Language, power: Battery) -> void:
	if not active or not target or target.kind != "glyph" or language.known(target.id, target.context):
		return
	var amount := minf(delta, SECONDS - progress)
	power.consume(amount * COST)
	if not power.available():
		active = false
		progress = 0
		return
	progress += amount
	if progress >= SECONDS:
		progress = 0
		language.record(target.id, target.context)
