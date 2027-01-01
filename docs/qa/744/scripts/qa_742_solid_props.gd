extends "res://tools/qa/qa_base.gd"

## Piece 742 probe: solid props. The raised hoop (Grove roll stand), the perch
## rail and vane (Falls), and the six Hollow orb seats and stems.
##
## Modes (STARLIGHT_QA_742_MODE):
##   walk   (default; the suite entry, headless or windowed): walks the child
##          straight into every prop from several directions, walks past each at
##          0.5 m and 1.5 m, checks the hoop jump and landing, and sweeps the
##          chase camera and the first-person eye around the props.
##   pins   (windowed): Hollow pins (bodies, occluders, lights, shadow casters,
##          moon solids, dress batches) and the five view draw/tris numbers.
##   stills (windowed): one still each for the hoop, the perch and seat 0.
## Env STARLIGHT_QA_742_STATE = before | after (label; "after" expects the new
##   solids, so the walk checks fail on the before tree on purpose).
## Args: <out dir>.

const PERCH := Vector2(14.0, 24.0)
const HEIGHT := 6.4
const WISH := Vector2(0.0, 8.7)
const HOLLOW_RING_R := 7.3
const LIGHT_ANGLES := [0.0, 40.0, 180.0, 220.0, 300.0, 340.0]
const SEAT_R := 0.16
const SEAT_H := 0.05
const SEAT_Y := 0.165
const STEM_R := 0.035
const STEM_H := 0.51
const STEM_Y := 0.44
const RAIL_AT := 1.74
const VANE_XZ := Vector2(1.5, 1.5)
const ROD_R := 0.045
const VIEWS := [
	["hollow-arrival", 0.0, 32.5, 0.0, 1.4, 20.0],
	["hollow-mid", 0.0, 18.0, 6.0, 1.2, 23.0],
	["hollow-observatory", 5.4, 26.2, 10.0, 1.2, 23.0],
	["hollow-wishing", 0.0, 15.5, 0.0, 0.9, 8.7],
	["hollow-path", -2.2, 26.5, -2.8, 0.8, 13.0],
]

var state := "after"
var mode := "walk"
var cap_y := 0.0


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	state = OS.get_environment("STARLIGHT_QA_742_STATE")
	if state.is_empty():
		state = "after"
	mode = OS.get_environment("STARLIGHT_QA_742_MODE")
	if mode.is_empty():
		mode = "walk"
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_play()
		await _frames(2)
	_play()
	await _seconds(0.4)
	game.hud.visible = false
	await _frames(6)
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(4)
	print("QA742 window state=%s mode=%s display=%s image=%dx%d version=%s" % [
		state, mode, DisplayServer.get_name(), root.get_texture().get_width(),
		root.get_texture().get_height(), str(ProjectSettings.get_setting("application/config/version", "?"))])
	if mode == "stills":
		await _stills742()
	elif mode == "pins":
		await _pins742()
	else:
		await _walk742()
	_check(true, "742 probe mode %s finished" % mode)
	_complete()


func _play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _wait_island(id: String) -> void:
	var until := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == id and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	_play()
	game.hud.visible = false


func _to_zone(id: String) -> bool:
	if is_instance_valid(game.island) and game.island.id == id:
		return true
	game._load_island(id)
	await _wait_island(id)
	return is_instance_valid(game.island) and game.island.id == id


func _gy(island, x: float, z: float) -> float:
	var h := float(island._terrain_height(x, z))
	if not is_finite(h) or h == INF:
		h = float(island._ground_at(x, z))
	return h


func _yaw_from(from: Vector3, to: Vector3) -> float:
	return atan2(-(to.x - from.x), -(to.z - from.z))


## Hold W for up to `frames` physics frames on a fixed yaw (or with w_key false
## jump at `jump_at`, Space held through the air). Stops early when the flat
## distance to `stop_at` is <= 0.08. Tracks the closest flat approach to `ref`
## and, with an island, the max height above the ground (hover: collider lift,
## not terrain slope).
func _walk(frames: int, yaw: float, ref: Vector3, w_key := true, jump_at := -1, stop_at := Vector3.ZERO, island = null, need_stop := false) -> Dictionary:
	_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.rotation.y = yaw
	explorer.look_pitch = 0.0
	explorer.gliding = false
	explorer.jump_hold = false
	await _frames(2)
	var start: Vector3 = explorer.global_position
	var ymin := start.y
	var ymax := start.y
	var dmin := Vector2(start.x - ref.x, start.z - ref.z).length()
	var hover := 0.0
	if island != null:
		hover = start.y - (_gy(island, start.x, start.z) + 0.02)
	var moved := 0.0
	var prev := start
	var hit_end := false
	if w_key:
		_key(KEY_W, true)
	if jump_at >= 0:
		_key(KEY_SPACE, true)
	for i in frames:
		if jump_at >= 0 and explorer.velocity.y < 0.0 and Input.is_action_pressed("jump"):
			# Release at the apex: holding jump while falling starts a glide.
			_key(KEY_SPACE, false)
		await physics_frame
		var p: Vector3 = explorer.global_position
		ymin = minf(ymin, p.y)
		ymax = maxf(ymax, p.y)
		var d := Vector2(p.x - ref.x, p.z - ref.z).length()
		dmin = minf(dmin, d)
		if island != null:
			hover = maxf(hover, p.y - (_gy(island, p.x, p.z) + 0.02))
		moved += Vector2(p.x - prev.x, p.z - prev.z).length()
		prev = p
		if need_stop and Vector2(p.x - stop_at.x, p.z - stop_at.z).length() <= 0.08:
			hit_end = true
			break
	if w_key:
		_key(KEY_W, false)
		Input.action_release("forward")
	if jump_at >= 0:
		_key(KEY_SPACE, false)
	await _frames(12)
	var end: Vector3 = explorer.global_position
	return {"start": start, "end": end, "ymin": ymin, "ymax": ymax, "dmin": dmin, "moved": moved, "hover": hover, "hit_end": hit_end}


func _place(px: float, py: float, pz: float, yaw: float) -> void:
	_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(px, py, pz)
	explorer.rotation.y = yaw
	explorer.look_pitch = 0.0
	explorer.gliding = false
	explorer.jump_hold = false
	await _frames(12)


func _drop(px: float, py: float, pz: float, frames: int) -> Dictionary:
	_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(px, py, pz)
	explorer.gliding = false
	explorer.jump_hold = false
	await _frames(1)
	var start: Vector3 = explorer.global_position
	var ymin := start.y
	var ymax := start.y
	for i in frames:
		await physics_frame
		ymin = minf(ymin, explorer.global_position.y)
		ymax = maxf(ymax, explorer.global_position.y)
	return {"start": start, "end": explorer.global_position, "ymin": ymin, "ymax": ymax}


