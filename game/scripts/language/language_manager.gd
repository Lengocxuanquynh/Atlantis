extends RefCounted

const GlyphData = preload("glyph_data.gd")
const Comprehension = preload("comprehension_system.gd")
signal discovered(id: String)
var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/glyphs.json"))
var glyphs: Dictionary[String, GlyphData] = {}
var evidence: Dictionary = {}
var guesses: Dictionary[String, String] = {}
var score := Comprehension.new()


func _init() -> void:
	for row: Dictionary in data.glyphs:
		var glyph := GlyphData.new(row)
		glyphs[glyph.id] = glyph


func known(id: String, context: String) -> bool:
	return evidence.has(id) and evidence[id].has(context)


func record(id: String, context: String) -> bool:
	if not glyphs.has(id) or not glyphs[id].contexts.has(context) or known(id, context):
		return false
	if not evidence.has(id):
		evidence[id] = []
	evidence[id].append(context)
	discovered.emit(id)
	return true


func propose(id: String, meaning: String) -> void:
	if evidence.has(id) and not score.confirmed.has(id) and meaning in glyphs[id].choices:
		guesses[id] = meaning


func confirm(id: String) -> bool:
	if score.confirmed.has(id) or evidence.get(id, []).size() < 2:
		return false
	if guesses.get(id, "") != glyphs[id].meaning:
		return false
	score.confirmed[id] = true
	return true
