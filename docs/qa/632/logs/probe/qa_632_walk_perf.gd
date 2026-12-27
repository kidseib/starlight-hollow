extends "qa_base.gd"

## Piece 632: walk frame time on a sealed build in three Meadow places that the
## 11.110 layer-128 camera occluders touch:
##   bridge  the pond bridge crossing line (near bank -> far bank -> back)
##   market  the bowed market lane past the market lantern spire and stalls
##   cove    the worn path through the Cove portal arch
##
## Same script, same routes, same speed, same camera for both builds.
## The child is moved along the fixed route at a fixed speed (no player input);
## the real chase camera follows and runs its own layer 1|128 casts every
## physics tick. Route XZ points come from qa_bridge_cross.gd, qa_372_market_check.gd
## (WALK_WP) and qa_627b_gaps.gd (COVE_ARCH_AT / COVE_PATH_PREV).
##
## Env: QA632_TAG (build label), QA632_CAP (on|off), QA632_LAPS (default 3),
##      QA632_WALK_S (default 10.0), QA632_COUNT (1 = run the occluder count pass),
##      QA632_OUT (output folder for the per-lap CSV files).
## Not a suite entry. Measurement only: no game code changes, no assertions.

const PLACES := ["bridge", "market", "cove"]
const WALK_WP := [
	Vector2(6.95, 1.35), Vector2(8.0, 2.35), Vector2(8.45, 3.4), Vector2(8.85, 4.55),
	Vector2(8.95, 5.65), Vector2(8.38, 6.85), Vector2(8.22, 8.05), Vector2(7.65, 9.25),
	Vector2(7.18, 10.25), Vector2(7.0, 10.85),
]
const COVE_ROUTE := [Vector2(-25.5, 1.40), Vector2(-30.0, 2.47)]
const SPEED := 2.5
const DWELL := 0.6
const FLOOR_OFFSET := 0.05
const FLOOR_MASK := 1
const FLOOR_MS := 1000.0 / 45.0
const ZONES := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]

var tag := "build"
var cap := "on"
var laps := 3
var walk_s := 10.0
var count_pass := false
var places: Array = PLACES.duplicate()
var out_root := ""
var world: MeadowWorld = null


func _initialize() -> void:
	super._initialize()
	var t := OS.get_environment("QA632_TAG")
	if not t.is_empty():
		tag = t
	var c := OS.get_environment("QA632_CAP").to_lower()
	if c == "off" or c == "on":
		cap = c
	var l := OS.get_environment("QA632_LAPS")
	if l.is_valid_int():
		laps = maxi(1, l.to_int())
	var w := OS.get_environment("QA632_WALK_S")
	if w.is_valid_float():
		walk_s = maxf(1.0, w.to_float())
	count_pass = OS.get_environment("QA632_COUNT") == "1"
	var pl := OS.get_environment("QA632_PLACES")
	if not pl.is_empty():
		if pl == "none":
			places = []
		else:
			places = Array(pl.split(",", false))
	out_root = OS.get_environment("QA632_OUT")
	if out_root.is_empty():
		out_root = out_dir


func _vsync_name(mode: int) -> String:
	match mode:
		DisplayServer.VSYNC_DISABLED:
			return "disabled"
		DisplayServer.VSYNC_ENABLED:
			return "enabled"
		DisplayServer.VSYNC_ADAPTIVE:
			return "adaptive"
		DisplayServer.VSYNC_MAILBOX:
			return "mailbox"
	return "other"


func _wait_veil() -> void:
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			return
		await process_frame


func _route(place: String) -> Array:
	match place:
		"bridge":
			var c := PondBridgeFrame.CENTRE
			var a := PondBridgeFrame.ALONG
			return [
				Vector2(c.x + a.x * 7.0, c.z + a.y * 7.0),
				Vector2(c.x + a.x * 1.0, c.z + a.y * 1.0),
				Vector2(c.x - a.x * 2.0, c.z - a.y * 2.0),
				Vector2(c.x - a.x * 6.0, c.z - a.y * 6.0),
			]
		"market":
			return WALK_WP.duplicate()
		"cove":
			return COVE_ROUTE.duplicate()
	return [Vector2.ZERO, Vector2.ZERO]


