extends SceneTree


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	if change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) != OK:
		quit(1)
		return
	await scene_changed
	var beacon := current_scene.get_node("LevelRoot/Signal") as MeshInstance3D
	if not beacon.visible or not root.get_camera_3d() or Engine.max_fps != 30:
		quit(1)
		return
	if root.get_visible_rect().size != Vector2(1280, 720):
		quit(1)
		return
	var key := InputEventKey.new()
	key.physical_keycode = KEY_SPACE
	key.pressed = true
	root.push_input(key)
	if beacon.visible:
		quit(1)
		return
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click)
	if not beacon.visible:
		quit(1)
		return
	print("ATLANTIS_SMOKE_OK")
	quit()
