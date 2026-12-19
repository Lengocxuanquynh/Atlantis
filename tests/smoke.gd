extends SceneTree

const Main = preload("res://scripts/core/main.gd")
const Player = preload("res://scripts/gameplay/player_controller.gd")
const Mode = Player.State.Mode
var player: Player
var failures: Array[String] = []


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, label: String) -> void:
	if not ok:
		failures.append(label)
		printerr("FAIL ", label)


func key_event(code: Key, down: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = down
	return event


func tap(code: Key) -> void:
	root.push_input(key_event(code, true))
	root.push_input(key_event(code, false))


func ticks(count: int) -> void:
	for i in count:
		await physics_frame


func run() -> void:
	if change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) != OK:
		quit(1)
		return
	await scene_changed
	player = current_scene.get_node("Lena")
	var camera := player.camera
	var beacon := current_scene.get_node("LevelRoot/Signal") as MeshInstance3D
	var hud := current_scene.get_node("HUD/Debug") as Label
	check(root.get_camera_3d() == camera and Engine.max_fps == 30, "camera/FPS")
	check(root.get_visible_rect().size == Vector2(1280, 720), "viewport")
	var keys := {"forward": KEY_W, "back": KEY_S, "left": KEY_A, "right": KEY_D,
		"rise": KEY_SPACE, "dive": KEY_CTRL, "sprint": KEY_SHIFT}
	for action: String in keys:
		check(key_event(keys[action], true).is_action_pressed(action), action)
	tap(KEY_B)
	check(not beacon.visible, "beacon off")
	tap(KEY_B)
	tap(KEY_H)
	check(hud.visible, "show HUD")
	tap(KEY_H)
	tap(KEY_ESCAPE)
	if DisplayServer.get_name() != "headless":
		check(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "release")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	check(beacon.visible and not hud.visible, "restore HUD and signal")
	if DisplayServer.get_name() != "headless":
		check(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "capture")
		var motion := InputEventMouseMotion.new()
		motion.screen_relative = Vector2(40, -2000)
		root.push_input(motion)
		await process_frame
		await process_frame
		check(player.rotation.y < 0 and camera.rotation.x > 0 and camera.rotation.x <= deg_to_rad(85), "look")
		motion.screen_relative = Vector2(-40, 85.0 / 0.12)
		root.push_input(motion)
		tap(KEY_ESCAPE)
	await ticks(5)
	check(player.is_on_floor() and player.mode == Mode.WALKING, "floor")
	for action: String in ["forward", "back", "left", "right"]:
		player.velocity = Vector3.ZERO
		Input.action_press(action)
		await ticks(2)
		Input.action_release(action)
		var local := player.global_basis.inverse() * player.velocity
		check(local.dot({"forward": Vector3.FORWARD, "back": Vector3.BACK,
			"left": Vector3.LEFT, "right": Vector3.RIGHT}[action]) > 0, action)
	Input.action_press("forward")
	Input.action_press("right")
	await ticks(18)
	check(is_equal_approx(Vector2(player.velocity.x, player.velocity.z).length(), 4.0), "walking diagonal")
	Input.action_release("forward")
	Input.action_release("right")
	await process_frame
	Input.action_press("rise")
	await ticks(2)
	Input.action_release("rise")
	check(player.velocity.y > 0 and beacon.visible, "jump")
	player.position = Vector3(0, 0.91, 0.6)
	player.velocity = Vector3.FORWARD * 4
	Input.action_press("forward")
	await ticks(9)
	check(player.mode == Mode.SWIMMING and player.velocity.z < -2.9, "water entry")
	player.position.y = 3.0
	Input.action_press("rise")
	await ticks(3)
	check(player.velocity.y > 0, "ascend")
	Input.action_release("rise")
	Input.action_press("dive")
	await ticks(6)
	check(player.velocity.y < 0, "dive")
	Input.action_release("dive")
	camera.set_process(false)
	camera.rotation.x = 0.6
	Input.action_press("right")
	Input.action_press("sprint")
	await ticks(12)
	check(player.sprinting and player.velocity.length() > 3 and player.velocity.length() <= 6.001, "sprint")
	check(player.velocity.y > 0, "camera swim")
	Input.action_release("sprint")
	Input.action_release("forward")
	Input.action_release("right")
	var speed := player.velocity.length()
	await ticks(3)
	check(player.velocity.length() < speed and player.velocity.length() > 0, "drag")
	player.position = Vector3(0, 1, 0.25)
	player.velocity = Vector3.BACK * 3
	Input.action_press("back")
	await ticks(8)
	check(player.mode == Mode.WALKING and player.velocity.z > 2, "water exit")
	player.position = Vector3(0, 0.91, 9.55)
	await ticks(5)
	Input.action_release("back")
	check(player.position.z < 9.63 and player.is_on_wall(), "wall")
	tap(KEY_F)
	check(current_scene.lamp.visible, "lamp")
	tap(KEY_F)
	check(not current_scene.lamp.visible and current_scene.oxygen.capacity == 180, "gear")
	if "--survival" in OS.get_cmdline_user_args():
		await survival()
	current_scene.get_node("Audio").stop_all()
	await ticks(5)
	if failures.is_empty():
		print("ATLANTIS_SMOKE_OK")
	quit(0 if failures.is_empty() else 1)