func _route_lengths(pts: Array) -> Array:
	var lens: Array = []
	var total := 0.0
	for i in pts.size():
		if i > 0:
			total += (pts[i] as Vector2).distance_to(pts[i - 1])
		lens.append(total)
	return [lens, total]


func _pt_at(pts: Array, lens: Array, s: float) -> Vector2:
	if s <= 0.0:
		return pts[0]
	var total: float = lens[lens.size() - 1]
	if s >= total:
		return pts[pts.size() - 1]
	for i in range(1, pts.size()):
		if s <= float(lens[i]):
			var a: Vector2 = pts[i - 1]
			var b: Vector2 = pts[i]
			var seg: float = maxf(float(lens[i]) - float(lens[i - 1]), 0.0001)
			return a.lerp(b, (s - float(lens[i - 1])) / seg)
	return pts[pts.size() - 1]


func _dir_at(pts: Array, lens: Array, s: float, dir: float) -> Vector2:
	var d := Vector2.ZERO
	var total: float = lens[lens.size() - 1]
	if s <= 0.0:
		d = (pts[1] as Vector2) - (pts[0] as Vector2)
	elif s >= total:
		d = (pts[pts.size() - 1] as Vector2) - (pts[pts.size() - 2] as Vector2)
	else:
		for i in range(1, pts.size()):
			if s <= float(lens[i]):
				d = (pts[i] as Vector2) - (pts[i - 1] as Vector2)
				break
	d = d.normalized() * dir
	return d


func _pose(pts: Array, lens: Array, total: float, leg_time: float, t: float) -> Dictionary:
	var cycle := 2.0 * leg_time + 2.0 * DWELL
	var tc := fposmod(t, cycle)
	var s := 0.0
	var dir := 1.0
	var turning := false
	var turn := 0.0
	if tc < leg_time:
		s = SPEED * tc
	elif tc < leg_time + DWELL:
		s = total
		turning = true
		turn = PI * (tc - leg_time) / DWELL
	elif tc < 2.0 * leg_time + DWELL:
		s = total - SPEED * (tc - leg_time - DWELL)
		dir = -1.0
	else:
		s = 0.0
		turning = true
		turn = PI * (tc - 2.0 * leg_time - DWELL) / DWELL
	var fwd := _dir_at(pts, lens, s, dir)
	var yaw := atan2(-fwd.x, -fwd.y)
	if turning:
		yaw += turn
	return {"p": _pt_at(pts, lens, s), "yaw": yaw}


func _floor_y(x: float, z: float, prev_y: float) -> float:
	var space := explorer.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(
		Vector3(x, prev_y + 0.9, z), Vector3(x, prev_y - 3.0, z), FLOOR_MASK, [explorer.get_rid()])
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return prev_y
	return float(hit.position.y)


func _apply_pose(place: String, pts: Array, lens: Array, total: float, leg_time: float, t: float, prev_y: float) -> float:
	var pose := _pose(pts, lens, total, leg_time, t)
	var p2: Vector2 = pose.p
	var fy := _floor_y(p2.x, p2.y, prev_y)
	explorer.global_position = Vector3(p2.x, fy + FLOOR_OFFSET, p2.y)
	explorer.rotation.y = float(pose.yaw)
	explorer.look_pitch = 0.0
	return fy


func _pick(sorted_ms: Array[float], at: float) -> float:
	return float(sorted_ms[int(round(at * float(sorted_ms.size() - 1)))])


