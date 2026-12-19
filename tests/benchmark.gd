extends SceneTree

const Sentinel = preload("res://scripts/ai/sentinel_controller.gd")
const Player = preload("res://scripts/gameplay/player_controller.gd")


func _initialize() -> void:
	Engine.set_meta("atlantis_test", true)
	run.call_deferred()


func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var player: Player = current_scene.get_node("Lena")
	await create_timer(2.0).timeout
	var mixed := "--sentinel" in OS.get_cmdline_user_args()
	var ai: Sentinel
	if mixed:
		current_scene.puzzle.solved = true
		current_scene.gate.feedback(true)
		await current_scene.travel("L02")
		ai = current_scene.sentinel
		await create_timer(2).timeout
	var continuous := "--continuous" in OS.get_cmdline_user_args()
	if continuous:
		current_scene.toggle_journey()
	var metrics := preload("metrics.gd").new()
	var active_frames := 0
	var samples: Array[int] = []
	var start := Time.get_ticks_usec()
	var last := start
	var leg := -1
	var changes := 0
	var returns := 0
	var previous := player.mode
	var seconds := 60 if "--short" in OS.get_cmdline_user_args() else 600
	if mixed:
		seconds = 600
	while last - start < seconds * 1000000:
		await process_frame
		metrics.sample()
		if ai and ai.is_physics_processing():
			active_frames += 1
		var now := Time.get_ticks_usec()
		samples.append(now - last)
		last = now
		var phase := int((now - start) / 1000000.0) % (20 if mixed else 10)
		if mixed and phase != leg:
			leg = phase
			# Reposition Lena only. AI, capture and recovery run normally.
			if phase in [0, 12]:
				player.position = Vector3(-6.4, 2, -31)
				current_scene.lamp.switch(false)
				current_scene.scanner.active = false
			if phase == 4:
				player.position = Vector3(0, 2, -24)
				current_scene.lamp.switch(true)
				current_scene.scanner.toggle(current_scene.battery)
			if phase == 15:
				player.position = Vector3(0, 2, -32)
				current_scene.lamp.switch(true)
				current_scene.scanner.active = true
		elif not mixed and phase != leg:
			leg = phase
			if phase == 0:
				returns += 1
				if returns % 10 == 0 or player.mode == Player.State.Mode.SWIMMING:
					print("lap ", returns, " position ", player.position, " battery ", current_scene.battery.charge, " oxygen ", current_scene.oxygen.remaining)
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
	metrics.report()
	print("active_frames ", active_frames)
	samples.sort()
	var n := samples.size()
	print("frames=%d fps=%.3f p95=%.3f ms p99=%.3f ms transitions=%d" % [
		n, n * 1e6 / (last - start), samples[ceili(n * 0.95) - 1] / 1000.0,
		samples[ceili(n * 0.99) - 1] / 1000.0, changes])
	print("mean=%.3f ms" % ((last - start) / (1000.0 * n)))
	if ai:
		print("states=%d suspicions=%d chases=%d captures=%d respawns=%d stalls=%d rays=%d" % [
			ai.fsm.changes, ai.fsm.detections, ai.fsm.chases, ai.fsm.captures,
			current_scene.checkpoint.respawns, ai.nav.stalls, ai.sense.rays])
		ai.voice.stop()
		ai.voice.stream = null
	else:
		print("L01 AI absent, respawns=", current_scene.checkpoint.respawns)
	current_scene.get_node("Audio").stop_all()
	await create_timer(0.2).timeout
	var passed := ai.fsm.captures > 0 if mixed else changes >= seconds / 6.0
	if continuous:
		passed = ai.fsm.chases > 0 and ai.fsm.captures == 0 and active_frames > n * 0.99
	quit(0 if passed else 1)
