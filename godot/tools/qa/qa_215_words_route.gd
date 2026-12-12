extends "res://tools/qa/qa_base.gd"

## Piece 215: the same 60 s Words walk as `qa_213_words_route.gd`, with every
## frame carrying its own time, how far the child has walked and which place she
## is in, so the one ~455 ms frame can be found instead of guessed at.
##
## The walk is unchanged: same start, same aim, same 1.5 s sweep, same steer back
## toward the middle at 34 m, same 3 s warm-up, same 60 s sample. The `WORDS_ROUTE`
## summary line keeps 213's name and fields, so the numbers can be read beside
## 213's and 214's.
##
## What is added is a per-frame table, sized once before the walk, so no frame
## allocates to record itself: the frame's time, wall-clock offset, distance
## walked, place, position, draw calls, primitives, node count and process time.
## The log then holds the frames around the worst one, not only the worst one.
##
## One flag is recorded beside them. This probe yields eight physics frames
## inside its loop when the child creeps, and the frame that follows that yield
## carries the whole yield in its delta. Such a frame is marked `yield=1`, so a
## slow frame caused by the probe's own bookkeeping is never read as the game's.
##
## `QA_215_TRACE=0` drops the extra columns (draw calls, primitives, nodes,
## process time) and leaves only the time, distance and place.
## `QA_215_NO_LANTERN=1` hides the zone's lantern lights after arrival, so a run
## says whether their first draw is the cost.

const DrawGroups := preload("res://world/qa_draw_groups.gd")
const SECONDS := 60.0
const WARMUP := 3.0
const FPS_FLOOR := 45.0
const MAXF := 16000
const SLOW_MS := 45.0