## A walk past a prop: place at start, hold W until the flat distance to the
## target is <= 0.08, release, let her slide to a stop. Returns short (m short of
## the target along the path), lateral drift, rise, hover, cap offset, end.
func _go_past(label: String, sx: float, sy: float, sz: float, tx: float, tz: float, ref: Vector3, island, cap: bool) -> Dictionary:
	var yaw := _yaw_from(Vector3(sx, 0, sz), Vector3(tx, 0, tz))
	await _place(sx, sy, sz, yaw)
	var r := await _walk(110, yaw, ref, true, -1, Vector3(tx, 0, tz), null if cap else island, true)
	var e: Vector3 = r["end"]
	var path := Vector3(tx - sx, 0, tz - sz)
	var plen := path.length()
	var dir := path / plen
	var rel := Vector3(e.x - sx, 0, e.z - sz)
	var along := rel.dot(dir)
	var short: float = maxf(0.0, plen - along)
	var lateral := (rel - dir * along).length()
	print("QA742 %s path=%.2f start=(%.2f,%.2f,%.2f) target=(%.2f,%.2f) end=(%.2f,%.2f,%.2f) along=%.3f short=%.3f lateral=%.3f rise=%.3f hover=%.3f end_above_ground=%.3f cap_off=%.3f moved=%.2f hit_end=%s" % [
		label, plen, (r["start"] as Vector3).x, (r["start"] as Vector3).y, (r["start"] as Vector3).z, tx, tz,
		e.x, e.y, e.z, along, short, lateral, float(r["ymax"]) - float((r["start"] as Vector3).y), float(r["hover"]),
		absf(e.y - (_gy(island, e.x, e.z) + 0.02)), absf(e.y - cap_y), float(r["moved"]), str(r["hit_end"])])
	r["short"] = short
	r["lateral"] = lateral
	r["rise"] = float(r["ymax"]) - float((r["start"] as Vector3).y)
	r["end_above_ground"] = absf(e.y - (_gy(island, e.x, e.z) + 0.02))
	r["cap_off"] = absf(e.y - cap_y)
	return r


# --- walks ------------------------------------------------------------------


func _walk742() -> void:
	await _grove742()
	await _falls742()
	await _hollow742()


