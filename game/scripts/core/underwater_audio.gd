extends Node

const RATE := 11025
var sea := AudioStreamPlayer.new()
var alarm := AudioStreamPlayer.new()
var click := AudioStreamPlayer.new()
var tones: Array[AudioStreamWAV] = []
var mix: Tween


func _ready() -> void:
	for voice: AudioStreamPlayer in [sea, alarm, click]:
		add_child(voice)
	for hz: int in [360, 720, 920, 1250]:
		tones.append(sound(hz, 0.12 if hz < 800 else 0.45))
	tones.append(sound(440, 1.45))
	sea.stream = sound(0, 6.0)
	sea.volume_db = -48
	sea.play()


func sound(hz: int, duration: float) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.mix_rate = RATE
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var pcm := PackedByteArray()
	var count := int(duration * RATE)
	pcm.resize(count * 2)
	var noise := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 37
	for i in count:
		var t := float(i) / RATE
		var sample := 0.0
		if hz > 0:
			sample = 0.24 * sin(TAU * hz * t) * sin(PI * t / duration)
			if hz == 440:
				sample += 0.12 * (sin(TAU * 660 * t) + sin(TAU * 880 * t)) * sin(PI * t / duration)
		else:
			noise = lerpf(noise, rng.randf_range(-1, 1), 0.15)
			var breath := 0.5 + 0.5 * sin(TAU * t / 3.0)
			var pulse := fmod(t, 2.0)
			var bubble := fmod(t, 0.75)
			sample = noise * (0.11 + 0.24 * breath) + 0.08 * sin(TAU * 54 * t)
			sample += 0.24 * sin(TAU * 68 * pulse) * exp(-8 * pulse)
			sample += 0.09 * sin(TAU * bubble * (410 + 850 * bubble)) * exp(-32 * bubble)
			sample *= minf(1, minf(t, duration - t) * 30)
		pcm.encode_s16(i * 2, int(sample * 32767))
	wav.data = pcm
	if hz == 0:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = count
	return wav


func submerge(active: bool) -> void:
	if mix:
		mix.kill()
	mix = create_tween()
	mix.tween_property(sea, "volume_db", -7.0 if active else -48.0, 0.65)


func warning(level: int) -> void:
	alarm.stop()
	if level > 0:
		alarm.stream = tones[level + 1]
		alarm.play()


func switched(active: bool) -> void:
	click.pitch_scale = 1.0
	click.stream = tones[int(active)]
	click.play()


func stop_all() -> void:
	for voice: AudioStreamPlayer in [sea, alarm, click]:
		voice.stop()
		voice.stream = null


func chime(success: bool) -> void:
	click.process_mode = PROCESS_MODE_ALWAYS
	click.stream = tones[2 if success else 0]
	click.pitch_scale = 0.72 if success else 0.5
	click.play()


func resonate(success: bool) -> void:
	if not success:
		chime(false)
		return
	click.stream = tones[4]
	click.pitch_scale = 1.0
	click.play()