func _lap(place: String, lap_i: int, pts: Array, warm_only := false) -> void:
	_ensure_playing()
	var rl := _route_lengths(pts)
	var lens: Array = rl[0]
	var total: float = rl[1]
	var leg_time: float = total / SPEED
	var start2: Vector2 = pts[0]
	var y0: float = float(world.height_at(start2.x, start2.y)) + 0.1
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(start2.x, y0, start2.y)
	var pose0 := _pose(pts, lens, total, leg_time, 0.0)
	explorer.rotation.y = float(pose0.yaw)
	explorer.look_pitch = 0.0
	await _seconds(0.8)
	_ensure_playing()
	if warm_only:
		var w0 := Time.get_ticks_usec()
		var pyw := explorer.global_position.y
		while float(Time.get_ticks_usec() - w0) / 1000000.0 < walk_s * 0.15:
			var tw := float(Time.get_ticks_usec() - w0) / 1000000.0
			pyw = _apply_pose(place, pts, lens, total, leg_time, tw, pyw)
			await process_frame
		return
	var rows: Array[String] = ["frame,t_s,dt_ms,draws,objects,x,y,z,focus,vsync,max_fps"]
	var dts: Array[float] = []
	var times: Array[float] = []
	var draws_sum := 0.0
	var draws_max := 0
	var objs_sum := 0.0
	var objs_max := 0
	var unfocused := 0
	var zone_bad := ""
	var worst_ms := 0.0
	var worst_at := 0.0
	var prev_y := explorer.global_position.y
	var start := Time.get_ticks_usec()
	var lap_start_ms := int(Time.get_unix_time_from_system() * 1000.0)
	var lap_first_frame_ms := 0
	var last := start
	var frame := 0
	while true:
		var now0 := Time.get_ticks_usec()
		var t0 := float(now0 - start) / 1000000.0
		if t0 >= walk_s:
			break
		prev_y = _apply_pose(place, pts, lens, total, leg_time, t0, prev_y)
		explorer.velocity = Vector3.ZERO
		if is_instance_valid(game.island) and game.island.id != "meadow":
			zone_bad = str(game.island.id)
		await process_frame
		var now := Time.get_ticks_usec()
		var dt := float(now - last) / 1000000.0
		if frame == 0:
			lap_first_frame_ms = int(Time.get_unix_time_from_system() * 1000.0) - int(round(dt * 1000.0))
		last = now
		frame += 1
		var t := float(now - start) / 1000000.0
		var ms := dt * 1000.0
		var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var objs := int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
		var focus := DisplayServer.window_is_focused()
		var vs := DisplayServer.window_get_vsync_mode()
		var pos: Vector3 = explorer.global_position
		dts.append(dt)
		times.append(t)
		draws_sum += draws
		objs_sum += objs
		draws_max = maxi(draws_max, draws)
		objs_max = maxi(objs_max, objs)
		if not focus:
			unfocused += 1
		if ms > worst_ms:
			worst_ms = ms
			worst_at = t
		rows.append("%d,%.4f,%.3f,%d,%d,%.3f,%.3f,%.3f,%s,%d,%d" % [
			frame, t, ms, draws, objs, pos.x, pos.y, pos.z, str(focus), vs, Engine.max_fps,
		])
	var n := dts.size()
	var csv := out_root.path_join("%s-%s-%s-lap%d.csv" % [tag, cap, place, lap_i])
	var file := FileAccess.open(csv, FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(rows) + "\n")
		file.close()
	var sorted_ms: Array[float] = []
	for value: float in dts:
		sorted_ms.append(value * 1000.0)
	sorted_ms.sort()
	var mean_ms := 0.0
	var over22 := 0
	var over33 := 0
	var over50 := 0
	for value: float in dts:
		var m := value * 1000.0
		mean_ms += m
		if m > FLOOR_MS:
			over22 += 1
		if m > 33.333:
			over33 += 1
		if m > 50.0:
			over50 += 1
	mean_ms /= maxf(float(n), 1.0)
	var median_ms := _pick(sorted_ms, 0.5)
	var p99_ms := _pick(sorted_ms, 0.99)
	var window_s := times[n - 1] if n > 0 else 0.0
	var vs := DisplayServer.window_get_vsync_mode()
	var endp: Vector3 = explorer.global_position
	var lap_end_ms := int(Time.get_unix_time_from_system() * 1000.0)
	print("P632 LAP tag=%s cap=%s place=%s lap=%d frames=%d window_s=%.2f mean_fps=%.2f median_fps=%.2f median_ms=%.3f p99_ms=%.3f low1_fps=%.2f worst_ms=%.3f worst_at_s=%.2f over22=%d over33=%d over50=%d draws=%.0f draws_max=%d objects=%.0f objects_max=%d vsync=%d(%s) max_fps=%d refresh=%.1f unfocused=%d t_start_ms=%d t_end_ms=%d end=(%.2f,%.2f,%.3f) zone=%s" % [
		tag, cap, place, lap_i, n, window_s, float(n) / maxf(window_s, 0.0001),
		1000.0 / maxf(median_ms, 0.0001), median_ms, p99_ms,
		1000.0 / maxf(p99_ms, 0.0001), worst_ms, worst_at, over22, over33, over50,
		draws_sum / maxf(float(n), 1.0), draws_max, objs_sum / maxf(float(n), 1.0), objs_max,
		vs, _vsync_name(vs), Engine.max_fps, DisplayServer.screen_get_refresh_rate(),
		unfocused, lap_first_frame_ms, lap_end_ms, endp.x, endp.y, endp.z, zone_bad if not zone_bad.is_empty() else "meadow",
	])