func _grove742() -> void:
	_check(await _to_zone("grove"), "742 loaded Grove (%s)" % str(game.island.id if is_instance_valid(game.island) else "none"))
	var island = game.island
	var stand = get_first_node_in_group("roll_stands")
	_check(stand != null, "742 found the Grove roll stand")
	if stand == null:
		return
	_play()
	var R: Vector3 = stand.ring_at
	var F: Vector3 = stand.from_at
	var gy: float = _gy(island, R.x, R.z)
	print("QA742 hoop stand ring_at=(%.3f,%.3f,%.3f) from_at=(%.3f,%.3f,%.3f) ground_at_ring=%.3f lit=%s homed=%s" % [
		R.x, R.y, R.z, F.x, F.y, F.z, gy, str(stand.lit), str(stand.homed)])
	var dirs := [
		["hoop_n", Vector2(0.0, 2.0)],
		["hoop_s", Vector2(0.0, -2.0)],
		["hoop_e", Vector2(2.0, 0.0)],
		["hoop_ne", Vector2(1.5, 1.5)],
	]
	for d: Array in dirs:
		var off: Vector2 = d[1]
		var sx: float = R.x + off.x
		var sz: float = R.z + off.y
		var gy0: float = _gy(island, sx, sz)
		var yaw := _yaw_from(Vector3(sx, 0, sz), Vector3(R.x, 0, R.z))
		await _place(sx, gy0 + 0.06, sz, yaw)
		var r := await _walk(80, yaw, R, true, -1, Vector3(R.x, 0, R.z), island, true)
		var end: Vector3 = r["end"]
		var through: bool = float(r["dmin"]) < 0.5
		print("QA742 %s start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) flat_min=%.3f flat_end=%.2f hover=%.3f end_above_ground=%.3f moved=%.2f hit_end=%s through=%s" % [
			String(d[0]), (r["start"] as Vector3).x, (r["start"] as Vector3).y, (r["start"] as Vector3).z,
			end.x, end.y, end.z, float(r["dmin"]), Vector2(end.x - R.x, end.z - R.z).length(), float(r["hover"]),
			absf(end.y - (_gy(island, end.x, end.z) + 0.02)), float(r["moved"]), str(r["hit_end"]), str(through)])
		_check(not through, "742 %s: the child is stopped before the hoop (closest flat approach %.3f m from the ring axis)" % [String(d[0]), float(r["dmin"])])
		# 744: gap from the stop to the 0.84 m visible base ring outer edge (the
		# 0.33 m capsule radius is already inside flat_min: 0.84 + 0.33 = 1.170).
		var gap: float = float(r["dmin"]) - 0.84 - 0.33
		print("QA742 %s walk_in gap=%.3f m to the visible base ring (stop %.3f m from the axis)" % [String(d[0]), gap, float(r["dmin"])])
		_check(float(r["dmin"]) >= 1.0 and float(r["dmin"]) <= 1.30, "744 %s walk-in: the hoop base and posts stop the child at %.3f m from the ring axis (gap %.3f m to the 0.84 m base ring)" % [String(d[0]), float(r["dmin"]), gap])
		_check(float(r["hover"]) <= 0.12, "742 %s: the new hoop, posts and base ring do not push the child up (max lift over the ground %.3f m)" % [String(d[0]), float(r["hover"])])
		_check(absf(end.y - (_gy(island, end.x, end.z) + 0.02)) <= 0.15, "742 %s: the child ends on the ground (%.3f m above it)" % [String(d[0]), absf(end.y - (_gy(island, end.x, end.z) + 0.02))])
	# Walk past the hoop at 0.5 m and 1.5 m beyond its visible outer edge (0.92 m).
	for off_m: float in [0.5, 1.5]:
		var lat: float = 0.92 + off_m
		var sx2: float = R.x + lat
		var sz2: float = R.z + 1.3
		var gy2: float = _gy(island, sx2, sz2)
		var r2 := await _go_past("hoop_past_%03d" % int(off_m * 100.0), sx2, gy2 + 0.06, sz2, sx2, R.z - 1.3, R, island, false)
		_check(float(r2["short"]) <= 0.40 and float(r2["lateral"]) <= 0.40, "742 hoop past at %.1f m: the child walks the whole 3.6 m path (%.3f m short, %.3f m drift)" % [off_m, float(r2["short"]), float(r2["lateral"])])
		_check(float(r2["rise"]) <= 0.12 and float(r2["hover"]) <= 0.12, "742 hoop past at %.1f m: no upward push (rise %.3f, lift over ground %.3f)" % [off_m, float(r2["rise"]), float(r2["hover"])])
		_check(float(r2["end_above_ground"]) <= 0.15, "742 hoop past at %.1f m: the child stays on the ground (%.3f m above)" % [off_m, float(r2["end_above_ground"])])
	# Jump straight up through the hoop's hole from the ring centre (unlit hoop,
	# the tighter hole: inner 0.64 m, capsule radius 0.33 m).
	await _place(R.x, gy + 0.06, R.z, 0.0)
	await _frames(10)
	var jc := await _walk(90, 0.0, R, false, 2, Vector3.ZERO, null, false)
	var rise_c: float = float(jc["ymax"]) - float((jc["start"] as Vector3).y)
	var e3: Vector3 = jc["end"]
	var flat_e3: float = Vector2(e3.x - R.x, e3.z - R.z).length()
	print("QA742 hoop_jump_hole start=(%.2f,%.2f,%.2f) peak_y=%.3f rise=%.3f end=(%.2f,%.2f,%.2f) flat_end=%.3f end_above_ground=%.3f" % [
		(jc["start"] as Vector3).x, (jc["start"] as Vector3).y, (jc["start"] as Vector3).z, float(jc["ymax"]), rise_c,
		e3.x, e3.y, e3.z, flat_e3, absf(e3.y - (_gy(island, e3.x, e3.z) + 0.02))])
	_check(rise_c >= 1.45, "742 hoop jump through the hole from the ring centre rises the full jump (%.3f m)" % rise_c)
	_check(flat_e3 <= 0.45 and absf(e3.y - (_gy(island, e3.x, e3.z) + 0.02)) <= 0.15,
		"742 hoop jump through the hole lands back in the base ring (flat %.3f, %.3f m above ground)" % [flat_e3, absf(e3.y - (_gy(island, e3.x, e3.z) + 0.02))])
	# Running W+Space from 2.2 m north of the ring (the 699 test).
	var sz4: float = R.z + 2.2
	var yaw4 := _yaw_from(Vector3(R.x, 0, sz4), Vector3(R.x, 0, R.z))
	await _place(R.x, _gy(island, R.x, sz4) + 0.06, sz4, yaw4)
	var r4 := await _walk(100, yaw4, R, true, 0, Vector3.ZERO, null, false)
	var e4: Vector3 = r4["end"]
	var rise4: float = float(r4["ymax"]) - float((r4["start"] as Vector3).y)
	print("QA742 hoop_run_jump_220 start=(%.2f,%.2f,%.2f) peak_y=%.3f rise=%.3f end=(%.2f,%.2f,%.2f) flat_min=%.3f far_side=%s" % [
		(r4["start"] as Vector3).x, (r4["start"] as Vector3).y, (r4["start"] as Vector3).z, float(r4["ymax"]), rise4,
		e4.x, e4.y, e4.z, float(r4["dmin"]), str(e4.z < R.z - 0.3)])
	_check(not (e4.z < R.z - 0.3), "742 hoop running jump from 2.2 m does not pass through the hoop to the far side (end z %.2f vs ring z %.2f)" % [e4.z, R.z])
	# --- 744: the base ring must never enclose the child (743 audit cage) ---
	# 1. East take-off scan, the same 16 cases the 743 audit ran: 11 distances
	# 2.0..3.6 m with W + Space from frame 0, and 5 cases from 3.0 m with a jump
	# delay of 0/4/8/12/16 frames. W is held for 150 frames, then 12 settle
	# frames. inside = end flat distance < 0.58 m (the audit's inside_base_ring
	# bar). Every inside end is then walked + jumped out (NW, 135 deg, 140
	# frames): trapped = still inside after that. The check passes only when no
	# landing is trapped (free from the ring).
	var inside_count := 0
	var scan_inside_ends: Array = []
	for dist_m: float in [2.0, 2.2, 2.4, 2.5, 2.6, 2.7, 2.8, 3.0, 3.2, 3.4, 3.6]:
		var sx6: float = R.x + dist_m
		var gy6: float = _gy(island, sx6, R.z)
		var yaw6 := _yaw_from(Vector3(sx6, 0, R.z), Vector3(R.x, 0, R.z))
		await _place(sx6, gy6 + 0.06, R.z, yaw6)
		var r6 := await _walk(150, yaw6, R, true, 0, Vector3.ZERO, island, false)
		var e6b: Vector3 = r6["end"]
		var flat6b: float = Vector2(e6b.x - R.x, e6b.z - R.z).length()
		var in6: bool = flat6b < 0.58
		if in6:
			inside_count += 1
			scan_inside_ends.append(e6b)
		print("QA742 hoop_scan_e dist=%.2f start=(%.2f,%.2f,%.2f) peak_y=%.3f end=(%.2f,%.2f,%.2f) flat_end=%.3f inside=%s" % [
			dist_m, sx6, gy6 + 0.06, R.z, float(r6["ymax"]), e6b.x, e6b.y, e6b.z, flat6b, str(in6)])
	for delay: int in [0, 4, 8, 12, 16]:
		var sx7: float = R.x + 3.0
		var gy7: float = _gy(island, sx7, R.z)
		var yaw7 := _yaw_from(Vector3(sx7, 0, R.z), Vector3(R.x, 0, R.z))
		await _place(sx7, gy7 + 0.06, R.z, yaw7)
		_key(KEY_W, true)
		for k in delay:
			await physics_frame
		_key(KEY_SPACE, true)
		Input.action_press("jump")
		for k in 130:
			if explorer.velocity.y < 0.0 and Input.is_action_pressed("jump"):
				_key(KEY_SPACE, false)
			await physics_frame
		_key(KEY_W, false)
		_key(KEY_SPACE, false)
		Input.action_release("forward")
		Input.action_release("jump")
		await _frames(12)
		var e7: Vector3 = explorer.global_position
		var flat7: float = Vector2(e7.x - R.x, e7.z - R.z).length()
		var in7: bool = flat7 < 0.58
		if in7:
			inside_count += 1
			scan_inside_ends.append(e7)
		print("QA742 hoop_scan_e_300 delay=%d start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) flat_end=%.3f inside=%s" % [
			delay, sx7, gy7 + 0.06, R.z, e7.x, e7.y, e7.z, flat7, str(in7)])
	var trapped := 0
	var escape_dirs2 := Vector2(-1.0, 1.0).normalized()
	var yaw_esc := _yaw_from(Vector3(R.x, 0, R.z), Vector3(R.x + escape_dirs2.x, 0, R.z + escape_dirs2.y))
	for ie: Vector3 in scan_inside_ends:
		await _place(ie.x, ie.y, ie.z, yaw_esc)
		var re := await _walk(140, yaw_esc, R, true, 0, Vector3.ZERO, island, false)
		var ee: Vector3 = re["end"]
		var fe := Vector2(ee.x - R.x, ee.z - R.z).length()
		var out_e: bool = fe > 1.00
		if not out_e:
			trapped += 1
		print("QA742 hoop_scan_e_followup start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) flat=%.3f out=%s" % [ie.x, ie.y, ie.z, ee.x, ee.y, ee.z, fe, str(out_e)])
	print("QA742 hoop_scan_e summary inside_landings=%d of 16 trapped=%d free_inside=%d" % [inside_count, trapped, inside_count - trapped])
	_check(trapped == 0, "744 hoop east take-off scan: no run that ends inside the base ring is trapped (16 take-offs: %d end inside the footprint, %d leave in the follow-up, %d trapped)" % [inside_count, inside_count - trapped, trapped])
	# 2. Inside escape: put the child inside the ring footprint at the ring
	# centre, then walk + jump 140 frames in each of 8 directions. An end state
	# is enclosed when it is still inside the footprint (flat < 0.58 m); an
	# escape ends outside the ring (flat > 1.00 m, on the ground). The check
	# passes only when she can leave (the ring has no closed pocket).
	var escapes := 0
	var inside_ends := 0
	var best_flat := 0.0
	for k in 8:
		var ang8 := TAU * float(k) / 8.0
		var dir8 := Vector2(cos(ang8), sin(ang8))
		var yaw8 := _yaw_from(Vector3(R.x, 0, R.z), Vector3(R.x + dir8.x, 0, R.z + dir8.y))
		await _place(R.x, gy + 0.06, R.z, yaw8)
		var r8 := await _walk(140, yaw8, R, true, 0, Vector3.ZERO, island, false)
		var e8: Vector3 = r8["end"]
		var flat8: float = Vector2(e8.x - R.x, e8.z - R.z).length()
		var out8: bool = flat8 > 1.00 and absf(e8.y - (_gy(island, e8.x, e8.z) + 0.02)) <= 0.15
		var enc8: bool = flat8 < 0.58
		if out8:
			escapes += 1
		if enc8:
			inside_ends += 1
		best_flat = maxf(best_flat, flat8)
		print("QA742 hoop_escape dir=%d end=(%.2f,%.2f,%.2f) flat=%.3f peak_y=%.3f enclosed_end=%s escaped=%s" % [
			k, e8.x, e8.y, e8.z, flat8, float(r8["ymax"]), str(enc8), str(out8)])
	print("QA742 hoop_escape summary escape_dirs=%d of 8 best_flat=%.3f end_states_inside=%d trapped=%s" % [
		escapes, best_flat, inside_ends, str(escapes == 0)])
	_check(escapes >= 1 and best_flat > 1.00, "744 hoop inside escape: the child placed inside the ring footprint walks and jumps out (%d of 8 directions escape, best flat %.3f m, %d end states still inside the footprint)" % [escapes, best_flat, inside_ends])
	# Drop onto the hoop from 0.75 m above its band (landing on the hoop, unlit).
	var land_x: float = R.x + 0.78
	var hoop_top: float = R.y + 1.88
	var dr := await _drop(land_x, hoop_top + 0.75, R.z, 70)
	var e5: Vector3 = dr["end"]
	var flat5: float = Vector2(e5.x - R.x, e5.z - R.z).length()
	var on_hoop: bool = absf(e5.y - (hoop_top + 0.02)) <= 0.15 and absf(flat5 - 0.78) <= 0.35
	print("QA742 hoop_land_unlit start_y=%.3f hoop_top=%.3f end=(%.2f,%.2f,%.2f) flat=%.3f on_hoop=%s" % [
		(dr["start"] as Vector3).y, hoop_top, e5.x, e5.y, e5.z, flat5, str(on_hoop)])
	_check(on_hoop, 		"742 hoop landing: the child dropped above the hoop band lands on the hoop top (%.3f vs %.3f)" % [e5.y, hoop_top + 0.02])
	# The lit hoop (seated stone, visible 1.22x): the seated ball sits in the base
	# ring, the gate is open, and the lit hoop collider replaces the unlit one.
	stand.s = stand.length
	stand.homed = true
	stand.lit = true
	stand._place_ball(0.0, false)
	stand._apply_gate()
	stand._apply_lit_look()
	await _frames(8)
	var lit_r: float = 0.78 * 1.22
	var lit_top: float = R.y + 1.74 * 1.22 + 0.14 * 1.22
	var dl := await _drop(R.x + lit_r, lit_top + 0.75, R.z, 70)
	var e6: Vector3 = dl["end"]
	var flat6: float = Vector2(e6.x - R.x, e6.z - R.z).length()
	var on_lit: bool = absf(e6.y - (lit_top + 0.02)) <= 0.15 and absf(flat6 - lit_r) <= 0.35
	print("QA742 hoop_land_lit start_y=%.3f lit_top=%.3f lit_r=%.3f end=(%.2f,%.2f,%.2f) flat=%.3f on_hoop=%s" % [
		(dl["start"] as Vector3).y, lit_top, lit_r, e6.x, e6.y, e6.z, flat6, str(on_lit)])
	_check(on_lit, "742 hoop landing (lit, seated): the child lands on the lit hoop top (%.3f vs %.3f at radial %.3f vs %.3f)" % [e6.y, lit_top + 0.02, flat6, lit_r])
	# --- Grove camera: chase boom and first-person eye around the hoop ---
	var solids := [{"name": "StandRing", "x": R.x, "z": R.z, "y": R.y - 0.1, "y1": R.y + 2.4, "bound": 1.55}]
	var heads: Array = []
	for ri in 5:
		var rad: float = 1.35 + 0.45 * float(ri)
		for ai in 8:
			var ang := TAU * float(ai) / 8.0
			var px: float = R.x + cos(ang) * rad
			var pz: float = R.z + sin(ang) * rad
			heads.append(Vector3(px, _gy(island, px, pz) + 0.08 + 1.45, pz))
	await _camera742(island, solids, heads, "grove_hoop")
	var eye_pts: Array = []
	for ai in 8:
		var ang2 := TAU * float(ai) / 8.0
		for rad2: float in [1.05, 1.35, 1.7]:
			var ex: float = R.x + cos(ang2) * rad2
			var ez: float = R.z + sin(ang2) * rad2
			eye_pts.append(Vector3(ex, _gy(island, ex, ez) + 0.06, ez))
	await _eye742(island, eye_pts, "grove_hoop", solids)


