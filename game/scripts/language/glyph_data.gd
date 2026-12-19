extends RefCounted

var id: String
var meaning: String
var choices: Array
var contexts: Dictionary
var icon: Texture2D


func _init(row: Dictionary) -> void:
	id = row.id
	meaning = row.meaning
	choices = row.choices
	contexts = row.contexts
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 100 100"><path d="%s" fill="none" stroke="#92ffea" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/></svg>'
	var image := Image.new()
	if image.load_svg_from_string(svg % row.path) == OK:
		icon = ImageTexture.create_from_image(image)
