extends SceneTree


func _initialize() -> void:
	Engine.set_meta("atlantis_test", true)
	run.call_deferred()


func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	var game := current_scene
	var player: CharacterBody3D = game.player
	for mode: String in ["charged", "empty", "empty_no_drain"]:
		game.battery.charge = 100 if mode == "charged" else 0
		player.can_boost = mode == "charged"
		game.oxygen.remaining = 180
		game.oxygen.capacity = 180
		player.position = Vector3(0, 0.91, 7)
		player.velocity = Vector3.ZERO
		var rng := RandomNumberGenerator.new()
		rng.seed = 42
		var previous := 0
		var changes := 0
		var wet := false
		var respawns: int = game.checkpoint.respawns
		var missed := 0
		for lap in 60:
			if mode == "charged":
				game.battery.charge = 100
			for second in 10:
				Input.action_press("forward" if second < 5 else "back")
				if second in [2, 6, 7]:
					Input.action_press({2:"rise", 6:"sprint", 7:"dive"}[second])
				var jitter := rng.randi_range(0, 2) * 2
				var duration := 60 + jitter - previous
				previous = jitter
				for i in duration:
					await physics_frame
					if mode == "empty_no_drain":
						game.oxygen.remaining = 180
					if wet != game.submerged:
						wet = game.submerged
						changes += 1
				for action: String in ["forward", "back", "rise", "dive", "sprint"]:
					Input.action_release(action)
			if wet:
				missed += 1
		print(mode, " changes=", changes, " wet_ends=", missed, " respawns=", game.checkpoint.respawns-respawns)
	game.get_node("Audio").stop_all()
	OS.delay_msec(250)
	quit()
