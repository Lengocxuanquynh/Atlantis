extends SceneTree


func _initialize() -> void:
	Engine.set_meta("atlantis_test", true)
	run.call_deferred()


func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await create_timer(2).timeout
	for cap: int in [30, 60]:
		Engine.max_fps = cap
		var metrics := preload("metrics.gd").new()
		var start := Time.get_ticks_msec()
		while Time.get_ticks_msec() - start < 12000:
			await process_frame
			metrics.sample()
		print("Diagnostic cap ", cap)
		metrics.report()
	Engine.max_fps = 30
	current_scene.get_node("Audio").stop_all()
	await create_timer(0.3).timeout
	quit()
