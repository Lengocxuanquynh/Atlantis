extends Node3D

const CheckpointManager = preload("res://scripts/core/checkpoint_manager.gd")
const PlayerHud = preload("res://ui/player_hud.gd")
const FlashlightController = preload("res://scripts/gameplay/flashlight_controller.gd")
const BatterySystem = preload("res://scripts/gameplay/battery_system.gd")
const OxygenSystem = preload("res://scripts/gameplay/oxygen_system.gd")
const PlayerController = preload("res://scripts/gameplay/player_controller.gd")
@onready var player := $Lena as PlayerController
@onready var oxygen := $Oxygen as OxygenSystem
@onready var battery := $Battery as BatterySystem
@onready var lamp := $Lena/Camera3D/Lamp as FlashlightController
@onready var hud := $HUD/PlayerHUD as PlayerHud
@onready var checkpoint := $Checkpoint as CheckpointManager
const Interaction = preload("../language/interaction_controller.gd")
const Target = preload("../language/interactable.gd")
const State = preload("game_state.gd")
const Save = preload("save_manager.gd")
const Gate = preload("../language/gate_controller.gd")
const registry = State.Registry.LEVELS
var state := State.new()
var language := state.language
var puzzle := state.puzzle
var saves: Save
var menu := preload("../../ui/game_menu.gd").new()
var loader := preload("scene_loader.gd").new()
var area: Node3D
var gate: Gate
var testing := Engine.has_meta("atlantis_test")
var settling := 0
var common_materials: Dictionary[Color, Material] = {}
var sentinel_tones: Array[AudioStreamWAV] = []
var scanner := preload("../language/resonance_scanner.gd").new()
var journal := preload("../../ui/language_journal.gd").new()
var ray := Interaction.new()
const Sentinel = preload("../ai/sentinel_controller.gd")
var sentinel: Sentinel
var alert := preload("../../ui/detection_hud.gd").new()
var submerged := false
var elapsed := 0.0


func _ready() -> void:
	state.bind(oxygen, battery, checkpoint)
	var developer := "--dev" in OS.get_cmdline_user_args()
	var directory := "user://developer/" if developer else "user://saves/"
	if testing:
		directory = "user://tests/" + str(Engine.get_meta("save_suite", OS.get_process_id())) + "/"
	saves = Save.new(state, directory)
	add_child(loader)
	$HUD.add_child(alert)
	player.camera.add_child(ray)
	ray.focused.connect(focus)
	ray.activated.connect(interact)
	journal.language = language
	journal.puzzle = puzzle
	$HUD.add_child(journal)
	language.discovered.connect(discovered)
	puzzle.evaluated.connect(on_puzzle)
	puzzle.evaluated.connect($Audio.resonate)
	player.state_changed.connect(change_mode)
	oxygen.warning.connect($Audio.warning)
	oxygen.depleted.connect(checkpoint.recover.bind(player, hud.fade, oxygen))
	lamp.switched.connect($Audio.switched)
	battery.empty.connect(disable_devices)
	$LevelRoot/Pocket.arrived.connect(arrive)
	$LevelRoot/Dock.arrived.connect(arrive)
	menu.game = self
	add_child(menu)
	menu.command.connect(command)
	loader.progress.connect(func(value: float) -> void: menu.info.text = "Đang tải   %d%%" % int(value * 100))
	if (testing and not Engine.has_meta("test_menu")) or developer:
		mount(load(registry.L01.path).instantiate())
		menu.resume()
	else:
		menu.draw_page("home")
	refresh()


func arrive(id: StringName, point: Vector3) -> void:
	if not checkpoint.returning and not loader.busy and not settling and area:
		saves.pending = true
		checkpoint.record(id, point)
		hud.notify("Khoang khí   /   Checkpoint   •   " + str(id).to_upper())


func change_mode(mode: int) -> void:
	submerged = mode == player.State.Mode.SWIMMING
	$LevelRoot/WorldEnvironment.submerge(submerged)
	$Audio.submerge(submerged)


func disable_devices() -> void:
	scanner.active = false
	scanner.progress = 0
	lamp.switch(false)
	player.can_boost = false
	player.sprinting = false


func toggle_journey() -> void:
	battery.journey = not battery.journey
	player.can_boost = battery.available()
	if not player.can_boost:
		disable_devices()
	hud.notify("Hành trình   •   " + ("BẬT" if battery.journey else "TẮT"))
	refresh()


