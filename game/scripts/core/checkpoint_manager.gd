extends Node

signal recovery(active: bool)
var respawns := 0
var id: StringName = &"thalassa"
var spawn := Vector3(0, 0.91, 7)
var returning := false


func record(key: StringName, point: Vector3) -> void:
	id = key
	spawn = point


func recover(player: CharacterBody3D, fade: ColorRect, oxygen: Node) -> void:
	if returning:
		return
	returning = true
	respawns += 1
	recovery.emit(true)
	var had_input: bool = player.camera.is_processing_unhandled_input()
	var had_smoothing: bool = player.camera.is_processing()
	player.camera.set_process_unhandled_input(false)
	player.camera.set_process(false)
	player.set_physics_process(false)
	var tween := create_tween()
	tween.tween_property(fade, "modulate:a", 1.0, 0.35)
	await tween.finished
	player.velocity = Vector3.ZERO
	player.global_position = spawn
	player.sprinting = false
	var yaw := PI if spawn.z < 0 else 0.0
	player.rotation.y = yaw
	player.camera.rotation.x = 0
	player.camera.target = Vector2(yaw, 0)
	oxygen.remaining = oxygen.capacity
	oxygen.update(0, false, false)
	await create_tween().tween_property(fade, "modulate:a", 0.0, 0.45).finished
	player.set_physics_process(true)
	player.camera.set_process(had_smoothing)
	player.camera.set_process_unhandled_input(had_input)
	returning = false
	recovery.emit(false)
