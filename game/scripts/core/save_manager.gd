extends RefCounted

const State = preload("game_state.gd")
const SLOTS := ["autosave", "slot_01", "slot_02", "slot_03"]
var folder := "user://saves/"
var state: State
var busy := false
var protected := false
var message := ""
var writes := 0
var pending := false
var last_auto := ""


func _init(model: State, directory: String) -> void:
	state = model
	folder = directory


func path(slot: int) -> String:
	return folder + SLOTS[slot] + ".json"


func migrate(data: Dictionary) -> Dictionary:
	# Add explicit migrations here when schema 2 exists.
	if not State.number(data.get("schema_version")):
		return {}
	if data.schema_version != State.VERSION:
		protected = true
		message = "Phiên bản lưu không được hỗ trợ"
		return {}
	return data


func read_file(file: String) -> Dictionary:
	protected = false
	message = "Trống"
	if not FileAccess.file_exists(file):
		return {}
	message = "Không đọc được tệp"
	var f := FileAccess.open(file, FileAccess.READ)
	if not f or f.get_length() > 1048576:
		protected = true
		return {}
	var parser := JSON.new()
	message = "Dữ liệu hỏng"
	if parser.parse(f.get_as_text()) != OK or not parser.data is Dictionary:
		return {}
	var data := migrate(parser.data)
	if data.is_empty() or not state.valid(data):
		return {}
	message = ""
	return data


func read(slot: int) -> Dictionary:
	if slot < 0 or slot >= SLOTS.size():
		message = "Ô lưu không hợp lệ"
		return {}
	var file := path(slot)
	var data := read_file(file)
	if data.is_empty() and not protected:
		var reason := message
		data = read_file(file + ".bak")
		if not data.is_empty():
			message = "Đã phục hồi từ bản dự phòng"
		elif message == "Trống":
			message = reason
	if not data.is_empty():
		var meta: Dictionary = State.Registry.LEVELS[data.level_id]
		if not meta.entries.has(data.checkpoint_id):
			data.checkpoint_id = meta.default
			message += " • Dùng checkpoint mặc định"
	return data


func latest() -> int:
	var index := -1
	var newest := -1.0
	for i in SLOTS.size():
		var data := read(i)
		if not data.is_empty() and data.saved_at > newest:
			newest = data.saved_at
			index = i
	return index


func exists() -> bool:
	for i in SLOTS.size():
		if FileAccess.file_exists(path(i)) or FileAccess.file_exists(path(i) + ".bak"):
			return true
	return false


func write(slot: int) -> bool:
	if busy or slot < 0 or slot >= SLOTS.size():
		message = "Không thể ghi lúc này"
		return false
	busy = true
	var data := state.snapshot()
	var ok := commit(path(slot), data)
	busy = false
	if ok:
		writes += 1
		message = "Đã lưu   •   " + SLOTS[slot]
	return ok


func commit(file: String, data: Dictionary) -> bool:
	message = "Trạng thái không hợp lệ"
	if not state.valid(data):
		return false
	message = "Không thể tạo thư mục lưu"
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		return false
	var old := read_file(file)
	if protected:
		return false
	var backup := file + ".bak"
	if FileAccess.file_exists(backup):
		read_file(backup)
		if protected:
			return false
	var temp := file + ".tmp"
	message = "Ghi tệp tạm thất bại"
	var f := FileAccess.open(temp, FileAccess.WRITE)
	if not f:
		return false
	var text := JSON.stringify(data, "", true, true)
	f.store_string(text)
	f.flush()
	var error := f.get_error()
	f.close()
	if error != OK or FileAccess.get_file_as_string(temp) != text or read_file(temp).is_empty():
		message = "Không xác minh được bản lưu"
		return false
	if FileAccess.file_exists(file):
		var dest := backup if not old.is_empty() else file + ".damaged-" + str(Time.get_ticks_usec())
		message = "Không tạo được bản dự phòng"
		if DirAccess.copy_absolute(file, dest + ".tmp") != OK:
			return false
		if FileAccess.get_file_as_bytes(file) != FileAccess.get_file_as_bytes(dest + ".tmp"):
			return false
		if DirAccess.rename_absolute(dest + ".tmp", dest) != OK:
			return false
	message = "Không thay thế được tệp chính"
	if DirAccess.rename_absolute(temp, file) != OK:
		return false
	if FileAccess.get_file_as_string(file) != text or read_file(file).is_empty():
		message = "Không xác minh được tệp chính. Hãy dùng bản dự phòng."
		return false
	return true


func flush_auto() -> bool:
	pending = false
	var data := state.snapshot()
	data.erase("saved_at")
	data.erase("play_time_seconds")
	var key := JSON.stringify(data)
	if key == last_auto:
		message = ""
		return true
	if not write(0):
		return false
	last_auto = key
	return true