func _falls742() -> void:
	_check(await _to_zone("falls"), "742 loaded Falls (%s)" % str(game.island.id if is_instance_valid(game.island) else "none"))
	var island = game.island
	var wp: Node3D = island.get("wind_perch") as Node3D
	_check(wp != null, "742 found the Falls wind perch")
	if wp == null:
		return
	var top: float = float(wp.get_meta("top"))
	await _place(PERCH.x, top + 0.20, PERCH.y, 0.0)
	await _frames(24)
	cap_y = explorer.global_position.y
	print("QA742 perch at=(%.2f,%.2f) top_meta=%.3f cap_stand_y=%.3f disc_top=%.3f rail_top_local=7.02 rail_top_world=%.3f" % [
		PERCH.x, PERCH.y, top, cap_y, float(wp.global_position.y) + 6.474, float(wp.global_position.y) + 7.02])
	var rail := [
		["rail_n", Vector2(0.0, 1.0)],
		["rail_s", Vector2(0.0, -1.0)],
		["rail_e", Vector2(1.0, 0.0)],
		["rail_w", Vector2(-1.0, 0.0)],
	]
	for rl: Array in rail:
		var dirv: Vector2 = rl[1]
		var yaw := _yaw_from(Vector3(PERCH.x, 0, PERCH.y), Vector3(PERCH.x + dirv.x, 0, PERCH.y + dirv.y))
		await _place(PERCH.x, cap_y + 0.05, PERCH.y, yaw)
		# Walk toward the rail line point 2.4 m out (past the cap edge): no early stop.
		var r := await _walk(70, yaw, Vector3(PERCH.x + dirv.x * RAIL_AT, 0, PERCH.y + dirv.y * RAIL_AT), true)
		var end: Vector3 = r["end"]
		var off_line: float = (end.x - PERCH.x) * dirv.x + (end.z - PERCH.y) * dirv.y
		var fell: bool = end.y < cap_y - 0.5
		print("QA742 %s start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) along=%.3f rail_line=%.2f fell_off=%s" % [
			String(rl[0]), (r["start"] as Vector3).x, (r["start"] as Vector3).y, (r["start"] as Vector3).z,
			end.x, end.y, end.z, off_line, RAIL_AT, str(fell)])
		if String(rl[0]) == "rail_w":
			# Left open by design (island_runtime _add_perch_dress, 742): the wind
			# ride crosses the west rail line at capsule bottom 6.54 m local against
			# a 7.02 m rail top, and the wind is the only way onto the perch.
			_check(fell and off_line > RAIL_AT, "742 rail_w: the west rail line stays open for the wind ride (along %.3f m, fell=%s); NOT fixed: the wind ride crosses it at 6.54 m vs a 7.02 m rail top" % [off_line, str(fell)])
		else:
			_check(not fell and off_line <= 1.50, "742 %s: the rail stops the child on the cap (along %.3f m, rail line at %.2f m, fell=%s)" % [String(rl[0]), off_line, RAIL_AT, str(fell)])
	# Diagonal into the north-east corner post.
	var diag := Vector2(1.0, 1.0).normalized()
	var yawd := _yaw_from(Vector3(PERCH.x, 0, PERCH.y), Vector3(PERCH.x + diag.x, 0, PERCH.y + diag.y))
	await _place(PERCH.x, cap_y + 0.05, PERCH.y, yawd)
	var rd := await _walk(70, yawd, Vector3(PERCH.x + RAIL_AT, 0, PERCH.y + RAIL_AT), true)
	var ed: Vector3 = rd["end"]
	print("QA742 rail_ne end=(%.2f,%.2f,%.2f) dx=%.3f dz=%.3f fell_off=%s" % [ed.x, ed.y, ed.z, ed.x - PERCH.x, ed.z - PERCH.y, str(ed.y < cap_y - 0.5)])
	_check(ed.y >= cap_y - 0.5 and (ed.x - PERCH.x) <= 1.45 and (ed.z - PERCH.y) <= 1.45,
		"742 rail_ne: the corner post and rails stop the child on the cap (dx %.3f, dz %.3f)" % [ed.x - PERCH.x, ed.z - PERCH.y])
	# The vane pole: straight in from the west along z = +1.50, and diagonally
	# from the north-west toward the pole.
	var rod_w := Vector3(PERCH.x + VANE_XZ.x, cap_y, PERCH.y + VANE_XZ.y)
	var vw := [
		["vane_w", Vector2(-0.9, 0.0)],
		["vane_nw", Vector2(-0.7, -0.7)],
	]
	for vv: Array in vw:
		var o: Vector2 = vv[1]
		var sx: float = PERCH.x + VANE_XZ.x + o.x
		var sz: float = PERCH.y + VANE_XZ.y + o.y
		var yaw2 := _yaw_from(Vector3(sx, 0, sz), Vector3(PERCH.x + VANE_XZ.x, 0, PERCH.y + VANE_XZ.y))
		await _place(sx, cap_y + 0.05, sz, yaw2)
		var r2 := await _walk(60, yaw2, Vector3(PERCH.x + VANE_XZ.x, 0, PERCH.y + VANE_XZ.y), true)
		var e2: Vector3 = r2["end"]
		var fell2: bool = e2.y < cap_y - 0.5
		var through2: bool = float(r2["dmin"]) < 0.20
		print("QA742 %s start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) rod_min=%.3f rod_end=%.3f fell_off=%s" % [
			String(vv[0]), (r2["start"] as Vector3).x, (r2["start"] as Vector3).y, (r2["start"] as Vector3).z,
			e2.x, e2.y, e2.z, float(r2["dmin"]), Vector2(e2.x - rod_w.x, e2.z - rod_w.z).length(), str(fell2)])
		_check(not through2 and not fell2, "742 %s: the vane pole stops the child on the cap (closest approach %.3f m to the pole axis, fell=%s)" % [String(vv[0]), float(r2["dmin"]), str(fell2)])
	# Walk past the rail at 0.5 m and 1.5 m inside its north line.
	for inside: float in [0.5, 1.5]:
		var pz: float = PERCH.y + RAIL_AT - inside
		var r3 := await _go_past("rail_past_%03d" % int(inside * 100.0), PERCH.x - 0.9, cap_y + 0.05, pz, PERCH.x + 0.8, pz, Vector3(PERCH.x, 0, PERCH.y + RAIL_AT), island, true)
		_check(float(r3["short"]) <= 0.40 and float(r3["lateral"]) <= 0.40 and float(r3["cap_off"]) <= 0.12 and float(r3["rise"]) <= 0.10,
			"742 rail past at %.1f m: on the cap, full path, no push (short %.3f, lateral %.3f, cap off %.3f, rise %.3f)" % [inside, float(r3["short"]), float(r3["lateral"]), float(r3["cap_off"]), float(r3["rise"])])
	# Walk past the vane pole at 0.5 m (0.5 m west of the pole) and 1.5 m (cap centre line).
	var vpast := [
		["vane_past_050", 1.0, 0.0, 0.9],
		["vane_past_150", 0.0, 0.2, 1.0],
	]
	for vp: Array in vpast:
		var dx: float = float(vp[1])
		var z0: float = float(vp[2])
		var z1: float = float(vp[3])
		var r4 := await _go_past(String(vp[0]), PERCH.x + dx, cap_y + 0.05, PERCH.y + z0, PERCH.x + dx, PERCH.y + z1, rod_w, island, true)
		_check(float(r4["short"]) <= 0.40 and float(r4["lateral"]) <= 0.40 and float(r4["cap_off"]) <= 0.12 and float(r4["rise"]) <= 0.10,
			"742 %s: past the vane pole, full path, no push (short %.3f, lateral %.3f, cap off %.3f, rise %.3f)" % [String(vp[0]), float(r4["short"]), float(r4["lateral"]), float(r4["cap_off"]), float(r4["rise"])])
	# --- Falls camera: chase boom and first-person eye on the cap ---
	var solids := [{"name": "PerchRailBody", "x": PERCH.x + 0.0, "z": PERCH.y + 0.0, "y": cap_y - 0.2, "y1": cap_y + 2.0, "bound": 2.6}]
	var heads: Array = []
	for i in 7:
		for j in 7:
			var hx: float = PERCH.x - 1.35 + 0.45 * float(i)
			var hz: float = PERCH.y - 1.35 + 0.45 * float(j)
			heads.append(Vector3(hx, cap_y + 1.47, hz))
	await _camera742(island, solids, heads, "falls_perch")
	var eye_pts: Array = []
	for i in 5:
		for j in 5:
			var ex: float = PERCH.x - 1.30 + 0.65 * float(i)
			var ez: float = PERCH.y - 1.30 + 0.65 * float(j)
			eye_pts.append(Vector3(ex, cap_y + 0.05, ez))
	await _eye742(island, eye_pts, "falls_perch", solids)


