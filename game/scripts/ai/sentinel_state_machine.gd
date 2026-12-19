extends RefCounted

const Config = preload("sentinel_config.gd")
const Detection = preload("sentinel_detection.gd")
enum State { DORMANT, PATROL, SUSPICIOUS, INVESTIGATE, CHASE, CAPTURE, RETURN }
signal changed(state: State)
var state := State.DORMANT
var age := 0.0
var lost := 0.0
var changes := 0
var detections := 0
var chases := 0
var captures := 0


func enter(next: State) -> void:
	if state == next:
		return
	state = next
	age = 0
	lost = 0
	changes += 1
	if state == State.SUSPICIOUS:
		detections += 1
	if state == State.CHASE:
		chases += 1
	if state == State.CAPTURE:
		captures += 1
	changed.emit(state)


func tick(d: Detection, cfg: Config, dt: float, journey: bool) -> void:
	age += dt
	lost = 0 if d.seen else lost + dt
	match state:
		State.PATROL, State.RETURN:
			if age >= 0.45 and d.meter >= cfg.suspicion and (d.seen or d.heard):
				enter(State.SUSPICIOUS)
		State.SUSPICIOUS:
			if age >= 0.45 and (d.meter >= cfg.search_threshold or age >= 1.5):
				enter(State.INVESTIGATE)
		State.INVESTIGATE:
			if d.seen and d.meter >= cfg.confirmed and age >= 0.3:
				enter(State.CHASE)
			elif age >= cfg.search_time and not d.seen:
				enter(State.RETURN)
		State.CHASE:
			if d.seen and d.distance_sq <= cfg.capture * cfg.capture and not journey:
				enter(State.CAPTURE)
			elif lost >= cfg.lose_after:
				d.cue = d.last_seen
				enter(State.INVESTIGATE)
