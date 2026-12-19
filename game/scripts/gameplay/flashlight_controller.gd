extends SpotLight3D

signal switched(active: bool)


func switch(active: bool) -> void:
	if active != visible:
		visible = active
		switched.emit(active)
