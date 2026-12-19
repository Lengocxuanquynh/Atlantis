extends Node3D

const STEEL := Color("435969")
const WET := Color("106573")
const LIGHT := Color("62efe1")
const AMBER := Color("ffa756")
var materials: Dictionary[Color, StandardMaterial3D] = {}


func _ready() -> void:
	# Khoang khô ở z dương, cửa ngập tại z = 0.
	block(Vector3(0, -0.25, 5), Vector3(16, 0.5, 10), STEEL)
	block(Vector3(0, -0.25, -9), Vector3(16, 0.5, 18), WET)
	block(Vector3(0, 8.25, -4), Vector3(16, 0.5, 28), Color("203846"))
	for side: int in [-1, 1]:
		block(Vector3(8.25 * side, 4, -4), Vector3(0.5, 8, 28), STEEL)
		block(Vector3(5.2 * side, 4, 2), Vector3(5.6, 8, 4), Color("294555"))
		block(Vector3(2.38 * side, 4, 0), Vector3(0.09, 8, 0.16), LIGHT, false)
		block(Vector3(side * 4, 0.7, 7), Vector3(2, 1.4, 2), AMBER)
		block(Vector3(side * 4, 2, -9), Vector3(2, 4, 2), WET)
		block(Vector3(side * 4, 4, -9), Vector3(2, 0.1, 2), LIGHT, false)
		for z: int in range(-16, 10, 2):
			block(Vector3(side * 1.8, 0.01, z), Vector3(0.08, 0.02, 1.2),
				LIGHT if z < 0 else AMBER, false)
	block(Vector3(0, 4, 10.25), Vector3(16, 8, 0.5), STEEL)
	block(Vector3(0, 4, -18.25), Vector3(16, 8, 0.5), Color("103c50"))
	block(Vector3(0, 0.6, -6), Vector3(3, 1.2, 1), AMBER)
	block(Vector3(0, 0.02, 0), Vector3(4.8, 0.04, 0.18), LIGHT, false)


func block(center: Vector3, size: Vector3, color: Color, solid: bool = true) -> void:
	if not materials.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		if color in [LIGHT, AMBER]:
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materials[color] = material
	var box := BoxMesh.new()
	box.size = size
	box.material = materials[color]
	var model := MeshInstance3D.new()
	model.mesh = box
	model.position = center
	add_child(model)
	if solid:
		var body := StaticBody3D.new()
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collider.shape = shape
		model.add_child(body)
		body.add_child(collider)
