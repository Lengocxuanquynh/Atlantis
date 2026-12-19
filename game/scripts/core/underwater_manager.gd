extends WorldEnvironment

var blend := 0.0
var target := 0.0


func _ready() -> void:
	environment.fog_light_color = Color("07566b")
	environment.fog_height = 2.0
	set_process(false)


func submerge(active: bool) -> void:
	target = 1.0 if active else 0.0
	set_process(true)


func _process(delta: float) -> void:
	blend = move_toward(blend, target, delta * 1.6)
	environment.fog_enabled = blend > 0.0
	environment.fog_density = 0.065 * blend
	environment.fog_height_density = 0.065 * blend
	environment.ambient_light_energy = lerpf(0.65, 0.28, blend)
	$"../Sun".light_energy = lerpf(0.85, 0.35, blend)
	if blend == target:
		set_process(false)
