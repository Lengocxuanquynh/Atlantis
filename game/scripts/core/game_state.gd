extends RefCounted

const Registry = preload("level_registry.gd")
const VERSION := 1
const FLAGS := {"trust_kaito":0, "has_separation_blueprint":false, "separation_solved":false, "backup_ready":false}
var level := "L01"
var seconds := 0.0
var flags := FLAGS.duplicate()
var interactions := {}
var language := preload("../language/language_manager.gd").new()
var puzzle := preload("../language/puzzle_controller.gd").new()
# These persistent systems are the sole owners of the live gauges and checkpoint.
var oxygen: Node
var battery: Node
var checkpoint: Node


func bind(air: Node, power: Node, anchor: Node) -> void:
	oxygen = air
	battery = power
	checkpoint = anchor


func snapshot() -> Dictionary:
	return {
		"schema_version":VERSION, "game_version":ProjectSettings.get_setting("application/config/version"),
		"saved_at":Time.get_unix_time_from_system(), "play_time_seconds":seconds,
		"level_id":level, "checkpoint_id":String(checkpoint.id),
		"oxygen":oxygen.remaining, "battery":battery.charge, "journey_mode":battery.journey,
		"discovered_glyphs":language.evidence.keys(), "collected_evidence":language.evidence,
		"glyph_hypotheses":language.guesses, "confirmed_glyphs":language.score.confirmed.keys(),
		"puzzle_states":{puzzle.ID:puzzle.solved}, "gate_states":{puzzle.ID:puzzle.solved},
		"interactable_states":interactions, "story_flags":flags
	}.duplicate(true)


func fresh() -> Dictionary:
	var data := snapshot()
	data.level_id = "L01"
	data.checkpoint_id = "thalassa"
	data.oxygen = oxygen.capacity
	data.battery = battery.capacity
	data.journey_mode = false
	data.play_time_seconds = 0
	data.story_flags = FLAGS.duplicate()
	for field in ["discovered_glyphs", "collected_evidence", "glyph_hypotheses", "confirmed_glyphs", "interactable_states"]:
		data[field].clear()
	data.puzzle_states[puzzle.ID] = false
	data.gate_states[puzzle.ID] = false
	return data


static func number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(value)


func valid(d: Dictionary) -> bool:
	for key in ["schema_version", "saved_at", "play_time_seconds", "oxygen", "battery"]:
		if not number(d.get(key)) or d[key] < 0:
			return false
	for key in ["game_version", "level_id", "checkpoint_id"]:
		if not d.get(key) is String:
			return false
	for key in ["collected_evidence", "glyph_hypotheses", "puzzle_states", "gate_states", "interactable_states", "story_flags"]:
		if not d.get(key) is Dictionary:
			return false
	if not d.get("journey_mode") is bool or not d.get("discovered_glyphs") is Array or not d.get("confirmed_glyphs") is Array:
		return false
	if d.schema_version != VERSION or not Registry.playable(d.level_id) or d.oxygen <= 0 or d.oxygen > oxygen.capacity or d.battery > battery.capacity:
		return false
	if d.saved_at > 253402300799 or d.play_time_seconds > 1e10 or d.game_version.is_empty():
		return false
	var solved: Variant = d.puzzle_states.get(puzzle.ID)
	if not solved is bool or not d.gate_states.get(puzzle.ID) is bool or d.gate_states[puzzle.ID] != solved:
		return false
	if (not Registry.LEVELS[d.level_id].requires.is_empty() or d.checkpoint_id == "archive") and not solved:
		return false
	for key in FLAGS:
		if key == "trust_kaito":
			if not number(d.story_flags.get(key)) or d.story_flags[key] < 0 or d.story_flags[key] > 100:
				return false
		elif not d.story_flags.get(key) is bool:
			return false
	for key in d.interactable_states:
		if not key is String or not d.interactable_states[key] is bool:
			return false
	var evidence: Dictionary = d.collected_evidence
	if evidence.size() != d.discovered_glyphs.size():
		return false
	for id in evidence:
		if not language.glyphs.has(id) or d.discovered_glyphs.count(id) != 1:
			return false
		if not evidence[id] is Array or evidence[id].is_empty():
			return false
		for source in evidence[id]:
			if not source is String or not language.glyphs[id].contexts.has(source) or evidence[id].count(source) != 1:
				return false
	for id in d.glyph_hypotheses:
		if not evidence.has(id) or not d.glyph_hypotheses[id] is String or not d.glyph_hypotheses[id] in language.glyphs[id].choices:
			return false
	for id in d.confirmed_glyphs:
		if not id is String or not evidence.has(id) or evidence[id].size() < 2 or d.confirmed_glyphs.count(id) != 1:
			return false
		if not d.glyph_hypotheses.has(id) or d.glyph_hypotheses[id] != language.glyphs[id].meaning:
			return false
	return true


func restore(data: Dictionary) -> void:
	level = data.level_id
	seconds = data.play_time_seconds
	flags = data.story_flags.duplicate()
	interactions = data.interactable_states.duplicate()
	language.evidence = data.collected_evidence.duplicate(true)
	language.guesses.assign(data.glyph_hypotheses)
	language.score.confirmed.clear()
	for id in data.confirmed_glyphs:
		language.score.confirmed[id] = true
	puzzle.solved = data.puzzle_states[puzzle.ID]
	puzzle.sequence.clear()
	oxygen.remaining = data.oxygen
	oxygen.update(0, false, false)
	battery.charge = data.battery
	battery.journey = data.journey_mode
	checkpoint.record(data.checkpoint_id, Registry.LEVELS[level].entries[data.checkpoint_id])