func _hollow_seats(island) -> Array:
	var out: Array = []
	for i in LIGHT_ANGLES.size():
		var a := deg_to_rad(float(LIGHT_ANGLES[i]))
		var px: float = WISH.x + cos(a) * HOLLOW_RING_R
		var pz: float = WISH.y + sin(a) * HOLLOW_RING_R
		var gy: float = _gy(island, px, pz)
		out.append({"i": i, "x": px, "z": pz, "gy": gy,
			"seat_y": gy + SEAT_Y, "stem_y": gy + STEM_Y,
			"radial": Vector2(cos(a), sin(a)), "tangent": Vector2(-sin(a), cos(a))})
	return out


func _hollow742() -> void:
	_check(await _to_zone("hollow"), "742 loaded Hollow (%s)" % str(game.island.id if is_instance_valid(game.island) else "none"))
	var island = game.island
	var seats := _hollow_seats(island)
	for s: Dictionary in seats:
		print("QA742 seat%d at=(%.3f,%.3f) gy=%.3f seat_centre_y=%.3f stem_centre_y=%.3f" % [
			int(s["i"]), float(s["x"]), float(s["z"]), float(s["gy"]), float(s["seat_y"]), float(s["stem_y"])])
	var stop_min := 99.0
	var hover_max := 0.0
	for s: Dictionary in seats:
		var c := Vector2(float(s["x"]), float(s["z"]))
		var radial: Vector2 = s["radial"]
		var tangent: Vector2 = s["tangent"]
		var gy: float = float(s["gy"])
		# 1: straight in from outside (1.1 m beyond the court ring).
		var p0 := c + radial * 1.1
		var yaw := _yaw_from(Vector3(p0.x, 0, p0.y), Vector3(c.x, 0, c.y))
		await _place(p0.x, gy + 0.06, p0.y, yaw)
		var r := await _walk(50, yaw, Vector3(c.x, 0, c.y), true, -1, Vector3(c.x, 0, c.y), island, true)
		var e: Vector3 = r["end"]
		var dmin: float = float(r["dmin"])
		stop_min = minf(stop_min, dmin)
		hover_max = maxf(hover_max, float(r["hover"]))
		print("QA742 seat%d_in start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) axis_min=%.3f axis_end=%.3f hover=%.3f end_above_ground=%.3f through=%s" % [
			int(s["i"]), (r["start"] as Vector3).x, (r["start"] as Vector3).y, (r["start"] as Vector3).z,
			e.x, e.y, e.z, dmin, Vector2(e.x - c.x, e.z - c.y).length(), float(r["hover"]),
			absf(e.y - (_gy(island, e.x, e.z) + 0.02)), str(dmin < 0.30)])
		# 2: straight through along the court ring tangent.
		var q0 := c - tangent * 1.1
		var q1 := c + tangent * 1.1
		var yaw2 := _yaw_from(Vector3(q0.x, 0, q0.y), Vector3(q1.x, 0, q1.y))
		await _place(q0.x, _gy(island, q0.x, q0.y) + 0.06, q0.y, yaw2)
		var r2 := await _walk(60, yaw2, Vector3(c.x, 0, c.y), true, -1, Vector3(q1.x, 0, q1.y), island, true)
		var e2: Vector3 = r2["end"]
		var dmin2: float = float(r2["dmin"])
		stop_min = minf(stop_min, dmin2)
		hover_max = maxf(hover_max, float(r2["hover"]))
		print("QA742 seat%d_tan start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) axis_min=%.3f axis_end=%.3f hover=%.3f through=%s" % [
			int(s["i"]), (r2["start"] as Vector3).x, (r2["start"] as Vector3).y, (r2["start"] as Vector3).z,
			e2.x, e2.y, e2.z, dmin2, Vector2(e2.x - c.x, e2.z - c.y).length(), float(r2["hover"]), str(dmin2 < 0.30)])
		_check(dmin >= 0.33 and dmin2 >= 0.33,
			"742 seat%d: the seat and its stem stop the child (closest %.3f m in, %.3f m along the ring)" % [int(s["i"]), dmin, dmin2])
		_check(float(r["hover"]) <= 0.12 and float(r2["hover"]) <= 0.12,
			"742 seat%d: no upward push (max lift over the ground %.3f m in, %.3f m along the ring)" % [int(s["i"]), float(r["hover"]), float(r2["hover"])])
		# 3: walk past at 0.5 m and 1.5 m inside the seat along the ring tangent.
		for off: float in [0.5, 1.5]:
			var p: Vector2 = c - radial * off
			var a0: Vector2 = p - tangent * 1.1
			var a1: Vector2 = p + tangent * 1.1
			var r3 := await _go_past("seat%d_past_%03d" % [int(s["i"]), int(off * 100.0)], a0.x, _gy(island, a0.x, a0.y) + 0.06, a0.y, a1.x, a1.y, Vector3(c.x, 0, c.y), island, false)
			_check(float(r3["short"]) <= 0.40 and float(r3["lateral"]) <= 0.40 and float(r3["hover"]) <= 0.12 and float(r3["end_above_ground"]) <= 0.15,
				"742 seat%d past at %.1f m: full 2.2 m path, no push, on the ground (short %.3f, lateral %.3f, lift over ground %.3f, above %.3f)" % [int(s["i"]), off, float(r3["short"]), float(r3["lateral"]), float(r3["hover"]), float(r3["end_above_ground"])])
	print("QA742 hollow summary stop_min=%.3f hover_max=%.3f" % [stop_min, hover_max])
	# --- Hollow camera: chase boom and first-person eye around the six seats ---
	var solids: Array = []
	var heads: Array = []
	var eye_pts: Array = []
	for s: Dictionary in seats:
		solids.append({"name": "HollowOrbSolids742", "x": float(s["x"]), "z": float(s["z"]), "y": float(s["gy"]), "y1": float(s["gy"]) + 0.75, "bound": 0.55})
		for ai in 8:
			var ang := TAU * float(ai) / 8.0
			for rad: float in [0.55, 1.1, 1.7]:
				var px: float = float(s["x"]) + cos(ang) * rad
				var pz: float = float(s["z"]) + sin(ang) * rad
				heads.append(Vector3(px, _gy(island, px, pz) + 0.08 + 1.45, pz))
			var ex: float = float(s["x"]) + cos(ang) * 0.55
			var ez: float = float(s["z"]) + sin(ang) * 0.55
			eye_pts.append(Vector3(ex, _gy(island, ex, ez) + 0.06, ez))
	await _camera742(island, solids, heads, "hollow_seats")
	await _eye742(island, eye_pts, "hollow_seats", solids)


