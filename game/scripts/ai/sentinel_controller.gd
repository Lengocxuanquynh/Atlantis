extends CharacterBody3D

const Config = preload("sentinel_config.gd")
const Machine = preload("sentinel_state_machine.gd")
const State = Machine.State
const COLORS := [Color("224957"), Color("52f6db"), Color("ffe16b"), Color("ff963d"),
	Color("ff4146"), Color("ffdaba"), Color("52f6db")]
signal risk(state: int, value: float, color: Color)
signal captured
@export var config: Config = Config.new()
@onready var shell: Node3D = $Shell
@onready var voice: AudioStreamPlayer = $Voice
var fsm := Machine.new()
var sense := preload("sentinel_detection.gd").new()
var nav := preload("sentinel_navigation.gd").new()
var profile := preload("../gameplay/stealth_system.gd").new()
var player: CharacterBody3D
var lamp: SpotLight3D
var scanner: RefCounted
var battery: Node
var facing := Vector3.BACK
var glow := StandardMaterial3D.new()
var halo := MeshInstance3D.new()
var elapsed := 0.0
var clock := 0.0
var grace := 0.0
var active := false
var recovering := false
var tones: Array[AudioStreamWAV] = []


func _ready() -> void:
	position = config.route[0]
	fsm.changed.connect(transition)
	build_shell()
	shell.rotation.y = PI
	set_physics_process(false)


func activate(value: bool) -> void:
	active = value
	if active and fsm.state == State.DORMANT:
		set_physics_process(true)
		fsm.enter(State.PATROL)
	elif not active and fsm.state not in [State.DORMANT, State.CAPTURE]:
		fsm.enter(State.RETURN)


func recovery(start: bool) -> void:
	recovering = start
	sense.meter = 0
	sense.seen = false
	sense.heard = false
	if not start:
		grace = config.protection
		if fsm.state != State.DORMANT:
			fsm.enter(State.RETURN)


func transition(state: int) -> void:
	glow.albedo_color = COLORS[state]
	if state == State.RETURN:
		nav.nearest(position, config)
		nav.climbing = false
	if state == State.DORMANT:
		sense.meter = 0
		set_physics_process(false)
	elif not tones.is_empty():
		voice.stream = tones[state - 1]
		voice.play()
	risk.emit(state, sense.meter, glow.albedo_color)
	if state == State.CAPTURE:
		captured.emit()


func _physics_process(dt: float) -> void:
	clock += dt
	grace = maxf(0, grace - dt)
	shell.position.y = 0.065 * sin(clock * 2.0)
	halo.rotation.y = clock * 0.65
	if recovering:
		return
	elapsed += dt
	if elapsed >= config.interval:
		observe(elapsed)
		elapsed = 0
	if fsm.state in [State.DORMANT, State.CAPTURE]:
		return
	var goal := config.route[nav.waypoint]
	var speed := config.patrol
	match fsm.state:
		State.SUSPICIOUS:
			turn(sense.cue - position, dt)
			return
		State.INVESTIGATE:
			goal = sense.cue
			speed = config.investigate
			if position.distance_squared_to(goal) < 0.36:
				facing = facing.rotated(Vector3.UP, dt * 1.8).normalized()
				shell.look_at(position + facing, Vector3.RIGHT if absf(facing.y) > 0.99 else Vector3.UP)
				return
		State.CHASE:
			goal = sense.last_seen
			speed = config.chase * (config.journey_speed if profile.journey else 1.0)
		State.PATROL, State.RETURN:
			if position.distance_squared_to(goal) < 0.16:
				if fsm.state == State.RETURN:
					fsm.enter(State.PATROL if active else State.DORMANT)
					return
				nav.hold += dt
				if nav.hold > 0.65:
					nav.hold = 0
					nav.waypoint = (nav.waypoint + 1) % config.route.size()
				return
	nav.steer(self, goal, speed, dt, config)
	turn(velocity, dt)


func turn(direction: Vector3, dt: float) -> void:
	if direction.length_squared() < 0.001:
		return
	var desired := direction.normalized()
	if facing.dot(desired) < -0.99:
		facing = facing.rotated(Vector3.RIGHT if absf(facing.y) > 0.99 else Vector3.UP, dt * 4).normalized()
	else:
		facing = facing.lerp(desired, minf(dt * 6, 1)).normalized()
	shell.look_at(position + facing, Vector3.RIGHT if absf(facing.y) > 0.99 else Vector3.UP)


func observe(dt: float) -> void:
	var point := player.global_position
	profile.update(player.velocity.length(), lamp.visible, scanner.active, point.x < -4.5, battery.journey, config)
	sense.sample(self, facing, point, profile, config, dt, active and point.z < config.entry and grace <= 0)
	fsm.tick(sense, config, dt, profile.journey)
	risk.emit(fsm.state, sense.meter, glow.albedo_color)


func part(mesh: Mesh, material: Material, center: Vector3) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.material_override = material
	piece.position = center
	shell.add_child(piece)
	return piece


func build_shell() -> void:
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = COLORS[0]
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color("b69661")
	bronze.metallic = 0.42
	var rock := StandardMaterial3D.new()
	rock.albedo_color = Color("305565")
	var orb := SphereMesh.new()
	orb.radial_segments = 12
	orb.rings = 6
	part(orb, rock, Vector3.ZERO).scale = Vector3(0.84, 1.12, 0.84)
	part(orb, glow, Vector3(0, 0, -0.39)).scale = Vector3(0.51, 0.51, 0.51)
	var rim := TorusMesh.new()
	rim.rings = 32
	rim.ring_segments = 6
	rim.inner_radius = 0.61
	rim.outer_radius = 0.7
	halo.mesh = rim
	halo.material_override = bronze
	shell.add_child(halo)
	halo.rotation.x = 1.1
	part(rim, glow, Vector3.ZERO).rotation.x = -0.55
	var fin := PrismMesh.new()
	for side: int in [-1, 1]:
		var blade := part(fin, bronze, Vector3(side * 0.5, 0, -0.18))
		blade.scale = Vector3(0.2, 0.85, 0.28)
		blade.rotation.z = side * 0.38
