extends RefCounted

var viewport: RID
var render_cpu := 0.0
var render_gpu := 0.0
var cpu := 0.0
var physics := 0.0
var calls := 0.0
var frames := 0
var times: Array[int] = []
var last := 0


func sample() -> void:
	if not viewport.is_valid():
		var tree := Engine.get_main_loop() as SceneTree
		viewport = tree.root.get_viewport_rid()
		RenderingServer.viewport_set_measure_render_time(viewport, true)
	render_cpu += RenderingServer.viewport_get_measured_render_time_cpu(viewport)
	render_gpu += RenderingServer.viewport_get_measured_render_time_gpu(viewport)
	var now := Time.get_ticks_usec()
	if last:
		times.append(now - last)
	last = now
	cpu += Performance.get_monitor(Performance.TIME_PROCESS)
	physics += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
	calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	frames += 1


func report() -> void:
	print("viewport_cpu_ms=%.3f viewport_gpu_ms=%.3f" % [render_cpu/frames,render_gpu/frames])
	print("avg process_ms=%.3f physics_ms=%.3f draw=%.1f nodes=%d objects=%d resources=%d" % [
		cpu * 1000 / frames, physics * 1000 / frames, calls / frames,
		Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT),
		Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)])
	if not times.is_empty():
		times.sort()
		var mean := float(times.reduce(func(a: int, b: int) -> int: return a+b, 0)) / times.size()
		print("fps=%.3f mean=%.3f p95=%.3f p99=%.3f worst=%.3f ms" % [1e6 / mean, mean / 1000,
			times[ceili(times.size()*0.95)-1]/1000.0, times[ceili(times.size()*0.99)-1]/1000.0, times[-1]/1000.0])