# --- camera ------------------------------------------------------------------


func _chase(head: Vector3, yaw: float, pitch: float) -> Vector3:
	var offset := Vector3(0.85, 1.8, 4.0)
	offset = Basis(Vector3.RIGHT, clampf(pitch, -0.9, 0.9)) * offset
	return head + Basis(Vector3.UP, yaw) * offset


## For every head position, yaw and pitch: the chase camera with the live rule
## (camera_ignored_solids + the stone sightline rule) vs the same cast that
## does not ignore the new solids. Reports camera-inside-new-solid samples and
## pull-ins that the new solids on the sightline do not explain.
func _camera742(island, solids: Array, heads: Array, label: String) -> void:
	_play()
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var sphere: SphereShape3D = explorer._cam_sphere
	var ex_new: Array = explorer._camera_exclude()
	var ex_old: Array = [explorer.get_rid()]
	var has_rule: bool = explorer.has_method("chase_camera_stone_fraction")
	var gcount: int = explorer.get_tree().get_nodes_in_group("camera_ignored_solids").size()
	var pitches := [0.0, 0.3, -0.3, 0.5, -0.5, 0.7, -0.9]
	var yaws := 16
	var total := 0
	var cam_in := 0
	var cam_between := 0
	var cam_close := 0
	var short_rule := 0
	var short_explained := 0
	var short_stone := 0
	var short_other := 0
	var restored := 0
	var cut_max := 0.0
	var cut_sum := 0.0
	var samples: Array = []
	var names: Array = []
	for sd0 in solids:
		if not names.has(String(sd0["name"])):
			names.append(String(sd0["name"]))
	for h in heads:
		var head: Vector3 = h
		for pitch: float in pitches:
			for yi in yaws:
				var yaw := TAU * float(yi) / float(yaws)
				var desired := _chase(head, yaw, pitch)
				var arm_old: float = Explorer.chase_camera_safe_fraction(space, head, desired, sphere, ex_old)
				var arm_new: float = Explorer.chase_camera_safe_fraction(space, head, desired, sphere, ex_new)
				var sa := arm_new
				if has_rule:
					sa = float(explorer.call("chase_camera_stone_fraction", space, head, desired, sa, sphere, ex_old))
				total += 1
				var cam: Vector3 = head + (desired - head) * sa
				# Camera centre inside a new solid (point query).
				for sd in solids:
					var bound: float = float(sd["bound"])
					var dx: float = cam.x - float(sd["x"])
					var dz: float = cam.z - float(sd["z"])
					if dx * dx + dz * dz > bound * bound:
						continue
					if cam.y < float(sd["y"]) - bound or cam.y > float(sd["y1"]) + bound:
						continue
					var pq := PhysicsPointQueryParameters3D.new()
					pq.position = cam
					pq.collision_mask = 1
					pq.exclude = ex_old
					pq.collide_with_bodies = true
					for hitp in space.intersect_point(pq, 8):
						var cp := hitp["collider"] as Node
						if cp != null and String(cp.name) == String(sd["name"]):
							cam_in += 1
					var sq := PhysicsShapeQueryParameters3D.new()
					var sh := SphereShape3D.new()
					sh.radius = 0.21
					sq.shape = sh
					sq.transform = Transform3D(Basis(), cam)
					sq.collision_mask = 1
					sq.exclude = ex_old
					sq.collide_with_bodies = true
					for hit in space.intersect_shape(sq, 8):
						var c := hit["collider"] as Node
						if c != null and String(c.name) == String(sd["name"]):
							cam_close += 1
							break
				# A new solid between the camera and the child's head (sight ray).
				for sd2 in solids:
					var bs: float = float(sd2["bound"])
					if Vector2(cam.x - float(sd2["x"]), cam.z - float(sd2["z"])).length() > bs + 4.7:
						continue
					var bq := PhysicsRayQueryParameters3D.create(cam, head, 1, ex_old)
					var bh: Dictionary = space.intersect_ray(bq)
					if not bh.is_empty():
						var bc := bh.get("collider") as Node
						if bc != null and String(bc.name) == String(sd2["name"]):
							cam_between += 1
					break
				if sa < arm_new - 0.005:
					short_rule += 1
					var cut: float = (arm_new - sa) * (desired - head).length()
					cut_sum += cut
					cut_max = maxf(cut_max, cut)
					var raw_end: Vector3 = head + (desired - head) * arm_new
					var rq := PhysicsRayQueryParameters3D.create(head, raw_end, 1, ex_old)
					var rh: Dictionary = space.intersect_ray(rq)
					var hit_name := ""
					if not rh.is_empty():
						var col := rh.get("collider") as Node
						hit_name = String(col.name) if col != null else "?"
					if names.has(hit_name):
						short_explained += 1
					elif hit_name.begins_with("MoonSolid"):
						# The existing 737 moon-stone sightline rule (not a 742 solid).
						short_stone += 1
					else:
						short_other += 1
						if samples.size() < 4:
							samples.append("head=(%.2f,%.2f,%.2f) yaw=%.1f pitch=%.2f cut=%.3f hit=%s cam=(%.2f,%.2f,%.2f)" % [
								head.x, head.y, head.z, rad_to_deg(yaw), pitch, cut, hit_name, cam.x, cam.y, cam.z])
				if arm_new > arm_old + 0.005:
					restored += 1
	print("QA742 camscan label=%s state=%s heads=%d total=%d group=%d rule=%s solids=%s cam_inside_new=%d new_between_cam_and_child=%d cam_within_21cm_of_new=%d boom_short_by_rule=%d explained_by_new=%d by_moon_stone=%d unexplained=%d arm_caught_without_rule=%d cut_sum=%.2f cut_max=%.3f m" % [
		label, state, heads.size(), total, gcount, str(has_rule), str(names), cam_in, cam_between, cam_close, short_rule, short_explained, short_stone, short_other, restored, cut_sum, cut_max])
	for s2: String in samples:
		print("QA742 camscan unexplained_sample %s" % s2)
	_check(cam_in == 0 and cam_between == 0, "742 %s: the chase camera is never inside a new solid or on the far side of one from the child (%d inside, %d between, %d samples)" % [label, cam_in, cam_between, total])
	_check(short_other == 0, "742 %s: every boom shortened by the sightline rule is a new solid on the head-to-camera ray (%d of %d, unexplained %d)" % [label, short_explained, total, short_other])


