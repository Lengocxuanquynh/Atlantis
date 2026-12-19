extends RefCounted

const Config = preload("../ai/sentinel_config.gd")
var visibility := 1.0
var noise := 0.0
var journey := false


func update(speed: float, lamp: bool, scanner: bool, shadow: bool, peaceful: bool, cfg: Config) -> void:
	journey = peaceful
	visibility = 0.65 + minf(speed, 6) * 0.1167
	if shadow:
		visibility *= cfg.shadow_factor
	if lamp:
		visibility += cfg.lamp_bonus
	if scanner:
		visibility += cfg.scanner_bonus
	noise = maxf(1.0 if scanner else 0.0, clampf((speed - 1.6) / 4.4, 0, 1))
