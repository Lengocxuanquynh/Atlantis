extends StaticBody3D

var kind: String
var id: String
var context: String
var prompt: String


func _init(category: String, key: String, caption: String, source: String = "") -> void:
	kind = category
	id = key
	context = source
	prompt = caption
	collision_layer = 4
	collision_mask = 0


func mount(parent: Node3D, point: Vector3, size: Vector3, yaw: float = 0) -> void:
	position = point
	rotation.y = yaw
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	add_child(collider)
	parent.add_child(self)
