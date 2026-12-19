extends RefCounted

const Config = preload("sentinel_config.gd")
const Stealth = preload("../gameplay/stealth_system.gd")
var query := PhysicsRayQueryParameters3D.new()
var seen := false
var heard := false
var distance_sq := INF
var meter := 0.0
var last_seen := Vector3.ZERO
var cue := Vector3.ZERO
var rays := 0


func sample(body: CharacterBody3D, facing: Vector3, player_pos: Vector3, profile: Stealth,
		cfg: Config, dt: float, allowed: bool) -> void:
	seen = false
	heard = false
	var offset := player_pos - body.global_position
	distance_sq = offset.length_squared()
	if allowed:
		heard = profile.noise > 0 and distance_sq <= pow(cfg.hearing * profile.noise, 2)
		var reach := cfg.vision * profile.visibility
		if distance_sq <= reach * reach and (distance_sq < 0.01 or facing.dot(offset.normalized()) >= cos(deg_to_rad(cfg.angle * 0.5))):
			query.from = body.global_position
			query.to = player_pos
			query.collision_mask = 1
			rays += 1
			seen = body.get_world_3d().direct_space_state.intersect_ray(query).is_empty()
	var factor := cfg.journey_detection if profile.journey else 1.0
	if seen:
		last_seen = player_pos
		cue = player_pos
		var near := 1.0 - clampf(sqrt(distance_sq) / cfg.vision, 0, 1)
		meter = minf(100, meter + cfg.visual_rate * (profile.visibility + near) * dt * factor)
	elif heard:
		# Hearing localizes only a coarse volume, never a visual lock.
		cue = player_pos.snapped(Vector3.ONE * 3.0)
		meter = maxf(meter, minf(cfg.confirmed - 1, meter + cfg.noise_rate * profile.noise * dt * factor))
	else:
		meter = maxf(0, meter - cfg.decay * dt)
