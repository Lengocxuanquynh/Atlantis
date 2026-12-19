extends Node3D

const Target = preload("interactable.gd")
const Language = preload("language_manager.gd")
var door := StaticBody3D.new()
var trim := StandardMaterial3D.new()
var plates: Array[Target] = []
var panel: Target
var opened := false


func build(language: Language) -> void:
	var slate := StandardMaterial3D.new()
	slate.albedo_color = Color("112936")
	var tablet := BoxMesh.new()
	tablet.size = Vector3(0.95, 1.12, 0.09)
	tablet.material = slate
	var index := 0
	for id: String in language.glyphs:
		for side: int in [-1, 1]:
			var context := "port" if side < 0 else "starboard"
			var plate := Target.new("glyph", id, "Bia %02d" % (index + 1), context)
			plate.mount(self, Vector3(1.76 * side, 1.62, 3 - index * 2), tablet.size, -side * PI / 2)
			plates.append(plate)
			var face := MeshInstance3D.new()
			face.mesh = tablet
			plate.add_child(face)
			var icon := Sprite3D.new()
			icon.texture = language.glyphs[id].icon
			icon.pixel_size = 0.009
			icon.position.z = 0.05
			plate.add_child(icon)
		index += 1
	# The station is selected by its casing, not by the air volume.
	var charger := Target.new("charge", "dock_power", "E   /   Sạc pin")
	charger.mount(self, Vector3(-2.5, 0.72, 6), Vector3(0.82, 1.44, 0.82))
	var record := Target.new("record", "inscription", "E   /   Đọc văn khắc")
	record.mount(self, Vector3(0, 1.65, -5.95), Vector3(1.8, 0.65, 0.1))
	label(record, "◇   VĂN KHẮC", 0.065)
	add_child(door)
	door.position = Vector3(0, 4, -13.6)
	var slab := BoxShape3D.new()
	slab.size = Vector3(16, 8, 0.36)
	var shape := CollisionShape3D.new()
	shape.shape = slab
	door.add_child(shape)
	var mesh := BoxMesh.new()
	mesh.size = slab.size
	mesh.material = slate
	var wall := MeshInstance3D.new()
	wall.mesh = mesh
	door.add_child(wall)
	trim.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	trim.albedo_color = Color("3cb6bc")
	var ring := TorusMesh.new()
	ring.outer_radius = 2.35
	ring.inner_radius = 2.29
	ring.rings = 48
	ring.ring_segments = 5
	ring.material = trim
	for factor: float in [1.0, 0.86]:
		var arc := MeshInstance3D.new()
		arc.mesh = ring
		arc.position = Vector3(0, -0.8, 0.24)
		arc.rotation.x = PI / 2
		arc.scale = Vector3.ONE * factor
		door.add_child(arc)
	panel = Target.new("panel", "outer_gate", "E   /   Bảng điều khiển")
	panel.mount(door, Vector3(0, -1.5, 0.33), Vector3(3, 2.9, 0.18))
	label(panel, "◇   CỔNG TRIỀU TỊCH   ◇", 0.1)
	var gate := Target.new("gate", "outer_gate", "E   /   Xem lệnh cổng")
	gate.mount(door, Vector3(0, 0, 0.22), Vector3(15.9, 8, 0.04))


func label(parent: Node3D, title: String, offset: float) -> void:
	var text := Label3D.new()
	text.text = title
	text.modulate = Color("ffda91")
	text.pixel_size = 0.005
	text.position.z = offset
	parent.add_child(text)


func feedback(success: bool) -> void:
	if opened:
		return
	opened = success
	if success:
		trim.albedo_color = Color("ffdb83")
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(door, "position:y", 12.5, 1.6)
	else:
		trim.albedo_color = Color("ff6644")
		create_tween().tween_property(trim, "albedo_color", Color("3cb6bc"), 0.8)
