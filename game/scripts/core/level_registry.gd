extends RefCounted

const DOCK := Vector3(0, 0.91, 7)
const ARCHIVE := Vector3(0, 0.91, -16.5)
const LEVELS := {
	"L01": {"name":"THALASSA", "path":"res://scenes/levels/l01_thalassa.tscn",
		"default":"thalassa", "entries":{"thalassa":DOCK, "archive":ARCHIVE},
		"exits":{"L02":"archive"}, "requires":""},
	"L02": {"name":"OUTER RING", "path":"res://scenes/levels/l02_outer_ring.tscn",
		"default":"archive", "entries":{"archive":ARCHIVE},
		"exits":{"L01":"archive"}, "requires":"outer_gate"},
	"L03":{"name":"RESIDENTIAL DISTRICT"}, "L04":{"name":"SUBMERGED LIBRARY"},
	"L05":{"name":"PORT AND WORKSHOP"}, "L06":{"name":"TIDAL TUNNELS"},
	"L07":{"name":"HEART OF ATLANTIS"}
}


static func playable(id: String) -> bool:
	return LEVELS.has(id) and LEVELS[id].has("path") and ResourceLoader.exists(LEVELS[id].path, "PackedScene")
