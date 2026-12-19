extends RefCounted

var level := 0


func request(hints: Array) -> String:
	level = mini(level + 1, hints.size())
	return "Gợi ý %d   /   %s" % [level, hints[level - 1]]