var trace := true
var hide_lanterns := false
var n := 0
var c_ms := PackedFloat64Array()
var c_t := PackedFloat64Array()
var c_walk := PackedFloat64Array()
var c_x := PackedFloat64Array()
var c_z := PackedFloat64Array()
var c_draw := PackedFloat64Array()
var c_prim := PackedFloat64Array()
var c_node := PackedFloat64Array()
var c_proc := PackedFloat64Array()
var c_yield := PackedFloat64Array()
var c_zone := PackedStringArray()
var charged := false
var yields := 0
var arrival_keys: Dictionary = {}
var corner_done := false
var light_nodes: Array[Node] = []


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the route probe needs a window")
		return
	trace = OS.get_environment("QA_215_TRACE") != "0"
	hide_lanterns = OS.get_environment("QA_215_NO_LANTERN") == "1"
	c_ms.resize(MAXF)
	c_t.resize(MAXF)
	c_walk.resize(MAXF)
	c_x.resize(MAXF)
	c_z.resize(MAXF)
	c_draw.resize(MAXF)
	c_prim.resize(MAXF)
	c_node.resize(MAXF)
	c_proc.resize(MAXF)
	c_yield.resize(MAXF)
	c_zone.resize(MAXF)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var want := OS.get_environment("QA_QUALITY").to_lower()
	if want in ["low", "medium", "high"]:
		game.hud.set_quality(want)
	root.size = Vector2i(1920, 1080)
	await _wait_control()
	var travel_from := Time.get_ticks_msec()
	if not await _go("words", true):
		_check(false, "the probe reaches the Words glade")
		return
	var hour = game.catalog.zones["words"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.8)
	print("W215_TRAVEL lost_island_to_control_ms=%d" % (Time.get_ticks_msec() - travel_from))
	print("QA_SAMPLE zone=words quality=%s window=%dx%d trace=%s no_lantern=%s" % [
		game.hud.quality, root.size.x, root.size.y, str(trace), str(hide_lanterns)])
	Engine.max_fps = 0
	_check(explorer.active, "The world is playing")
	_check(DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED, "Vsync is off for the sample")
	if trace:
		_collect_lights(game.island, light_nodes)
		print("W215_LIGHTS counted=%d" % light_nodes.size())
	if hide_lanterns:
		print("W215_LANTERNS hidden=%d" % _hide_dress_lights())
	# Diagnostic only: draw the corner view once before the timed walk. If the
	# stall disappears from the walk, its cost is first-draw work for that view.
	if OS.get_environment("QA_215_PREWARM") == "1":
		await _prewarm_corner()
	var hide_groups := OS.get_environment("QA_215_HIDE")
	if not hide_groups.is_empty():
		print("W215_HIDE groups=%s nodes=%d" % [hide_groups, DrawGroups.apply(game, hide_groups)])
	if OS.get_environment("QA_215_VARIANTS") == "1":
		arrival_keys = DrawGroups.variant_report(game, game.explorer.camera)
		print("W215_KEYS arrival=%d meshes=%d" % [int(arrival_keys["keys"]), int(arrival_keys["meshes"])])

	var ground: float = game.island._ground_at(0.0, 31.0)
	explorer.global_position = Vector3(0.0, ground + 0.05, 31.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, 1.0, 12.0))
	await _frames(20)
	_key(KEY_W, true)
	print("W215_START pos=(%.1f,%.1f) zone=%s nodes=%d lights_visible=%d" % [
		explorer.global_position.x, explorer.global_position.z, str(game.island.id),
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), _visible_lights()])

	var frames: Array[float] = []
	var buckets: Array = []
	var bucket_sum := 0.0
	var bucket_n := 0
	var last := Time.get_ticks_usec()
	var start := last
	var since_check := 0.0
	var previous := explorer.global_position
	var stall := 0.0
	var moved := 0.0
	var turn := 0.0
	var dodge := KEY_A
	var walked := 0.0
	var last_pos := explorer.global_position
	var census := 0.0
	while true:
		await process_frame
		var now := Time.get_ticks_usec()
		var delta := float(now - last) / 1000000.0
		last = now
		var elapsed := float(now - start) / 1000000.0
		var here := explorer.global_position
		walked += Vector2(here.x - last_pos.x, here.z - last_pos.z).length()
		last_pos = here
		if elapsed > WARMUP:
			frames.append(delta)
			bucket_sum += delta
			bucket_n += 1
		if n < MAXF and elapsed > WARMUP:
			c_ms[n] = delta
			c_t[n] = elapsed
			c_walk[n] = walked
			c_x[n] = here.x
			c_z[n] = here.z
			c_zone[n] = str(game.island.id)
			c_yield[n] = 1.0 if charged else 0.0
			if charged:
				yields += 1
			charged = false
			if trace:
				c_draw[n] = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
				c_prim[n] = Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
				c_node[n] = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
				c_proc[n] = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
			n += 1
		census += delta
		if trace and census >= 1.0:
			census = 0.0
			print("W215_S " + _state_line(elapsed, walked))
		since_check += delta
		if since_check >= 1.0:
			var step := Vector2(here.x - previous.x, here.z - previous.z).length()
			if elapsed > WARMUP:
				moved += step
				if step < 1.2:
					stall += 1.0
				if bucket_n > 0:
					buckets.append(1.0 / (bucket_sum / float(bucket_n)))
				bucket_sum = 0.0
				bucket_n = 0
				previous = here
			since_check = 0.0
			if elapsed > WARMUP and step < 1.2:
				charged = true
				_key(KEY_W, false)
				_key(dodge, true)
				await _frames(8)
				_key(dodge, false)
				dodge = KEY_D if dodge == KEY_A else KEY_A
				_key(KEY_W, true)
		if not corner_done and Vector2(here.x, here.z).length() > 32.0:
			corner_done = true
			if not arrival_keys.is_empty():
				await _report_new_keys(here)
		turn += delta
		if turn > 1.5:
			turn = 0.0
			_mouse_move(18.0, 0.0)
		# Stay in the glade: the rim is at about 40 m from the middle.
		if Vector2(here.x, here.z).length() > 34.0:
			_aim_at(Vector3(0.0, 1.0, 12.0))
		if elapsed > WARMUP + SECONDS:
			break
	_key(KEY_W, false)

	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	for value: float in frames:
		total += value
	var mean := total / maxf(float(frames.size()), 1.0)
	var worst: float = sorted[sorted.size() - 1]
	var below := 0
	for value: float in frames:
		if 1.0 / value < FPS_FLOOR:
			below += 1
	var slow_seconds := 0
	for value: float in buckets:
		if value < FPS_FLOOR:
			slow_seconds += 1
	print("WORDS_ROUTE zone=words window=%dx%d viewport=%dx%d frames=%d seconds=%.1f fps_min=%.1f fps_mean=%.1f below45=%d slow_seconds=%d of=%d ms_p95=%.1f ms_p99=%.1f ms_max=%.1f moved=%.1f creeps=%d" % [
		root.size.x, root.size.y, root.get_visible_rect().size.x, root.get_visible_rect().size.y,
		frames.size(), SECONDS, 1.0 / worst, 1.0 / mean, below, slow_seconds, buckets.size(),
		_pick(sorted, 0.95) * 1000.0, _pick(sorted, 0.99) * 1000.0, worst * 1000.0, moved, int(stall)])
	_report(worst, frames.size())
	_check(frames.size() > 2000, "The sample holds enough frames (%d)" % frames.size())
	_check(moved > 40.0, "The child travelled the zone (%.1f m)" % moved)


