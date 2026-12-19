extends SceneTree

const Main = preload("res://scripts/core/main.gd")
class MissingLoader extends "res://scripts/core/scene_loader.gd":
	func fetch(_id: String) -> Node3D:
		return await super.fetch("missing")

var game: Main
var failed := false
var metrics := preload("metrics.gd").new()
var elapsed := 0.0
var loading := 0.0


func _initialize() -> void:
	Engine.set_meta("atlantis_test", true)
	run.call_deferred()


func check(ok: bool, label: String) -> void:
	if not ok:
		failed = true
		printerr("FAIL ", label)


func frames(n: int) -> void:
	for i in n:
		await process_frame


func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	game = current_scene
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await frames(60)
	var player := game.player
	var hud := game.hud
	var audio := game.get_node("Audio")
	check(not await game.travel("L02"), "locked")
	check(not await game.travel("L07"), "unavailable")
	var original := game.area
	check(await game.loader.fetch("missing") == null and game.area == original and not paused, "missing")
	game.puzzle.solved = true
	game.on_puzzle(true)
	game.state.interactions["beacon_hidden"] = true
	game.language.record("seal","port")
	game.language.propose("seal","GIỮ")
	await frames(55)
	var working := game.loader
	game.loader = MissingLoader.new()
	game.add_child(game.loader)
	check(not await game.travel("L02") and game.area == original and not paused and not game.menu.visible, "rollback")
	game.loader.free()
	game.loader = working
	await frames(10)
	process_frame.connect(metrics.sample)
	print("STREAM_START")
	for i in 30:
		var id := "L02" if i % 2 == 0 else "L01"
		var old := weakref(game.area) as WeakRef
		var old_path: String = game.registry[game.state.level].path
		var old_ai: WeakRef = weakref(game.sentinel) if game.sentinel else null
		game.oxygen.remaining = 110
		var charge: float = game.battery.charge
		var start := Time.get_ticks_usec()
		game.travel(id)
		check(game.loader.busy and paused and not await game.travel(id), "duplicate")
		for frame in 400:
			if not game.loader.busy:
				break
			await process_frame
		var total := (Time.get_ticks_usec() - start) / 1000.0
		elapsed += total
		loading += game.loader.load_ms
		check(not game.loader.busy and not paused and game.state.level == id, "destination")
		check(is_equal_approx(game.oxygen.remaining, 110) and is_equal_approx(game.battery.charge, charge), "frozen")
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		await frames(12)
		check(not old.get_ref() and (not old_ai or not old_ai.get_ref()), "old nodes")
		check(not ResourceLoader.has_cached(old_path), "old packed scene")
		check(game.player == player and game.hud == hud and game.get_node("Audio") == audio, "persistent")
		check(game.find_children("*", "Camera3D", true, false).size() == 1, "single camera")
		check(game.find_children("Lena", "", true, false).size() == 1 and game.find_children("HUD", "", true, false).size() == 1 and game.find_children("Audio", "", true, false).size() == 1, "no duplicates")
		check(game.puzzle.solved and game.checkpoint.id == &"archive" and game.safe(), "checkpoint")
		check(game.language.guesses.get("seal") == "GIỮ" and game.language.known("seal","port"), "knowledge")
		if game.gate:
			check(game.gate.opened and not game.area.get_node("Signal").visible and not game.sentinel, "gate and interaction")
		else:
			check(game.sentinel != null and not game.sentinel.active and not game.gate, "AI safe")
		print("C ", i+1, " ", id, " load_ms=%.2f total_ms=%.2f nodes=%d objects=%d resources=%d orphans=%d" % [game.loader.load_ms,total,Performance.get_monitor(Performance.OBJECT_NODE_COUNT),Performance.get_monitor(Performance.OBJECT_COUNT),Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])
	print("STREAM_END avg_load_ms=%.3f avg_total_ms=%.3f" % [loading/30, elapsed/30])
	process_frame.disconnect(metrics.sample)
	metrics.report()
	await frames(60)
	# Full input crossing in both directions, including the short ARCHIVE buffer.
	player.position = Vector3(0, 1.2, -16.5)
	player.camera.target = Vector2.ZERO
	player.rotation.y = 0
	# In L01 forward points toward decreasing Z.
	Input.action_press("forward")
	await frames(12)
	Input.action_release("forward")
	await frames(12)
	check(game.state.level == "L02" and not game.loader.busy, "forward portal")
	player.position = Vector3(0, 1.2, -16.5)
	player.velocity = Vector3.ZERO
	Input.action_press("back")
	await frames(12)
	Input.action_release("back")
	await frames(12)
	check(game.state.level == "L01" and game.gate != null and game.gate.opened, "reverse portal")
	audio.stop_all()
	await frames(6)
	if not failed:
		print("STREAM_OK")
	quit(int(failed))
