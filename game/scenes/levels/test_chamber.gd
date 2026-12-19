extends Node3D

@export var outer := false
const STEEL := Color("435969")
const WET := Color("106573")
const LIGHT := Color("62efe1")
const AMBER := Color("ffd791")
var materials: Dictionary[Color, Material] = {}
var boxes: Dictionary[Vector3, BoxMesh] = {}


func _ready() -> void:
	if not materials.has(WET):
		var pool := ShaderMaterial.new()
		pool.shader = preload("res://scenes/levels/caustics.gdshader")
		materials[WET] = pool
	if outer:
		patrol_hall()
		block(Vector3(0, -0.25, -16.5), Vector3(6, 0.5, 3), STEEL)
		block(Vector3(0, 8.25, -16.5), Vector3(6, 0.5, 3), STEEL)
		for side: int in [-1, 1]:
			block(Vector3(side * 3.15, 4, -16.5), Vector3(0.3, 8, 3), STEEL)
		block(Vector3(0, 4, -14.7), Vector3(6, 8, 0.5), STEEL)
		signpost("←    THALASSA", Vector3(0, 2, -15.1), 0.006).rotation.y = PI
		signpost("02    /    ARCHIVE", Vector3(0, 3.8, -18), 0.007)
		return
	decorate()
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
	block(Vector3(0, 4, -18.35), Vector3(16, 8, 0.5), STEEL)
	block(Vector3(0, 0.6, -6), Vector3(3, 1.2, 1), WET)
	block(Vector3(0, 0.02, 0), Vector3(4.8, 0.04, 0.18), LIGHT, false)


func block(center: Vector3, size: Vector3, color: Color, solid: bool = true) -> void:
	if not materials.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		if color in [LIGHT, AMBER]:
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materials[color] = material
	if not boxes.has(size):
		var box := BoxMesh.new()
		box.size = size
		boxes[size] = box
	var model := MeshInstance3D.new()
	model.mesh = boxes[size]
	model.material_override = materials[color]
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


func decorate() -> void:
	var stone := SphereMesh.new()
	stone.radial_segments = 9
	stone.rings = 4
	var basalt := StandardMaterial3D.new()
	basalt.albedo_color = Color("183649")
	stone.material = basalt
	var rng := RandomNumberGenerator.new()
	rng.seed = 2087
	for i in 12:
		var vault := MeshInstance3D.new()
		vault.mesh = stone
		vault.position = Vector3(rng.randf_range(-2, 2), 8.7, -1.3 * i)
		vault.scale = Vector3(16, 2.8, 4)
		add_child(vault)
	var ceiling := StaticBody3D.new()
	var limit := CollisionShape3D.new()
	var slab := BoxShape3D.new()
	slab.size = Vector3(16, 1.5, 15.6)
	limit.shape = slab
	ceiling.position = Vector3(0, 7.98, -7.15)
	ceiling.add_child(limit)
	add_child(ceiling)
	for side: int in [-1, 1]:
		for i in 14:
			var rock := MeshInstance3D.new()
			rock.mesh = stone
			rock.scale = Vector3(rng.randf_range(3, 6), rng.randf_range(5, 11), 5)
			rock.position = Vector3(8 * side, 3, -1.3 * i)
			rock.rotation.z = rng.randf_range(-0.32, 0.32)
			add_child(rock)
			var body := StaticBody3D.new()
			var collision := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			shape.size = rock.scale * Vector3(0.83, 0.8, 0.75)
			collision.shape = shape
			body.position = rock.position
			body.rotation = rock.rotation
			body.add_child(collision)
			add_child(body)
		for z: int in [3, 1, -4, -11, -15]:
			var x := side * (2.25 if z > 0 else 3.2)
			block(Vector3(x, 3, z), Vector3(0.52, 6, 0.75), Color("254355"))
			block(Vector3(x, 3, z + 0.38), Vector3(0.055, 4.5, 0.04), LIGHT, false)
			block(Vector3(x, 5.8, z), Vector3(1, 0.45, 1), Color("456573"))
			if side == 1:
				block(Vector3(0, 6.3, z), Vector3(x * 2 + 1, 0.68, 1), Color("234458"))
				block(Vector3(0, 5.94, z), Vector3(x * 2, 0.04, 0.1), LIGHT, false)
		block(Vector3(side * 3.15, 4, -16.5), Vector3(0.3, 8, 3), STEEL)
	for side: int in [-1, 1]:
		for i in 4:
			block(Vector3(1.36 * side, 0.25 + i * 0.23, -5.49), Vector3(0.08, 0.12, 0.025), LIGHT, false)
			block(Vector3(side * 2.99, 1.2 + i * 0.38, -9), Vector3(0.025, 0.06, 1.6), AMBER, false)
	block(Vector3(0, 0.01, -16.5), Vector3(6, 0.02, 3), STEEL, false)
	block(Vector3(0, 0.03, -15), Vector3(6, 0.04, 0.12), AMBER, false)
	block(Vector3(-2.5, 0.65, 6), Vector3(0.7, 1.3, 0.7), STEEL)
	for i in 3:
		block(Vector3(-2.5, 0.58 + i * 0.26, 6), Vector3(0.74, 0.12, 0.74), AMBER, false)
	signpost("E   /   SẠC PIN", Vector3(-2.5, 1.65, 6), 0.004)
	signpost("02    /    KHOANG KHÍ", Vector3(0, 4.8, -17.9), 0.009)
	signpost("01    /    THALASSA", Vector3(0, 4.2, 9.9), 0.008).rotation.y = PI
	particles(false)
	particles(true)


