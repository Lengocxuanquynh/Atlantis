extends Node3D

const CheckpointManager = preload("res://scripts/core/checkpoint_manager.gd")
const PlayerHud = preload("res://ui/player_hud.gd")
const FlashlightController = preload("res://scripts/gameplay/flashlight_controller.gd")
const BatterySystem = preload("res://scripts/gameplay/battery_system.gd")
const OxygenSystem = preload("res://scripts/gameplay/oxygen_system.gd")
const PlayerController = preload("res://scripts/gameplay/player_controller.gd")
@onready var player := $Lena as PlayerController
@onready var oxygen := $Oxygen as OxygenSystem
@onready var battery := $Battery as BatterySystem
@onready var lamp := $Lena/Camera3D/Lamp as FlashlightController
@onready var hud := $HUD/PlayerHUD as PlayerHud
@onready var checkpoint := $Checkpoint as CheckpointManager
const Interaction = preload("../language/interaction_controller.gd")
const Target = preload("../language/interactable.gd")
var language := preload("../language/language_manager.gd").new()
var puzzle := preload("../language/puzzle_controller.gd").new()
var scanner := preload("../language/resonance_scanner.gd").new()
var gate := preload("../language/gate_controller.gd").new()
var journal := preload("../../ui/language_journal.gd").new()
var ray := Interaction.new()
const Sentinel = preload("../ai/sentinel_controller.gd")
var sentinel: Sentinel = preload("../../scenes/actors/sentinel.tscn").instantiate()
var alert := preload("../../ui/detection_hud.gd").new()
var submerged := false
var elapsed := 0.0


func _ready() -> void:
	$LevelRoot.add_child(gate)
	gate.build(language)
	$HUD.add_child(alert)
	sentinel.player = player
	sentinel.lamp = lamp
	sentinel.scanner = scanner
	sentinel.battery = battery
	$LevelRoot.add_child(sentinel)
	for hz: int in [250, 510, 620, 830, 160, 330]:
		sentinel.tones.append($Audio.sound(hz, 0.32))
	sentinel.risk.connect(alert.refresh)
	sentinel.captured.connect(capture)
	checkpoint.recovery.connect(sentinel.recovery)
	player.camera.add_child(ray)
	ray.focused.connect(focus)
	ray.activated.connect(interact)
	journal.language = language
	journal.puzzle = puzzle
	$HUD.add_child(journal)
	language.discovered.connect(discovered)
	puzzle.evaluated.connect(gate.feedback)
	puzzle.evaluated.connect($Audio.resonate)
	player.state_changed.connect(change_mode)
	oxygen.warning.connect($Audio.warning)
	oxygen.depleted.connect(checkpoint.recover.bind(player, hud.fade, oxygen))
	lamp.switched.connect($Audio.switched)
	battery.empty.connect(disable_devices)
	hud.journey_requested.connect(toggle_journey)
	$LevelRoot/Pocket.arrived.connect(arrive)
	$LevelRoot/Dock.arrived.connect(arrive)
	refresh()


func arrive(id: StringName, point: Vector3) -> void:
	if not checkpoint.returning:
		checkpoint.record(id, point)
		hud.notify("Khoang khí   /   Checkpoint   •   " + str(id).to_upper())


func change_mode(mode: int) -> void:
	submerged = mode == player.State.Mode.SWIMMING
	$LevelRoot/WorldEnvironment.submerge(submerged)
	$Audio.submerge(submerged)


func disable_devices() -> void:
	scanner.active = false
	scanner.progress = 0
	lamp.switch(false)
	player.can_boost = false
	player.sprinting = false


func toggle_journey() -> void:
	battery.journey = not battery.journey
	player.can_boost = battery.available()
	if not player.can_boost:
		disable_devices()
	hud.notify("Hành trình   •   " + ("BẬT" if battery.journey else "TẮT"))
	refresh()


func _physics_process(delta: float) -> void:
	if checkpoint.returning:
		scanner.progress = 0
		return
	var inside := gate.opened and player.position.z < sentinel.config.entry
	if inside != sentinel.active:
		sentinel.activate(inside)
	scanner.step(delta, language, battery)
	oxygen.update(delta, submerged, battery.journey)
	var rate := battery.light_cost if lamp.visible else 0.0
	if player.sprinting:
		rate += battery.boost_cost
	battery.consume(rate * delta)
	elapsed += delta
	if elapsed >= (0.08 if scanner.active else 0.2):
		refresh()


func refresh() -> void:
	elapsed = 0
	show_target()
	hud.refresh(oxygen.remaining / oxygen.capacity, battery.charge / battery.capacity,
		lamp.visible, battery.journey, oxygen.level)


func _unhandled_input(event: InputEvent) -> void:
	if checkpoint.returning:
		return
	if event.is_action_pressed("toggle_signal"):
		$LevelRoot/Signal.visible = not $LevelRoot/Signal.visible
	elif event.is_action_pressed("light") and battery.available():
		lamp.switch(not lamp.visible)
		refresh()
	elif event.is_action_pressed("scanner") and not checkpoint.returning:
		scanner.toggle(battery)
		if not battery.available():
			hud.notify("Pin cạn   /   Trở về trạm sạc")
		show_target()


func focus(item: Target) -> void:
	scanner.focus(item)
	show_target()


func show_target() -> void:
	var item := scanner.target
	hud.lens.visible = scanner.active
	hud.scan.text = "[   CỘNG HƯỞNG   ]" if scanner.active else ""
	hud.prompt.text = item.prompt if item else ""
	if item and item.kind == "glyph":
		if language.known(item.id, item.context):
			hud.prompt.text = "Đã ghi nhận   /   Tab   Nhật ký"
		elif scanner.active:
			hud.prompt.text = "Giữ tâm ngắm   •   %d%%" % int(scanner.progress / scanner.SECONDS * 100)
		else:
			hud.prompt.text = "Q   /   Quét   •   " + item.prompt


func discovered(id: String) -> void:
	journal.selected = id
	hud.notify("Đã lưu ngữ cảnh   •   %d/2" % language.evidence[id].size())
	$Audio.chime(true)
	show_target()


func interact(item: Target) -> void:
	if checkpoint.returning:
		return
	match item.kind:
		"charge":
			battery.charge = battery.capacity
			player.can_boost = true
			hud.notify("Đã sạc đầy pin")
			refresh()
		"gate", "record":
			journal.open("record")
		"panel":
			journal.open("panel")
		"glyph":
			if language.known(item.id, item.context):
				journal.selected = item.id
				journal.open("journal")


func capture() -> void:
	if checkpoint.returning or battery.journey:
		return
	hud.notify("Sentinel   /   Đưa về khoang khí")
	checkpoint.recover(player, hud.fade, oxygen)
