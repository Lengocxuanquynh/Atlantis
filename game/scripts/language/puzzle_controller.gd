extends RefCounted

const Language = preload("language_manager.gd")
const ID := "outer_gate"
signal evaluated(success: bool)
var solved := false
var sequence: Array[String] = []


func choose(id: String, language: Language) -> void:
	if solved or not language.score.confirmed.has(id):
		return
	sequence.append(id)
	if sequence.size() == language.data.command.size():
		solved = sequence == language.data.command
		if not solved:
			sequence.clear()
		evaluated.emit(solved)
