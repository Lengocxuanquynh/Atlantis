extends RefCounted

var confirmed: Dictionary[String, bool] = {}


func percentage(total: int) -> float:
	return clampf(100.0 * confirmed.size() / maxi(total, 1), 0, 100)
