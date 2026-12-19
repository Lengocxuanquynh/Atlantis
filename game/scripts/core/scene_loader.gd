extends Node

const Registry = preload("level_registry.gd")
signal progress(value: float)
var busy := false
var error := ""
var load_ms := 0.0


func fetch(id: String) -> Node3D:
	error = "Khu vực chưa sẵn sàng"
	if not Registry.playable(id):
		return null
	var path: String = Registry.LEVELS[id].path
	var start := Time.get_ticks_usec()
	if ResourceLoader.load_threaded_request(path, "PackedScene") != OK:
		return null
	var values := []
	while Time.get_ticks_usec() - start < 10000000:
		var status := ResourceLoader.load_threaded_get_status(path, values)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			var packed := ResourceLoader.load_threaded_get(path) as PackedScene
			if not packed or not packed.can_instantiate():
				return null
			var area := packed.instantiate() as Node3D
			load_ms = (Time.get_ticks_usec() - start) / 1000.0
			error = ""
			return area
		if status != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return null
		if not values.is_empty():
			progress.emit(values[0])
		await get_tree().process_frame
	error = "Tải khu vực quá thời gian"
	return null
