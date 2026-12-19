extends RefCounted

const Config = preload("sentinel_config.gd")
var waypoint := 0
var stalls := 0
var blocked := 0.0
var climbing := false
var bypass := Vector3.ZERO
var hold := 0.0


func nearest(position: Vector3, cfg: Config) -> void:
	var best := INF
	for i in cfg.route.size():
		var distance := position.distance_squared_to(cfg.route[i])
		if distance < best:
			waypoint = i
			best = distance
	hold = 0


func steer(body: CharacterBody3D, goal: Vector3, speed: float, dt: float, cfg: Config) -> void:
	# All pillars on the patrol side end below the clear upper lane.
	var target := goal.clamp(Vector3(-3.45, 0.85, -44.8), Vector3(7, 7, -19.4))
	if climbing:
		if body.position.y < cfg.clearance - 0.15:
			target = Vector3(body.position.x, cfg.clearance, body.position.z)
		elif body.position.distance_squared_to(bypass) > 0.16:
			target = bypass
		else:
			climbing = false
	var offset := target - body.position
	var start := body.position
	body.velocity = offset.normalized() * minf(speed, offset.length() / dt)
	body.move_and_slide()
	if offset.length_squared() > 0.25 and start.distance_squared_to(body.position) < pow(speed * dt * 0.25, 2):
		blocked += dt
	else:
		blocked = 0
	if blocked >= cfg.stall_time:
		stalls += 1
		blocked = 0
		climbing = true
		bypass = Vector3(target.x, cfg.clearance, target.z)