func survival() -> void:
	var game := current_scene as Main
	var air := game.oxygen
	var power := game.battery
	var env := game.get_node("LevelRoot/WorldEnvironment")
	var audio := game.get_node("Audio")
	var hud := game.hud
	player.position = Vector3(0, 3, -3)
	player.velocity = Vector3.ZERO
	await ticks(50)
	check(game.submerged and env.environment.fog_enabled and env.blend == 1, "wet fog")
	check(audio.sea.playing and audio.sea.volume_db > -9, "wet audio")
	check(air.remaining < 180, "oxygen drain")
	tap(KEY_F)
	await ticks(6)
	check(power.charge < 100 and game.lamp.visible, "lamp cost")
	tap(KEY_P)
	var before := Vector2(air.remaining, power.charge)
	await ticks(5)
	check(paused and before == Vector2(air.remaining, power.charge), "pause")
	tap(KEY_J)
	tap(KEY_P)
	await ticks(6)
	check(not paused and power.journey and before == Vector2(air.remaining, power.charge), "journey")
	tap(KEY_P)
	tap(KEY_J)
	tap(KEY_P)
	tap(KEY_F)
	Input.action_press("sprint")
	Input.action_press("forward")
	await ticks(6)
	check(player.sprinting and power.charge < before.y, "boost cost")
	power.charge = 0.01
	tap(KEY_F)
	await ticks(5)
	check(power.charge == 0 and not game.lamp.visible and not player.sprinting and player.velocity.z < 0, "empty")
	Input.action_release("sprint")
	Input.action_release("forward")
	air.remaining = 44
	await ticks(14)
	check(air.level == 1 and hud.warning.text == "OXY THẤP", "low oxygen")
	air.remaining = 17
	await ticks(14)
	check(air.level == 2 and hud.warning.text.contains("KHẨN"), "critical oxygen")
	player.position = Vector3(0, 1, -16.5)
	player.velocity = Vector3.ZERO
	await ticks(50)
	check(game.checkpoint.id == &"archive" and not game.submerged and air.remaining > 17, "air pocket")
	check(not env.environment.fog_enabled and audio.sea.volume_db < -40, "dry transition")
	player.position = Vector3(0, 3, -8)
	await ticks(6)
	air.remaining = 0.01
	await ticks(6)
	check(game.checkpoint.returning, "fade")
	await ticks(65)
	check(not game.checkpoint.returning and player.position.distance_to(game.checkpoint.spawn) < 0.1, "respawn")
	check(air.remaining == 180 and not game.submerged, "refilled")
	player.position = Vector3(-1.6, 1, 6)
	await ticks(15)
	check(hud.hint.text.contains("Sạc") and game.checkpoint.id == &"thalassa", "dock")
	tap(KEY_E)
	check(power.charge == 100 and player.can_boost, "recharge")
	if DisplayServer.get_name() != "headless":
		for resolution: Vector2i in [Vector2i(960, 540), Vector2i(1024, 768), Vector2i(1280, 720)]:
			root.size = resolution
			await ticks(8)
			print(root.size, root.get_final_transform())
			var rect := Rect2(Vector2.ZERO, Vector2(root.size))
			check(root.size == resolution, "window " + str(resolution))
			for item: Control in [hud.status, hud.hint, hud.oxygen, hud.battery]:
				var bounds := root.get_final_transform() * item.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, item.size)
				check(rect.encloses(bounds) and bounds.has_area(), str(resolution) + str(bounds))