## First person: the eye push (camera_push) at sampled stands on and around the
## new solids. Expect 0: the new shapes must never shove the first-person eye.
func _eye742(island, pts: Array, label: String, solids: Array) -> void:
	_play()
	var was: bool = explorer.third_person
	explorer.third_person = false
	explorer._apply_view()
	await _frames(4)
	var push_max := 0.0
	var push_count := 0
	var worst := ""
	for p: Vector3 in pts:
		explorer.velocity = Vector3.ZERO
		explorer.global_position = p
		explorer.rotation.y = 0.0
		explorer.look_pitch = 0.0
		await _frames(8)
		var push: float = (explorer.get("camera_push") as Vector3).length()
		if push > push_max:
			push_max = push
			worst = "(%.2f,%.2f,%.2f)" % [p.x, p.y, p.z]
		if push > 0.005:
			push_count += 1
	explorer.third_person = was
	explorer._apply_view()
	await _frames(4)
	print("QA742 eye label=%s state=%s stands=%d eye_push_over_5mm=%d max_push=%.4f worst=%s" % [label, state, pts.size(), push_count, push_max, worst])
	_check(push_count == 0, "742 %s: the first-person eye is never pushed by the new solids (%d of %d stands, max %.4f m)" % [label, push_count, pts.size(), push_max])


# --- pins --------------------------------------------------------------------


func _mat_key(material: Material) -> String:
	if material == null:
		return "none"
	if material is ShaderMaterial:
		return "shader:" + str((material as ShaderMaterial).shader.resource_path)
	if material is BaseMaterial3D:
		var m := material as BaseMaterial3D
		return "%s|%s|%s|%.2f|%.2f|%d|%d|%d" % [
			m.get_class(), str(m.albedo_color), str(m.emission), m.emission_energy_multiplier,
			m.roughness, m.transparency, m.shading_mode, int(m.rim_enabled)]
	return material.get_class() + ":" + material.resource_path


func _mesh_stats(island, vtag: String) -> Dictionary:
	var nodes := 0
	var surfaces := 0
	var instances := 0
	var tris := 0
	var active := {}
	var keys := {}
	var stack: Array = [island]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for child in cur.get_children():
			stack.append(child)
		if cur is MultiMeshInstance3D:
			var item := cur as MultiMeshInstance3D
			if not item.is_visible_in_tree() or item.multimesh == null or item.multimesh.mesh == null:
				continue
			var mm: MultiMesh = item.multimesh
			var n: int = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
			if n <= 0:
				continue
			nodes += 1
			instances += n
			var m: Mesh = mm.mesh
			surfaces += m.get_surface_count()
			tris += (m.get_faces().size() / 3) * n
			for s in m.get_surface_count():
				var mat: Material = item.material_override
				if mat == null:
					mat = m.surface_get_material(s)
				if mat != null:
					active[mat.get_instance_id()] = true
					keys[_mat_key(mat)] = true
			continue
		if cur is MeshInstance3D:
			var item2 := cur as MeshInstance3D
			if not item2.is_visible_in_tree() or item2.mesh == null:
				continue
			nodes += 1
			instances += 1
			surfaces += item2.mesh.get_surface_count()
			tris += item2.mesh.get_faces().size() / 3
			for s in item2.mesh.get_surface_count():
				var mat2: Material = item2.get_active_material(s)
				if mat2 != null:
					active[mat2.get_instance_id()] = true
					keys[_mat_key(mat2)] = true
	var frame_draws := 0.0
	var frame_prims := 0.0
	for i in 6:
		await RenderingServer.frame_post_draw
		frame_draws += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		frame_prims += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	frame_draws /= 6.0
	frame_prims /= 6.0
	print("QA742 stats tag=%s state=%s nodes=%d surfaces=%d instances=%d tris=%d materials=%d material_keys=%d frame_draws=%.1f frame_prims=%.1f" % [
		vtag, state, nodes, surfaces, instances, tris, active.size(), keys.size(), frame_draws, frame_prims])
	return {"nodes": nodes, "surfaces": surfaces, "instances": instances, "tris": tris,
		"materials": active.size(), "keys": keys.size(), "frame_draws": frame_draws, "frame_prims": frame_prims}


