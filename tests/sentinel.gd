extends SceneTree

const Main = preload("res://scripts/core/main.gd")
const AI = preload("res://scripts/ai/sentinel_controller.gd")
const S = AI.State
var game: Main
var ai: AI
var failures: Array[String] = []
var history: Array[int] = []


func _initialize() -> void:
	Engine.set_meta("atlantis_test", true)
	run.call_deferred()


func check(ok: bool, label: String) -> void:
	if not ok:
		printerr("FAIL ", label)
		failures.append(label)


func ticks(count: int) -> void:
	for i in count:
		await physics_frame


func until(state: int, limit: int) -> bool:
	for i in limit:
		if ai.fsm.state == state:
			return true
		await physics_frame
	return ai.fsm.state == state


func place(point: Vector3) -> void:
	game.player.position = point
	game.player.velocity = Vector3.ZERO


func probe(point: Vector3, speed: float = 0, lamp: bool = false, scan: bool = false, journey: bool = false) -> float:
	ai.sense.meter = 0
	ai.profile.update(speed, lamp, scan, false, journey, ai.config)
	ai.sense.sample(ai, Vector3.FORWARD, point, ai.profile, ai.config, 0.15, true)
	return ai.sense.meter


func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	game = current_scene
	# Exercise the physical gate in L01 before loading the live patrol actor.
	ai = load("res://scenes/actors/sentinel.tscn").instantiate()
	game.area.add_child(ai)
	ai.position = Vector3(0, 2, -15)
	for i in 60:
		await physics_frame
		ai.velocity = Vector3.BACK * 4
		ai.move_and_slide()
	check(ai.position.z < -14.45, "closed gate")
	ai.free()
	game.puzzle.solved = true
	game.gate.feedback(true)
	check(await game.travel("L02"), "stream patrol hall")
	ai = game.sentinel
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ai.fsm.changed.connect(func(state: int) -> void: history.append(state))
	await ticks(5)
	check(ai.fsm.state == S.DORMANT and not ai.is_physics_processing() and not game.alert.visible, "dormant")
	ai.position = Vector3(0, 2, -23)
	var point := Vector3(0, 2, -28)
	var base := probe(point)
	check(base > 0 and ai.sense.seen, "range")
	check(probe(point, 0, true) > base, "light")
	check(probe(point, 6) > base and ai.sense.heard, "sprint")
	check(probe(point, 1.3) < probe(point, 3), "slow")
	check(probe(point, 0, false, false, true) < base, "journey detection")
	check(probe(Vector3(0, 2, -40)) == 0, "far")
	check(probe(Vector3(0, 2, -20)) == 0, "behind")
	ai.position = Vector3(-2, 2, -26)
	var hidden := Vector3(-2, 2, -32)
	check(probe(hidden, 0, true) == 0, "stone blocks lamp")
	check(probe(hidden, 0, false, true) > 0 and not ai.sense.seen and ai.sense.heard, "scanner behind pillar")
	var memory := ai.sense.last_seen
	for i in 25:
		ai.sense.sample(ai, Vector3.FORWARD, hidden, ai.profile, ai.config, 0.15, true)
	check(ai.sense.meter < ai.config.confirmed and ai.sense.last_seen == memory, "hearing alone")
	ai.position = Vector3(-2, 2, -26)
	for i in 420:
		await physics_frame
		ai.nav.steer(ai, hidden, 4, 1.0 / 60, ai.config)
		if ai.position.distance_to(hidden) < 0.3:
			break
	check(ai.position.distance_to(hidden) < 0.3 and ai.nav.stalls == 1, "avoidance")
	ai.position = Vector3(0, 2, -26)
	ai.sense.meter = 0
	ai.facing = Vector3.BACK
	game.language.record("ray", "port")
	game.language.record("ray", "starboard")
	game.language.propose("ray", "ÁNH SÁNG")
	game.language.confirm("ray")
	game.language.record("seal", "port")
	game.language.propose("seal", "GIỮ")
	place(Vector3(0, 1, -16.5))
	await ticks(110)
	# Wait out entry protection before testing detection.
	await ticks(210)
	place(Vector3(0, 2, -21))
	game.lamp.switch(true)
	check(await until(S.PATROL, 10), "patrol")
	check(await until(S.CHASE, 230), "chase")
	check(history.has(S.SUSPICIOUS) and history.has(S.INVESTIGATE), "stages")
	check(game.alert.visible, "warning")
	game.journal.open("journal")
	var location := ai.position
	var level := ai.sense.meter
	await ticks(15)
	check(ai.position == location and ai.sense.meter == level, "journal freeze")
	game.journal.close()
	if DisplayServer.get_name() != "headless":
		for size: Vector2i in [Vector2i(960, 540), Vector2i(1024, 768), Vector2i(1280, 720)]:
			root.size = size
			await ticks(4)
			for item: Control in [game.alert.title, game.alert.meter]:
				var box := root.get_final_transform() * item.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, item.size)
				check(item.is_visible_in_tree() and box.has_area() and Rect2(Vector2.ZERO, Vector2(size)).encloses(box), "HUD " + str(size))
	var last := ai.sense.last_seen
	game.lamp.switch(false)
	place(Vector3(-6, 2, -34))
	check(await until(S.INVESTIGATE, 110), "lose")
	check(ai.sense.cue == last and ai.sense.last_seen == last, "last sight")
	check(await until(S.RETURN, 420), "return")
	check(await until(S.PATROL, 600), "resume patrol")
	ai.position = Vector3(0, 2, -26)
	ai.facing = Vector3.BACK
	game.lamp.switch(true)
	game.toggle_journey()
	place(Vector3(0, 2, -21))
	check(await until(S.CHASE, 400), "journey chase")
	await ticks(4)
	check(ai.velocity.length() <= 2.21, "journey speed")
	await ticks(200)
	check(ai.fsm.captures == 0 and game.checkpoint.respawns == 0, "journey safe")
	game.toggle_journey()
	check(await until(S.CAPTURE, 90), "capture")
	check(not game.player.is_physics_processing(), "lock")
	await ticks(65)
	check(game.checkpoint.respawns == 1 and game.player.position.distance_to(game.checkpoint.spawn) < 0.2, "spawn")
	check(ai.grace > 0 and ai.sense.meter == 0 and game.oxygen.remaining == 180, "protected")
	check(game.language.score.confirmed.has("ray") and game.language.evidence.ray.size() == 2 and game.language.guesses.seal == "GIỮ" and game.puzzle.solved and game.state.level == "L02", "knowledge")
	place(Vector3(0, 2, -21))
	await ticks(130)
	check(game.checkpoint.respawns == 1 and ai.sense.meter == 0, "no repeat")
	game.lamp.switch(false)
	place(Vector3(-6.4, 2, -21))
	game.player.rotation.y = 0
	game.player.camera.target = Vector2.ZERO
	Input.action_press("forward")
	Input.action_press("quiet")
	await ticks(1060)
	Input.action_release("forward")
	Input.action_release("quiet")
	check(game.player.position.z < -43 and game.checkpoint.respawns == 1, "quiet route")
	print("states ", history, " stalls ", ai.nav.stalls)
	game.get_node("Audio").stop_all()
	ai.voice.stop()
	ai.voice.stream = null
	# Give the audio mixer wall time even under --fixed-fps.
	OS.delay_msec(300)
	await ticks(10)
	if failures.is_empty():
		print("SENTINEL_OK")
	quit(0 if failures.is_empty() else 1)
