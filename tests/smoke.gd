extends SceneTree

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
	check(not hud.visible, "hide HUD")
	tap(KEY_H)
	tap(KEY_ESCAPE)
	if DisplayServer.get_name() != "headless":
		check(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "release")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	check(beacon.visible and hud.visible, "restore HUD and signal")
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
	if failures.is_empty():
		print("ATLANTIS_SMOKE_OK")
	quit(0 if failures.is_empty() else 1)