## The worst frames, and the frames either side of the worst one.
func _report(worst: float, frames: int) -> void:
	if n == 0:
		return
	var order := range(n)
	order.sort_custom(func(a, b): return c_ms[a] > c_ms[b])
	var top := mini(8, n)
	print("W215_SUM trace=%s rows=%d yields=%d slow_rows=%d ms_max=%.1f" % [
		str(trace), n, yields, _count_slow(), worst * 1000.0])
	for i in top:
		_row("W215_WORST%d" % (i + 1), order[i])
	print("W215_COLUMNS t=seconds walk=m zone place x,z pos ms frame draw prim nodes proc_ms yield=1 means the probe yielded frames in the frame before this one")
	for i in range(maxi(0, order[0] - 8), mini(n, order[0] + 9)):
		_row("W215_AROUND", i)
	print("W215_SPAN seconds_under_45=%d frames=%d worst_ms=%.1f" % [_slow_seconds(), frames, worst * 1000.0])


func _count_slow() -> int:
	var count := 0
	for i in n:
		if c_ms[i] * 1000.0 >= SLOW_MS:
			count += 1
	return count


func _slow_seconds() -> int:
	var count := 0
	var sum := 0.0
	var count_frames := 0
	for i in n:
		sum += c_ms[i]
		count_frames += 1
		if sum >= 1.0:
			if float(count_frames) / sum < FPS_FLOOR:
				count += 1
			sum = 0.0
			count_frames = 0
	return count


func _row(tag: String, i: int) -> void:
	print("%s t=%.3f walk=%.1f zone=%s pos=(%.1f,%.1f) ms=%.1f draw=%d prim=%d nodes=%d proc_ms=%.1f yield=%d" % [
		tag, c_t[i], c_walk[i], c_zone[i], c_x[i], c_z[i], c_ms[i] * 1000.0,
		int(c_draw[i]), int(c_prim[i]), int(c_node[i]), c_proc[i], int(c_yield[i])])


func _state_line(elapsed: float, walked: float) -> String:
	return "t=%.1f walk=%.1f zone=%s pos=(%.1f,%.1f) draw=%d prim=%d nodes=%d lights=%d mem_mb=%.1f proc_ms=%.1f phys_ms=%.1f" % [
		elapsed, walked, str(game.island.id),
		explorer.global_position.x, explorer.global_position.z,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), _visible_lights(),
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0]


func _collect_lights(node: Node, into: Array[Node]) -> void:
	if node is OmniLight3D or node is SpotLight3D or node is DirectionalLight3D:
		into.append(node)
	for child in node.get_children():
		_collect_lights(child, into)


func _visible_lights() -> int:
	if not trace:
		return -1
	var count := 0
	for node: Node in light_nodes:
		if is_instance_valid(node) and (node as Node3D).is_visible_in_tree():
			count += 1
	return count


func _hide_dress_lights() -> int:
	var dress: Node = game.island.words_dress
	if not is_instance_valid(dress):
		return 0
	var hidden := 0
	for node in dress.find_children("*", "OmniLight3D", true, false):
		(node as OmniLight3D).visible = false
		hidden += 1
	return hidden


## Draw the south-east corner's view of the glade once, before the sample, so a
## run says whether the mid-walk stall is that view's first draw.
func _prewarm_corner() -> void:
	var start := Time.get_ticks_msec()
	var keep := explorer.global_position
	var keep_yaw := explorer.rotation.y
	explorer.global_position = Vector3(16.0, game.island._ground_at(16.0, -30.3) + 0.05, -30.3)
	_aim_at(Vector3(0.0, 1.0, 12.0))
	for i in 6:
		await process_frame
	print("W215_PREWARM corner_ms=%d draw=%d prim=%d" % [
		Time.get_ticks_msec() - start,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))])
	explorer.global_position = keep
	explorer.rotation.y = keep_yaw
	for i in 4:
		await process_frame


## Names the material keys the far corner's view submits that the arrival view
## did not, which is the list a first-draw cost has to come from.
func _report_new_keys(here: Vector3) -> void:
	var seen: Dictionary = DrawGroups.variant_report(game, game.explorer.camera)
	var was: Array = arrival_keys["ranked"]
	var added: Array = []
	for entry: Array in (seen["ranked"] as Array):
		var found := false
		for row: Array in was:
			if str(row[1]) == str(entry[1]):
				found = true
				break
		if not found:
			added.append(entry)
	print("W215_KEYS corner=%d meshes=%d new=%d at=(%.1f,%.1f)" % [
		int(seen["keys"]), int(seen["meshes"]), added.size(), here.x, here.z])
	for row: Array in added:
		print("W215_NEW n=%d key=%s" % [int(row[0]), str(row[1])])


func _pick(sorted: Array, at: float) -> float:
	return float(sorted[int(round(at * float(sorted.size() - 1)))])
