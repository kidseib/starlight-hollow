extends "res://tools/qa/qa_base.gd"

## Piece 182: which class of drawn object carries the first-turn stall. The probe
## hides every node of one class after control arrives (so the cover's warm has
## already run) and then makes the same 22 px turn. STARLIGHT_QA_HIDE_CLASS picks
## the class; an empty value is the control run.

const FPS_BUDGET_MS := 1000.0 / 45.0
const FRAMES := 300
const TURN_AT := 29
const TURN_PX := 22.0


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var waited := 0
	while waited < 1600 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives")
	var hide_class := OS.get_environment("STARLIGHT_QA_HIDE_CLASS")
	var hidden := 0
	if not hide_class.is_empty():
		for node: Node in game.find_children("*", hide_class, true, false):
			var spatial := node as Node3D
			if spatial != null and not spatial.is_inside_tree():
				continue
			if node is Node3D:
				(node as Node3D).visible = false
				hidden += 1
	print("HIDE182 class=%s hidden=%d" % [hide_class if not hide_class.is_empty() else "none", hidden])
	await _frames(2)
	var frames: Array[float] = []
	var last := Time.get_ticks_usec()
	_key(KEY_W, true)
	for i in FRAMES:
		await process_frame
		var now := Time.get_ticks_usec()
		var ms := float(now - last) / 1000.0
		last = now
		frames.append(ms)
		if i == TURN_AT:
			explorer._look(Vector2(TURN_PX, 0.0))
		if ms > FPS_BUDGET_MS:
			var draws := Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			var objects := Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
			var prims := Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
			var vid := Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)
			print("HIDE182_OVER frame=%d ms=%.1f draws=%d obj=%d prim=%d vid=%.1f" % [
				i, ms, int(draws), int(objects), int(prims), vid,
			])
	_key(KEY_W, false)
	var total := 0.0
	var worst := 0.0
	var worst_at := 0
	var over := 0
	for i in frames.size():
		total += frames[i]
		if frames[i] > worst:
			worst = frames[i]
			worst_at = i
		if frames[i] > FPS_BUDGET_MS:
			over += 1
	print("HIDE182_SUMMARY class=%s hidden=%d fps_mean=%.1f ms_mean=%.2f worst=%.1f at_frame=%d over22=%d" % [
		hide_class if not hide_class.is_empty() else "none", hidden,
		1000.0 / (total / float(frames.size())), total / float(frames.size()), worst, worst_at, over,
	])
