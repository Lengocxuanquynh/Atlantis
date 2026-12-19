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
@onready var station: Area3D = $LevelRoot/Station
var submerged := false
var elapsed := 0.0


func _ready() -> void:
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
		return
	oxygen.update(delta, submerged, battery.journey)
	var rate := battery.light_cost if lamp.visible else 0.0
	if player.sprinting:
		rate += battery.boost_cost
	battery.consume(rate * delta)
	elapsed += delta
	if elapsed >= 0.2:
		refresh()


func refresh() -> void:
	elapsed = 0
	hud.refresh(oxygen.remaining / oxygen.capacity, battery.charge / battery.capacity,
		lamp.visible, station.overlaps_body(player), battery.journey, oxygen.level)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_signal"):
		$LevelRoot/Signal.visible = not $LevelRoot/Signal.visible
	elif event.is_action_pressed("light") and battery.available():
		lamp.switch(not lamp.visible)
		refresh()
	elif event.is_action_pressed("interact") and station.overlaps_body(player):
		battery.charge = battery.capacity
		player.can_boost = true
		hud.notify("Đã sạc đầy pin")
		refresh()