func signpost(caption: String, center: Vector3, scale_factor: float) -> Label3D:
	var label := Label3D.new()
	label.text = caption
	label.position = center
	label.pixel_size = scale_factor
	label.modulate = AMBER
	add_child(label)
	return label


func particles(bubbles: bool) -> void:
	var cloud := CPUParticles3D.new()
	var grain := SphereMesh.new()
	grain.radial_segments = 6
	grain.rings = 3
	grain.radius = 0.032 if bubbles else 0.012
	grain.height = grain.radius * 2
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("99e8f2") if bubbles else Color("609ba3")
	grain.material = material
	cloud.mesh = grain
	cloud.amount = 18 if bubbles else 72
	cloud.lifetime = 6
	cloud.preprocess = 6
	cloud.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	cloud.emission_box_extents = Vector3(0.45, 0.1, 0.4) if bubbles else Vector3(5, 3, 7)
	cloud.position = Vector3(-1.8, 0.1, -5) if bubbles else Vector3(0, 3.3, -7.5)
	cloud.gravity = Vector3(0.02, 0.38 if bubbles else 0.025, 0)
	add_child(cloud)


func patrol_hall() -> void:
	var shadow := Color("0b2232")
	block(Vector3(0, -0.25, -32), Vector3(16, 0.5, 28), WET)
	block(Vector3(0, 8.25, -32), Vector3(16, 0.5, 28), shadow)
	block(Vector3(0, 4, -46.25), Vector3(16, 8, 0.5), STEEL)
	for side: int in [-1, 1]:
		block(Vector3(8.25 * side, 4, -32), Vector3(0.5, 8, 28), STEEL)
		block(Vector3(5.5 * side, 4, -18.2), Vector3(5, 8, 0.4), shadow)
	for z: int in [-29, -36]:
		for x: float in [-2.0, 3.0]:
			block(Vector3(x, 2.5, z), Vector3(1.6, 5, 1.6), STEEL)
			block(Vector3(x, 4.7, z), Vector3(1.64, 0.09, 1.64), AMBER, false)
	block(Vector3(-4.6, 4, -32), Vector3(0.6, 8, 20), shadow)
	block(Vector3(-6.4, 0.01, -32), Vector3(3.1, 0.02, 20), shadow, false)
	for z in range(-44, -19, 3):
		block(Vector3(-6.4, 0.04, z), Vector3(0.08, 0.03, 1), LIGHT, false)
		block(Vector3(0.5, 0.04, z), Vector3(0.11, 0.03, 1), AMBER, false)
	signpost("←   LỐI TỐI     /     C   Bơi chậm", Vector3(-1.6, 2.85, -21.6), 0.005)
	signpost("03    /    HÀNH LANG CANH GIỮ", Vector3(0.5, 3.2, -45.9), 0.009)