func _physics_process(delta: float) -> void:
	if checkpoint.returning:
		scanner.progress = 0
		return
	if not area or loader.busy:
		return
	if settling > 0:
		settling -= 1
		if settling == 0:
			var wet := int($LevelRoot/Water.overlaps_body(player))
			var dry := int($LevelRoot/Pocket.overlaps_body(player)) + int($LevelRoot/Dock.overlaps_body(player))
			player.change_water_count(wet - player.water_count, dry - player.air_count)
		return
	state.seconds += delta
	if sentinel:
		sentinel.grace = maxf(0, sentinel.grace - delta)
		var inside := player.position.z < sentinel.config.entry
		if inside != sentinel.active:
			sentinel.activate(inside)
	if saves.pending and can_write():
		if not saves.flush_auto():
			hud.notify(saves.message)
	if puzzle.solved:
		if (gate and player.position.z < -17.15) or (sentinel and player.position.z > -15.7):
			travel("L02" if gate else "L01")
			return
	scanner.step(delta, language, battery)
	oxygen.update(delta, submerged, battery.journey)
	var rate := battery.light_cost if lamp.visible else 0.0
	if player.sprinting:
		rate += battery.boost_cost
	battery.consume(rate * delta)
	elapsed += delta
	if elapsed >= (0.08 if scanner.active else 0.2):
		refresh()


func refresh() -> void:
	elapsed = 0
	show_target()
	hud.refresh(oxygen.remaining / oxygen.capacity, battery.charge / battery.capacity,
		lamp.visible, battery.journey, oxygen.level)


func _unhandled_input(event: InputEvent) -> void:
	if checkpoint.returning:
		return
	if event.is_action_pressed("toggle_signal"):
		if gate:
			var beacon := area.get_node("Signal") as MeshInstance3D
			beacon.visible = not beacon.visible
			state.interactions["beacon_hidden"] = not beacon.visible
	elif event.is_action_pressed("light") and battery.available():
		lamp.switch(not lamp.visible)
		refresh()
	elif event.is_action_pressed("scanner"):
		scanner.toggle(battery)
		if not battery.available():
			hud.notify("Pin cạn   /   Trở về trạm sạc")
		show_target()


func focus(item: Target) -> void:
	scanner.focus(item)
	show_target()


func show_target() -> void:
	var item := scanner.target
	hud.lens.visible = scanner.active
	hud.scan.text = "[   CỘNG HƯỞNG   ]" if scanner.active else ""
	hud.prompt.text = item.prompt if item else ""
	if item and item.kind == "glyph":
		if language.known(item.id, item.context):
			hud.prompt.text = "Đã ghi nhận   /   Tab   Nhật ký"
		elif scanner.active:
			hud.prompt.text = "Giữ tâm ngắm   •   %d%%" % int(scanner.progress / scanner.SECONDS * 100)
		else:
			hud.prompt.text = "Q   /   Quét   •   " + item.prompt


func discovered(id: String) -> void:
	journal.selected = id
	hud.notify("Đã lưu ngữ cảnh   •   %d/2" % language.evidence[id].size())
	$Audio.chime(true)
	show_target()


func interact(item: Target) -> void:
	if checkpoint.returning:
		return
	state.interactions[item.id] = true
	match item.kind:
		"charge":
			battery.charge = battery.capacity
			player.can_boost = true
			hud.notify("Đã sạc đầy pin")
			refresh()
		"gate", "record":
			journal.open("record")
		"panel":
			journal.open("panel")
		"glyph":
			if language.known(item.id, item.context):
				journal.selected = item.id
				journal.open("journal")


func capture() -> void:
	if checkpoint.returning or battery.journey:
		return
	hud.notify("Sentinel   /   Đưa về khoang khí")
	checkpoint.recover(player, hud.fade, oxygen)


func on_puzzle(success: bool) -> void:
	if gate:
		gate.feedback(success)
	if success:
		saves.pending = true


func mount(node: Node3D) -> void:
	area = node
	area.set("materials", common_materials)
	$LevelRoot.add_child(area)
	if state.level == "L01":
		gate = Gate.new()
		area.add_child(gate)
		gate.build(language)
		if puzzle.solved:
			gate.opened = true
			gate.door.position.y = 12.5
			gate.trim.albedo_color = Color("ffdb83")
		area.get_node("Signal").visible = not state.interactions.get("beacon_hidden", false)
	else:
		sentinel = area.get_node("Sentinel")
		sentinel.player = player
		sentinel.lamp = lamp
		sentinel.scanner = scanner
		sentinel.battery = battery
		if sentinel_tones.is_empty():
			for hz: int in [250, 510, 620, 830, 160, 330]:
				sentinel_tones.append($Audio.sound(hz, 0.32))
		sentinel.tones = sentinel_tones
		sentinel.risk.connect(alert.refresh)
		sentinel.captured.connect(capture)
		checkpoint.recovery.connect(sentinel.recovery)
		sentinel.grace = sentinel.config.protection


