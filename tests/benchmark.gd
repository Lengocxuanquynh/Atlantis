extends SceneTree

const Player = preload("res://scripts/gameplay/player_controller.gd")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var player: Player = current_scene.get_node("Lena")
	await create_timer(2.0).timeout
	var samples: Array[int] = []
	var start := Time.get_ticks_usec()
	var last := start
	var leg := -1
	var changes := 0
	var previous := player.mode
	while last - start < 600000000:
		await process_frame
		var now := Time.get_ticks_usec()
		samples.append(now - last)
		last = now
		var phase := int((now - start) / 1000000.0) % 10
		if phase != leg:
			leg = phase
			for action: String in ["forward", "back", "rise", "dive", "sprint"]:
				Input.action_release(action)
			Input.action_press("forward" if phase < 5 else "back")
			if phase == 2:
				Input.action_press("rise")
			if phase == 6:
				Input.action_press("sprint")
			if phase == 7:
				Input.action_press("dive")
		if player.mode != previous:
			changes += 1
			previous = player.mode
	samples.sort()
	var n := samples.size()
	print("frames=%d fps=%.3f p95=%.3f ms p99=%.3f ms transitions=%d" % [
		n, n * 1e6 / (last - start), samples[ceili(n * 0.95) - 1] / 1000.0,
		samples[ceili(n * 0.99) - 1] / 1000.0, changes])
	quit(0 if changes >= 100 else 1)
