extends Label

const Player = preload("res://scripts/gameplay/player_controller.gd")
@onready var player: Player = $"../../Lena"
var elapsed := 0.0


func _ready() -> void:
	hide()
	set_process(false)
	player.state_changed.connect(refresh)
	refresh(player.mode)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_hud"):
		visible = not visible
		set_process(visible)
		refresh(player.mode)


func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= 0.2:
		refresh(player.mode)


func refresh(mode: Player.State.Mode) -> void:
	elapsed = 0
	text = "%s   •   %d FPS   •   Sprint %s\nV %s m/s\nXYZ %s m\nH   HUD     B   Tín hiệu     Esc   Chuột" % [
		Player.State.Mode.keys()[mode], Engine.get_frames_per_second(),
		"ON" if player.sprinting else "OFF", player.velocity.snappedf(0.01),
		player.position.snappedf(0.01)]