func _count_occluders() -> Dictionary:
	var res := {"bodies": 0, "layer128": 0, "layer128_all": 0, "shapes": 0, "tris": 0}
	var stack: Array = [game]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is CollisionObject3D:
			var co := cur as CollisionObject3D
			if (co.collision_layer & 128) != 0:
				res["layer128_all"] = int(res["layer128_all"]) + 1
			if co.collision_layer == 128:
				res["layer128"] = int(res["layer128"]) + 1
			if co.has_meta("camera_occluder"):
				res["bodies"] = int(res["bodies"]) + 1
				for ch in co.get_children():
					var cs := ch as CollisionShape3D
					if cs != null and cs.shape != null:
						res["shapes"] = int(res["shapes"]) + 1
						if cs.shape is ConcavePolygonShape3D:
							var faces := (cs.shape as ConcavePolygonShape3D).get_faces()
							res["tris"] = int(res["tris"]) + faces.size() / 3
		for ch in cur.get_children():
			stack.append(ch)
	return res


func _count_pass_run() -> void:
	for zone in ZONES:
		if not is_instance_valid(game.island) or game.island.id != zone:
			if not await _go(zone):
				print("P632 OCC zone=%s travel_failed" % zone)
				continue
		await _seconds(0.9)
		var c := _count_occluders()
		var bodies := int(c["bodies"])
		print("P632 OCC zone=%s camera_bodies=%d layer128_now=%d layer128_all=%d shapes=%d tris=%d physics_active=%d" % [
			zone, bodies, int(c["layer128"]), int(c["layer128_all"]), int(c["shapes"]), int(c["tris"]),
			int(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)),
		])


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the 632 walk probe needs a window")
		return
	await _skip_cinematic()
	await _wait_control()
	await _wait_veil()
	await _seconds(1.0)
	if cap == "off":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
	var frames := root.find_children("*", "MeadowWorld", true, false)
	world = frames[0] as MeadowWorld if frames.size() > 0 else null
	if world == null:
		_check(false, "the 632 walk probe found the Meadow world")
		return
	print("P632 SETUP tag=%s cap=%s version=%s engine=%s adapter=%s window=%dx%d root=%dx%d refresh=%.1f vsync=%d(%s) max_fps=%d focus=%s quality=%s zone=%s walk_s=%.1f speed=%.2f laps=%d count=%s" % [
		tag, cap, str(ProjectSettings.get_setting("application/config/version", "?")),
		Engine.get_version_info().string, RenderingServer.get_video_adapter_name(),
		DisplayServer.window_get_size().x, DisplayServer.window_get_size().y, root.size.x, root.size.y,
		DisplayServer.screen_get_refresh_rate(), DisplayServer.window_get_vsync_mode(),
		_vsync_name(DisplayServer.window_get_vsync_mode()), Engine.max_fps,
		str(DisplayServer.window_is_focused()), game.hud.quality,
		game.island.id if is_instance_valid(game.island) else "?",
		walk_s, SPEED, laps, str(count_pass),
	])
	# Brief: the first 3 seconds after control are shader/texture warm-up; not measured.
	await _seconds(3.0)
	if count_pass:
		if game.island.id != "meadow":
			await _go("meadow")
		else:
			await _count_pass_run()
		if not await _go("meadow"):
			_check(false, "the 632 walk probe returned to the Meadow")
			return
		await _seconds(1.2)
	for place in places:
		# pre-warm the route views once, not recorded
		await _lap(place, 0, _route(place), true)
		await _seconds(0.35)
		for i in range(1, laps + 1):
			await _lap(place, i, _route(place))
			await _seconds(0.35)
	_check(explorer.active, "The world is playing at the end of the 632 walk probe")
	_complete()
