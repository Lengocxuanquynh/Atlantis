extends SceneTree

const Main = preload("res://scripts/core/main.gd")
var game: Main
var failed := false
var metrics := preload("metrics.gd").new()


func _initialize() -> void:
	Engine.set_meta("atlantis_test", true)
	Engine.set_meta("test_menu", true)
	Engine.set_meta("save_suite", "persistence-" + OS.get_environment("ATLANTIS_TEST_RUN").validate_filename())
	run.call_deferred()


func check(valid: bool, name: String) -> void:
	if not valid:
		printerr("FAIL ", name)
		failed = true


func corrupt(path: String, text: String) -> void:
	assert(path.begins_with("user://tests/"))
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func frames(n: int) -> void:
	for i in n:
		await process_frame



func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	game = current_scene
	process_frame.connect(metrics.sample)
	await frames(10)
	var files := game.saves
	check(game.menu.home and paused and not game.area, "home")
	if "--restart" in OS.get_cmdline_user_args():
		var start := Time.get_ticks_usec()
		var slot := files.latest()
		check(slot >= 0, "continue")
		if slot >= 0:
			await game.command("load", slot)
			print("continue_ms=", (Time.get_ticks_usec() - start) / 1000.0)
			check(game.state.level == "L02" and game.checkpoint.id == &"archive", "direct outer ring")
			check(game.puzzle.solved and game.language.score.percentage(8) == 12.5 and game.battery.journey, "restart data")
			check(game.state.flags.trust_kaito == 71 and game.state.interactions.has("inscription"), "flags")
			check(game.sentinel != null and game.sentinel.grace > 0, "safe AI")
	else:
		check(files.latest() == -1 and files.read(1).is_empty(), "missing")
		await game.command("start")
		await frames(10)
		check(game.safe() and not files.read(0).is_empty(), "new game autosave")
		var count := files.writes
		await frames(10)
		check(files.writes == count, "no duplicate")
		game.menu.draw_page("pause")
		game.command("save")
		game.command("write", 1)
		check(not files.read(1).is_empty(), "pause save")
		game.command("return")
		check(game.menu.page == "return_confirm", "return confirmation")
		game.command("home")
		game.command("new")
		check(game.menu.page == "new_confirm", "new confirmation")
		game.command("back")
		await game.command("load", 1)
		await frames(6)
		var elapsed := 0
		for slot in range(1, 4):
			game.battery.charge = 20.0 * slot
			var start := Time.get_ticks_usec()
			check(files.write(slot), "manual")
			elapsed += Time.get_ticks_usec() - start
		for slot in range(1, 4):
			check(files.read(slot).get("battery") == 20.0 * slot, "separate slots")
		print("three_writes_avg_ms=", elapsed / 3000.0)
		var file := files.path(2)
		var before := FileAccess.get_file_as_string(file)
		var tmp := file + ".tmp"
		check(DirAccess.make_dir_absolute(tmp) == OK, "block temp path")
		check(not files.write(2) and FileAccess.get_file_as_string(file) == before, "write failure preserved")
		DirAccess.remove_absolute(tmp)
		var data := game.state.snapshot()
		data.schema_version = 99
		corrupt(file, JSON.stringify(data))
		check(files.read(2).is_empty() and not files.write(2) and files.message.contains("Phiên bản"), "newer schema")
		data.schema_version = 1
		data.checkpoint_id = "absent"
		corrupt(file, JSON.stringify(data))
		check(files.read(2).get("checkpoint_id") == "thalassa" and files.message.contains("checkpoint"), "fallback")
		for pair: Array in [["level_id","L07"], ["level_id","bad"], ["oxygen",181], ["battery",-3], ["battery","empty"], ["confirmed_glyphs",["fake"]]]:
			var bad := game.state.snapshot()
			bad[pair[0]] = pair[1]
			corrupt(file, JSON.stringify(bad))
			check(files.read(2).is_empty(), "bad " + pair[0])
		data.erase("oxygen")
		corrupt(file, JSON.stringify(data))
		check(files.read(2).is_empty(), "missing field")
		check(files.write(3), "backup creation")
		corrupt(files.path(3), "{corrupt")
		check(files.read(3).get("battery") == 60 and files.message.contains("dự phòng"), "backup recovery")
		corrupt(files.path(3), "{}")
		check(files.read(3).get("battery") == 60, "missing schema backup")
		game.language.record("ray", "port")
		game.language.record("ray", "starboard")
		game.language.propose("ray", "ÁNH SÁNG")
		game.language.confirm("ray")
		game.state.interactions["inscription"] = true
		game.state.flags.trust_kaito = 71
		game.toggle_journey()
		game.puzzle.solved = true
		game.on_puzzle(true)
		await frames(8)
		check(files.read(0).gate_states.outer_gate, "puzzle auto")
		check(await game.travel("L02"), "outer")
		await frames(10)
		check(files.read(0).level_id == "L02", "travel auto")
		var start := Time.get_ticks_usec()
		check(files.write(1), "final save")
		print("save_ms=", (Time.get_ticks_usec() - start) / 1000.0, " bytes=", FileAccess.get_file_as_bytes(files.path(1)).size())
		start = Time.get_ticks_usec()
		var loaded := files.read(1)
		print("parse_ms=", (Time.get_ticks_usec() - start) / 1000.0)
		check(loaded.glyph_hypotheses.ray == "ÁNH SÁNG", "language")
	await frames(10)
	process_frame.disconnect(metrics.sample)
	metrics.report()
	game.get_node("Audio").stop_all()
	await frames(6)
	if not failed:
		print("SAVE_OK")
	quit(int(failed))