func unload() -> void:
	if sentinel:
		sentinel.voice.stop()
		sentinel.voice.stream = null
		checkpoint.recovery.disconnect(sentinel.recovery)
	alert.hide()
	scanner.active = false
	ray.current = null
	focus(null)
	hud.timeout.stop()
	hud.notice.hide()
	$Audio.click.stop()
	$Audio.alarm.stop()
	sentinel = null
	gate = null
	if area:
		area.free()
		area = null


func can_write() -> bool:
	return area != null and not loader.busy and not checkpoint.returning and oxygen.remaining > 0 and (
		not sentinel or (not sentinel.active and sentinel.sense.meter == 0))


func safe() -> bool:
	return can_write() and player.air_count > 0 and not submerged and not settling


func travel(id: String) -> bool:
	if loader.busy or checkpoint.returning or not area or not registry[state.level].exits.has(id):
		return false
	if not puzzle.solved or (sentinel and sentinel.active) or oxygen.remaining <= 0:
		return false
	var data := state.snapshot()
	data.level_id = id
	data.checkpoint_id = registry[state.level].exits[id]
	return await change(data, true)


func change(data: Dictionary, crossing: bool = false, note: String = "") -> bool:
	if loader.busy or checkpoint.returning or journal.visible or not state.valid(data):
		return false
	loader.busy = true
	menu.loading = true
	var previous := menu.page if menu.visible else ""
	menu.draw_page("loading", "Đang cân bằng áp suất…")
	menu.panel.color = Color("021625")
	$Audio.submerge(false)
	await get_tree().process_frame
	var next := await loader.fetch(data.level_id)
	menu.loading = false
	menu.panel.color = Color("021625fa")
	if not next:
		loader.busy = false
		$Audio.submerge(submerged)
		if previous.is_empty():
			player.position = checkpoint.spawn
			player.velocity = Vector3.ZERO
			menu.resume()
			hud.notify(loader.error)
		else:
			menu.draw_page(previous, loader.error)
		return false
	unload()
	state.restore(data)
	if not crossing:
		journal.selected = ""
		journal.hints.level = 0
		lamp.switch(false)
		saves.last_auto = ""
	mount(next)
	player.velocity = Vector3.ZERO
	player.sprinting = false
	player.can_boost = battery.available()
	player.position = checkpoint.spawn
	var yaw := PI if state.level == "L01" and checkpoint.id == &"archive" else 0.0
	player.rotation.y = yaw
	player.camera.rotation.x = 0
	player.camera.target = Vector2(yaw, 0)
	player.change_water_count(-player.water_count, -player.air_count)
	# Persistent volumes can remain overlapped across a same-checkpoint load.
	if checkpoint.id == &"archive":
		player.change_water_count(int($LevelRoot/Water.overlaps_body(player)), int($LevelRoot/Pocket.overlaps_body(player)))
	else:
		player.change_water_count(0, int($LevelRoot/Dock.overlaps_body(player)))
	change_mode(PlayerController.State.Mode.WALKING)
	settling = 3
	saves.pending = crossing
	loader.busy = false
	menu.resume()
	refresh()
	hud.notify(note if not note.is_empty() else registry[state.level].name)
	return true


func command(action: String, slot: int = -1) -> void:
	if loader.busy or checkpoint.returning:
		return
	match action:
		"exit":
			$Audio.stop_all()
			get_tree().quit()
		"resume":
			menu.resume()
		"journey":
			toggle_journey()
			menu.draw_page("pause")
		"slots", "save", "settings":
			menu.draw_page(action)
		"back":
			menu.draw_page("home" if menu.home else "pause")
		"sensitivity":
			player.camera.sensitivity = 0.06 if player.camera.sensitivity >= 0.23 else player.camera.sensitivity + 0.03
			menu.draw_page("settings")
		"fov":
			player.camera.fov = 65 if player.camera.fov >= 95 else player.camera.fov + 5
			menu.draw_page("settings")
		"return":
			menu.draw_page("return_confirm", "Tiến trình chưa lưu sẽ mất. Về menu chính?")
		"home":
			unload()
			saves.pending = false
			$Audio.submerge(false)
			menu.draw_page("home")
		"new":
			if saves.exists():
				menu.draw_page("new_confirm", "Thay bản tự động bằng hành trình mới? Ba ô thủ công được giữ lại.")
			else:
				command("start")
		"start":
			if await change(state.fresh()):
				saves.pending = true
		"write":
			if slot > 0 and safe() and saves.write(slot):
				var result := saves.message
				if not saves.flush_auto():
					result += " • Tự động: " + saves.message
				menu.draw_page("pause", result)
			else:
				menu.info.text = saves.message if safe() else "Cần ở khoang an toàn"
		"load":
			var data := saves.read(slot)
			if data.is_empty():
				menu.info.text = saves.message
			else:
				await change(data, false, saves.message)