func _pins742() -> void:
	await _to_zone("hollow")
	var island = game.island
	var grp: Node = island.find_child("HollowDress727", true, false)
	var bodies_all: int = island.find_children("*", "StaticBody3D", true, false).size()
	var occ := 0
	for node2: Node in island.find_children("*", "StaticBody3D", true, false):
		if node2.has_meta("camera_occluder"):
			occ += 1
	var lights: int = island.find_children("*", "Light3D", true, false).size()
	var shadow_casters := 0
	for node3: Node in island.find_children("*", "GeometryInstance3D", true, false):
		var g := node3 as GeometryInstance3D
		if g.is_visible_in_tree() and g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			shadow_casters += 1
	var moon_bodies := 0
	for node4: Node in island.find_children("*", "StaticBody3D", true, false):
		if String(node4.name).begins_with("MoonSolid"):
			moon_bodies += 1
	var d_draws := 0
	var d_names: Array = []
	var d_bodies := 0
	var d_lights := 0
	var d_shadow := 0
	if grp != null:
		for child in grp.get_children():
			if child is MeshInstance3D and (child as MeshInstance3D).is_visible_in_tree():
				d_draws += 1
				d_names.append(String(child.name))
		d_bodies = grp.find_children("*", "StaticBody3D", true, false).size()
		d_lights = grp.find_children("*", "Light3D", true, false).size()
		for node5: Node in grp.find_children("*", "GeometryInstance3D", true, false):
			var gg := node5 as GeometryInstance3D
			if gg.is_visible_in_tree() and gg.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				d_shadow += 1
	var orb_bodies := 0
	var orb_shapes := 0
	var orb_body: Node = island.find_child("HollowOrbSolids742", true, false)
	if orb_body != null:
		orb_bodies = 1
		orb_shapes = orb_body.find_children("*", "CollisionShape3D", true, false).size()
	var group_count: int = explorer.get_tree().get_nodes_in_group("camera_ignored_solids").size()
	print("QA742 pins state=%s display=%s bodies_all=%d camera_occ=%d lights=%d shadow_casters=%d moon_solids=%d dress_batches=%d dress_list=[%s] dress_bodies=%d dress_lights=%d dress_shadow=%d orb_bodies=%d orb_shapes=%d camera_ignored_group=%d" % [
		state, DisplayServer.get_name(), bodies_all, occ, lights, shadow_casters, moon_bodies,
		d_draws, " ".join(PackedStringArray(d_names)), d_bodies, d_lights, d_shadow, orb_bodies, orb_shapes, group_count])
	var exp_bodies := 199 if state == "after" else 198
	_check(bodies_all == exp_bodies and occ == 122 and lights == 9 and moon_bodies == 6 and d_draws == 3 and orb_bodies == (1 if state == "after" else 0),
		"742 pins (%s): Hollow bodies %d, occluders %d, lights %d, moon solids %d, dress batches %d, orb body %d" % [state, bodies_all, occ, lights, moon_bodies, d_draws, orb_bodies])
	if DisplayServer.get_name() != "headless":
		_check(shadow_casters == 306, "742 pins (%s): Hollow shadow casters %d at the pins frame" % [state, shadow_casters])
	for view: Array in VIEWS:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		var lx: float = float(view[3])
		var lz: float = float(view[5])
		var look_y: float = float(island._ground_at(lx, lz)) + float(view[4])
		game.island.hour.apply_hour("low-tide", false)
		# Same placement and shot aim as probe_731 mode world (_place_shot), so
		# these numbers compare directly with the 739/740 pins.
		_play()
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(sx, float(island._ground_at(sx, sz)) + 0.10, sz)
		explorer.third_person = true
		_aim_shot_at(Vector3(lx, look_y, lz))
		await _seconds(0.6)
		explorer.camera.make_current()
		await _frames(10)
		game.hud.visible = false
		await _mesh_stats(island, vtag)


# --- stills ------------------------------------------------------------------


func _still(tag: String, px: float, py: float, pz: float, look: Vector3, first := false) -> void:
	_play()
	explorer.third_person = not first
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(px, py, pz)
	await _seconds(0.2)
	var eye: Vector3 = explorer.global_position + Vector3(0, 1.42, 0)
	var d: Vector3 = look - eye
	explorer.rotation.y = atan2(-d.x, -d.z)
	explorer.look_pitch = atan2(d.y, Vector2(d.x, d.z).length())
	explorer._chase_started = false
	await _seconds(0.8)
	explorer.camera.make_current()
	await _frames(14)
	_play()
	game.hud.visible = false
	await _frames(4)
	await _capture("%s_%s" % [tag, state])


func _stills742() -> void:
	# All three stills are first-person eye views at the low-tide (day) hour so
	# the prop fills the frame and the before/after pair shows the same look.
	# Grove hoop: first-person eye view face-on from beyond the ring on the
	# trough axis, so the raised hoop fills the frame.
	await _to_zone("grove")
	var island = game.island
	game.island.hour.apply_hour("low-tide", false)
	var stand = get_first_node_in_group("roll_stands")
	if stand != null:
		var R: Vector3 = stand.ring_at
		var F: Vector3 = stand.from_at
		var along: Vector3 = R - F
		along.y = 0.0
		along = along.normalized()
		var px: float = R.x + along.x * 3.20
		var pz: float = R.z + along.z * 3.20
		await _still("hoop", px, _gy(island, px, pz) + 0.08, pz, R + Vector3(0.0, 1.74, 0.0), true)
	# Falls perch: the child stands on the cap (the wind ride's landing spot),
	# looking at the north-east rail corner and the vane pole.
	await _to_zone("falls")
	island = game.island
	game.island.hour.apply_hour("low-tide", false)
	var wp: Node3D = island.get("wind_perch") as Node3D
	if wp != null:
		var top: float = float(wp.get_meta("top"))
		await _place(PERCH.x, top + 0.20, PERCH.y, 0.0)
		await _frames(24)
		cap_y = explorer.global_position.y
		var px2: float = PERCH.x - 1.35
		var pz2: float = PERCH.y - 1.35
		await _still("perch", px2, cap_y + 0.03, pz2, Vector3(PERCH.x + 1.30, cap_y + 0.75, PERCH.y + 1.30), true)
	# Hollow seat 0: the child on the court side of the kerb, facing the seat and orb.
	await _to_zone("hollow")
	island = game.island
	game.island.hour.apply_hour("low-tide", false)
	var seats := _hollow_seats(island)
	var s0: Dictionary = seats[0]
	var c := Vector2(float(s0["x"]), float(s0["z"]))
	var radial: Vector2 = s0["radial"]
	var p: Vector2 = c - radial * 1.60
	var gy: float = _gy(island, p.x, p.y)
	await _still("seat", p.x, gy + 0.08, p.y, Vector3(c.x, float(s0["gy"]) + 0.30, c.y), true)
