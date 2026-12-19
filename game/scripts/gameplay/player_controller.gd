extends CharacterBody3D

const State = preload("res://scripts/gameplay/movement_state.gd")
signal state_changed(mode: State.Mode)

@onready var camera: Camera3D = $Camera3D
var mode := State.Mode.WALKING
var sprinting := false
var can_boost := true
var air_count := 0
var water_count := 0


func change_water_count(amount: int, air: int = 0) -> void:
	air_count = maxi(0, air_count + air)
	water_count = maxi(0, water_count + amount)
	var next := State.Mode.SWIMMING if water_count > 0 and air_count == 0 else State.Mode.WALKING
	if next == mode:
		return
	mode = next
	motion_mode = MOTION_MODE_FLOATING if mode == State.Mode.SWIMMING else MOTION_MODE_GROUNDED
	state_changed.emit(mode)


func _physics_process(delta: float) -> void:
	var axes := Input.get_vector("left", "right", "forward", "back")
	if mode == State.Mode.SWIMMING:
		var direction := camera.global_basis * Vector3(axes.x, 0, axes.y)
		direction.y += Input.get_axis("dive", "rise")
		var quiet := Input.is_action_pressed("quiet")
		sprinting = not quiet and can_boost and Input.is_action_pressed("sprint") and not direction.is_zero_approx()
		var target := direction.limit_length() * (1.3 if quiet else (6.0 if sprinting else 3.0))
		var drag := 5.0 if direction.is_zero_approx() else 3.5
		velocity = velocity.lerp(target, 1.0 - exp(-drag * delta))
	else:
		sprinting = false
		var planar := Vector3(velocity.x, 0, velocity.z)
		var target := global_basis * Vector3(axes.x, 0, axes.y) * 4.0
		planar = planar.move_toward(target, delta * (22.0 if axes.is_zero_approx() else 16.0))
		velocity.x = planar.x
		velocity.z = planar.z
		if is_on_floor() and Input.is_action_just_pressed("rise"):
			velocity.y = 5.0
		else:
			velocity.y = maxf(velocity.y - 14.0 * delta, -25.0)
	move_and_slide()
