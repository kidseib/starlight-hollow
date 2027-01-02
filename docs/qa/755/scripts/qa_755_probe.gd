extends "res://tools/qa/qa_base.gd"

## Piece 755 (audit of 754): independent gate/hoop probe (headless).
## Modes (env STARLIGHT_QA_755_MODE):
##  scan : 20 run-jump cases at the closed gate face (delays 0..12 at 3.0 m,
##         distances 2.6..3.3 m at delay 4), 292.5 deg from the ring.
##  walk : 7-sample approach (2.9 m, delay 4), straight-on stop walks, hung
##         point, opened-gate walks out, ring geometry dump.
##  hoop : trimmed-sector tests: drops from above at 135..225 deg and controls,
##         in-air pass at hoop height from the west, run-jumps into the hoop
##         from the west, lit-hoop control drop, shell-top drop.
## Env: STARLIGHT_QA_755_TAG (before|after), STARLIGHT_QA_755_REPS (default 7).

var tag := "before"
var reps := 7
var mode := "walk"
var _gate_aabb := AABB()
var _post_a := AABB()
var _post_b := AABB()
var _corner := Vector3.ZERO


func _play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _gy(island, x: float, z: float) -> float:
	var h := float(island._terrain_height(x, z))
	if not is_finite(h) or h == INF:
		h = float(island._ground_at(x, z))
	return h


func _yaw_from(from: Vector3, to: Vector3) -> float:
	return atan2(-(to.x - from.x), -(to.z - from.z))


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


func _shape_aabb(cs: CollisionShape3D) -> AABB:
	var sh = cs.shape
	var gt := cs.global_transform
	if sh is BoxShape3D:
		var sz := (sh as BoxShape3D).size
		return gt * AABB(-sz * 0.5, sz)
	if sh is SphereShape3D:
		var r: float = (sh as SphereShape3D).radius
		return gt * AABB(Vector3(-r, -r, -r), Vector3(r * 2.0, r * 2.0, r * 2.0))
	return AABB()


func _cols() -> String:
	var out := PackedStringArray()
	for j in explorer.get_slide_collision_count():
		var c := explorer.get_slide_collision(j)
		if c == null:
			continue
		var col = c.get_collider()
		var n := c.get_normal()
		var p := c.get_position()
		out.append("%s@(%.3f,%.3f,%.3f)n(%.2f,%.2f,%.2f)" % [String(col.name) if col != null else "?", p.x, p.y, p.z, n.x, n.y, n.z])
	return " ".join(out)


func _corner_gap(P: Vector3) -> float:
	var ya := P.y + 0.31
	var yb := P.y + 1.15
	var cy := clampf(_corner.y, ya, yb)
	var d := Vector3(P.x - _corner.x, cy - _corner.y, P.z - _corner.z).length()
	return d - 0.33


func _new_stats(island) -> Dictionary:
	return {"island": island, "frames": 0, "path": 0.0, "peak": 0.0, "min_corner": 99.0,
		"frozen": 0, "frozen_run": 0, "frozen_max": 0, "freeze_first": -1}


func _sample(st: Dictionary, P: Vector3, prev: Vector3) -> void:
	var island = st.island
	var gy := _gy(island, P.x, P.z)
	var above := P.y - gy
	var step := Vector2(P.x - prev.x, P.z - prev.z).length()
	st.frames = int(st.frames) + 1
	st.path = float(st.path) + step
	st.peak = maxf(float(st.peak), above)
	var cg := _corner_gap(P)
	if cg < float(st.min_corner):
		st.min_corner = cg
	var frozen: bool = above > 0.30 and step < 0.0015 and absf(P.y - prev.y) < 0.0015
	if frozen:
		st.frozen = int(st.frozen) + 1
		st.frozen_run = int(st.frozen_run) + 1
		if int(st.freeze_first) < 0:
			st.freeze_first = int(st.frames)
		if int(st.frozen_run) > int(st.frozen_max):
			st.frozen_max = int(st.frozen_run)
	else:
		st.frozen_run = 0


## One W run-jump: W held `delay` frames, then Space+W 130 frames, 12 settle.
func _run_jump(island, label: String, sx: float, sz: float, yaw: float, delay: int) -> Dictionary:
	var gy0 := _gy(island, sx, sz)
	await _place(sx, gy0 + 0.06, sz, yaw)
	var st := _new_stats(island)
	var prev: Vector3 = explorer.global_position
	_key(KEY_W, true)
	for i in delay:
		await physics_frame
		var P: Vector3 = explorer.global_position
		_sample(st, P, prev)
		prev = P
	_key(KEY_SPACE, true)
	Input.action_press("jump")
	for i in 130:
		if explorer.velocity.y < 0.0 and Input.is_action_pressed("jump"):
			_key(KEY_SPACE, false)
		await physics_frame
		var P2: Vector3 = explorer.global_position
		_sample(st, P2, prev)
		prev = P2
	_key(KEY_W, false)
	_key(KEY_SPACE, false)
	Input.action_release("forward")
	Input.action_release("jump")
	for i in 12:
		await physics_frame
		var P3: Vector3 = explorer.global_position
		_sample(st, P3, prev)
		prev = P3
	var e: Vector3 = explorer.global_position
	var above := e.y - _gy(island, e.x, e.z)
	var elevated := above > 0.30
	var stuck: bool = elevated and int(st.frozen_max) >= 10
	print("QA755 ap tag=%s case=%s frames=%d path_m=%.3f end=(%.3f,%.3f,%.3f) above=%.3f elevated=%s stall_frames=%d stall_longest=%d first_stall_frame=%d min_corner_gap=%.4f peak_above=%.3f floor=%s wall=%s cols=[%s]" % [
		tag, label, int(st.frames), float(st.path), e.x, e.y, e.z, above, str(elevated), int(st.frozen), int(st.frozen_max),
		int(st.freeze_first), float(st.min_corner), float(st.peak), str(explorer.is_on_floor()), str(explorer.is_on_wall()), _cols()])
	return {"stuck": stuck, "end": e, "above": above}


func _stuck_point(island) -> void:
	var p := Vector3(_gate_aabb.position.x + _gate_aabb.size.x + 0.331, _gate_aabb.position.y + _gate_aabb.size.y - 1.154, -5.56)
	await _place(p.x, p.y, p.z, 0.0)
	var ys := PackedStringArray()
	for i in 12:
		await physics_frame
		if i in [0, 1, 2, 3, 4, 5, 6, 7, 9, 11]:
			ys.append("%d:%.3f" % [i, explorer.global_position.y])
	var e: Vector3 = explorer.global_position
	print("QA755 stuckpoint tag=%s start_y=%.3f y_at_frames=%s end=(%.3f,%.3f,%.3f) above=%.3f floor=%s wall=%s" % [
		tag, p.y, " ".join(ys), e.x, e.y, e.z, e.y - _gy(island, e.x, e.z), str(explorer.is_on_floor()), str(explorer.is_on_wall())])


func _walk(id: String, x0: float, z: float, frames: int, east: bool = false) -> void:
	var island = game.island
	var gy := _gy(island, x0, z)
	var yaw := PI * 0.5 if not east else -PI * 0.5
	await _place(x0, gy + 0.06, z, yaw)
	var peak_above := 0.0
	_key(KEY_W, true)
	for i in frames:
		await physics_frame
		var P: Vector3 = explorer.global_position
		peak_above = maxf(peak_above, P.y - _gy(island, P.x, P.z))
	_key(KEY_W, false)
	Input.action_release("forward")
	await _frames(8)
	var e: Vector3 = explorer.global_position
	var above := e.y - _gy(island, e.x, e.z)
	var gate_face := _gate_aabb.position.x + _gate_aabb.size.x
	var post_face := _post_a.position.x + _post_a.size.x
	print("QA755 walk tag=%s id=%s start=(%.2f,-,%.2f) end=(%.3f,%.3f,%.3f) above=%.3f peak_above=%.3f floor=%s wall=%s gap_gate_col=%.3f gap_jamb_col=%.3f gap_post_vis=%.3f" % [
		tag, id, x0, z, e.x, e.y, e.z, above, peak_above, str(explorer.is_on_floor()), str(explorer.is_on_wall()),
		e.x - 0.33 - gate_face, e.x - 0.33 - 32.525, e.x - 0.33 - post_face])


## Ring collider geometry: every shape of StandRing with radial / y extents in
## the ring's own frame (ring_node has no rotation), plus counts.
func _ring_report(sring: StaticBody3D, R: Vector3) -> void:
	var nb := 0
	var npost := 0
	var nhoop := 0
	var nlit := 0
	var inner: Array = []
	if sring == null:
		print("QA755 geom tag=%s StandRing missing" % tag)
		return
	for c in sring.get_children():
		var cs := c as CollisionShape3D
		if cs == null:
			continue
		var nm := String(cs.name)
		var sh = cs.shape
		if sh is BoxShape3D:
			var bx := sh as BoxShape3D
			var rc: float = Vector2(cs.position.x, cs.position.z).length()
			var hr: float = bx.size.x * 0.5
			var ang: float = fposmod(rad_to_deg(atan2(cs.position.z, cs.position.x)), 360.0)
			var yr: float = cs.position.y
			var hy: float = bx.size.y * 0.5
			if nm.begins_with("HoopBoxLit"):
				nlit += 1
				if nm == "HoopBoxLit0" or nm == "HoopBoxLit9" or nm == "HoopBoxLit12":
					print("QA755 geom tag=%s name=%s angle=%.1f radial=%.4f..%.4f y=%.4f..%.4f tangent=%.4f" % [tag, nm, ang, rc - hr, rc + hr, yr - hy, yr + hy, bx.size.z])
			elif nm.begins_with("HoopBox"):
				nhoop += 1
				print("QA755 geom tag=%s name=%s angle=%.1f radial=%.4f..%.4f y=%.4f..%.4f tangent=%.4f" % [tag, nm, ang, rc - hr, rc + hr, yr - hy, yr + hy, bx.size.z])
			elif nm.begins_with("BaseBox"):
				nb += 1
				for sz in [-1.0, 1.0]:
					var w: Vector3 = cs.global_transform * Vector3(-bx.size.x * 0.5, 0.0, sz * bx.size.z * 0.5)
					inner.append(fposmod(rad_to_deg(atan2(w.z - R.z, w.x - R.x)), 360.0))
				if nb <= 1:
					print("QA755 geom tag=%s name=%s angle=%.1f radial=%.4f..%.4f y=%.4f..%.4f tangent=%.4f" % [tag, nm, ang, rc - hr, rc + hr, yr - hy, yr + hy, bx.size.z])
			else:
				npost += 1
				print("QA755 geom tag=%s name=%s angle=%.1f radial=%.4f..%.4f y=%.4f..%.4f tangent=%.4f" % [tag, nm, ang, rc - hr, rc + hr, yr - hy, yr + hy, bx.size.z])
	inner.sort()
	var g_lo := 0.0
	var g_hi := 0.0
	var g_best := -1.0
	for k in inner.size():
		var a: float = inner[k]
		var b: float = inner[(k + 1) % inner.size()] + (360.0 if k + 1 == inner.size() else 0.0)
		if b - a > g_best:
			g_best = b - a
			g_lo = a
			g_hi = fposmod(b, 360.0)
	print("QA755 ring tag=%s base_boxes=%d post_boxes=%d hoop_boxes=%d hoop_lit=%d open_from=%.4f open_to=%.4f open_deg=%.4f shapes=%d" % [tag, nb, npost, nhoop, nlit, g_lo, g_hi, g_best, sring.get_child_count()])


## Drop from rest in the air: place, 1 frame, then `frames` physics frames.
func _drop(px: float, py: float, pz: float, frames: int) -> Dictionary:
	_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(px, py, pz)
	explorer.rotation.y = 0.0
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


func _hoop_tests(island, stand, R: Vector3) -> void:
	var ring_y: float = R.y
	var hoop_bot: float = ring_y + 1.60
	var hoop_top: float = ring_y + 1.88
	var hoop_mid: float = ring_y + 1.74
	print("QA755 hoopgeo tag=%s ring=(%.3f,%.3f,%.3f) hoop_bot=%.3f hoop_top=%.3f hoop_mid=%.3f inner=0.640 outer=0.920" % [tag, R.x, R.y, R.z, hoop_bot, hoop_top, hoop_mid])
	# 1. Drop from above onto the unlit hoop band (r 0.78) at trimmed and control angles.
	for test: Array in [["drop%03d" % 135, 135.0, 0.78], ["drop%03d" % 150, 150.0, 0.78], ["drop%03d" % 165, 165.0, 0.78],
			["drop%03d" % 180, 180.0, 0.78], ["drop%03d" % 195, 195.0, 0.78], ["drop%03d" % 210, 210.0, 0.78],
			["drop%03d" % 225, 225.0, 0.78], ["drop000", 0.0, 0.78], ["drop090", 90.0, 0.78], ["drop270", 270.0, 0.78],
			["drop180_r88", 180.0, 0.88], ["drop180_r70", 180.0, 0.70], ["drop180_r65", 180.0, 0.65],
			["drop165_r88", 165.0, 0.88], ["drop195_r88", 195.0, 0.88], ["drop180_r50", 180.0, 0.50],
			["drop000_r88", 0.0, 0.88]]:
		var ang := deg_to_rad(float(test[1]))
		var rad: float = float(test[2])
		var px: float = R.x + cos(ang) * rad
		var pz: float = R.z + sin(ang) * rad
		var dl := await _drop(px, hoop_top + 0.75, pz, 90)
		var e: Vector3 = dl["end"]
		var flat: float = Vector2(e.x - R.x, e.z - R.z).length()
		var gy := _gy(island, e.x, e.z)
		var on_top: bool = absf(e.y - (hoop_top + 0.02)) <= 0.15 and absf(flat - rad) <= 0.15
		var ground: bool = absf(e.y - (gy + 0.02)) <= 0.15
		print("QA755 hoopdrop tag=%s id=%s ang=%.1f drop_r=%.2f start_y=%.3f end=(%.3f,%.3f,%.3f) flat=%.3f above_ground=%.3f on_hoop_top=%s on_ground=%s" % [
			tag, String(test[0]), float(test[1]), rad, (dl["start"] as Vector3).y, e.x, e.y, e.z, flat, e.y - gy, str(on_top), str(ground)])
	# 2. In-air crossing at hoop height from the west (x < ring axis), yaw east, W held.
	for test2: Array in [["pass_w_air", 32.70, 1.30, 20], ["pass_w_air_165", R.x - 1.30, 1.30, 20], ["pass_w_air_low", 32.70, 0.90, 20]]:
		var sx: float = float(test2[1])
		if String(test2[0]) == "pass_w_air_165":
			var a165 := deg_to_rad(165.0)
			sx = R.x + cos(a165) * 1.20
			await _drop(sx, float(test2[2]), R.z + sin(a165) * 1.20, 1)
		await _place_air(sx, float(test2[2]), -5.0, -PI * 0.5)
		var st := {"max_x": -99.0, "min_x": 99.0, "x_at_band_max": -99.0, "crossed_shell": false, "crossed_outer": false}
		_key(KEY_W, true)
		for i in int(test2[3]):
			await physics_frame
			var P: Vector3 = explorer.global_position
			st.max_x = maxf(float(st.max_x), P.x)
			st.min_x = minf(float(st.min_x), P.x)
			# capsule overlaps the hoop y band: node y in [hoop_bot-1.48, hoop_top+0.02]
			if P.y > hoop_bot - 1.48 and P.y < hoop_top + 0.02:
				st.x_at_band_max = maxf(float(st.x_at_band_max), P.x)
				if P.x > 33.36:
					st.crossed_shell = true
				if P.x > 33.08:
					st.crossed_outer = true
		_key(KEY_W, false)
		Input.action_release("forward")
		var e2: Vector3 = explorer.global_position
		print("QA755 passw tag=%s id=%s start=(%.3f,%.3f,%.3f) end=(%.3f,%.3f,%.3f) max_x=%.3f min_x=%.3f x_at_band_max=%.3f crossed_outer_33.08=%s crossed_shell_33.36=%s above_ground=%.3f cols=[%s]" % [
			tag, String(test2[0]), sx, float(test2[2]), -5.0, e2.x, e2.y, e2.z, float(st.max_x), float(st.min_x), float(st.x_at_band_max), str(st.crossed_outer), str(st.crossed_shell), e2.y - _gy(island, e2.x, e2.z), _cols()])
	# 3. Run-jump into the hoop from the west: (a) from the corridor against the
	# closed gate at z -5.0; (b) from inside the nook with the gate collider off
	# (unlit hoop kept), delays 0..8 at x 31.50 (and 32.20).
	var yaw_e := -PI * 0.5
	for delay: int in [0, 2, 4, 6, 8]:
		var sx3: float = 32.88
		var sz3: float = -5.0
		await _place(sx3, _gy(island, sx3, sz3) + 0.06, sz3, yaw_e)
		var st3 := {"max_x": -99.0, "band_max_x": -99.0, "peak": 0.0, "crossed_shell": false, "crossed_outer": false}
		_key(KEY_W, true)
		for i in delay:
			await physics_frame
		_key(KEY_SPACE, true)
		Input.action_press("jump")
		for i in 90:
			if explorer.velocity.y < 0.0 and Input.is_action_pressed("jump"):
				_key(KEY_SPACE, false)
			await physics_frame
			var P3: Vector3 = explorer.global_position
			st3.max_x = maxf(float(st3.max_x), P3.x)
			st3.peak = maxf(float(st3.peak), P3.y - _gy(island, P3.x, P3.z))
			if P3.y > hoop_bot - 1.48 and P3.y < hoop_top + 0.02:
				st3.band_max_x = maxf(float(st3.band_max_x), P3.x)
				if P3.x > 33.36:
					st3.crossed_shell = true
				if P3.x > 33.08:
					st3.crossed_outer = true
		_key(KEY_W, false)
		_key(KEY_SPACE, false)
		Input.action_release("forward")
		Input.action_release("jump")
		await _frames(20)
		var e3: Vector3 = explorer.global_position
		var flat3: float = Vector2(e3.x - R.x, e3.z - R.z).length()
		print("QA755 runjump tag=%s id=corridor_del%d start=(%.2f,%.2f,%.2f) peak_above=%.3f max_x=%.3f band_max_x=%.3f crossed_outer=%s crossed_shell=%s end=(%.3f,%.3f,%.3f) flat=%.3f above_ground=%.3f cols=[%s]" % [
			tag, delay, sx3, _gy(island, sx3, sz3) + 0.06, sz3, float(st3.peak), float(st3.max_x), float(st3.band_max_x), str(st3.crossed_outer), str(st3.crossed_shell), e3.x, e3.y, e3.z, flat3, e3.y - _gy(island, e3.x, e3.z), _cols()])
	# (b) gate collider off (unlit hoop), run from inside the nook at x 31.50.
	stand.gate_open = 1.0
	stand._apply_gate()
	await _frames(6)
	print("QA755 gatestate tag=%s gate_layer=%d lit=%s gate_open=%.2f" % [tag, stand.gate_body.collision_layer, str(stand.lit), stand.gate_fraction()])
	for delay2: int in [0, 2, 4, 6, 8, 10]:
		var sx4: float = 31.50
		var sz4: float = -5.0
		await _place(sx4, _gy(island, sx4, sz4) + 0.06, sz4, yaw_e)
		var st4 := {"max_x": -99.0, "band_max_x": -99.0, "peak": 0.0, "crossed_shell": false, "crossed_outer": false, "band_min_r": 99.0}
		_key(KEY_W, true)
		for i in delay2:
			await physics_frame
		_key(KEY_SPACE, true)
		Input.action_press("jump")
		for i in 110:
			if explorer.velocity.y < 0.0 and Input.is_action_pressed("jump"):
				_key(KEY_SPACE, false)
			await physics_frame
			var P4: Vector3 = explorer.global_position
			st4.max_x = maxf(float(st4.max_x), P4.x)
			st4.peak = maxf(float(st4.peak), P4.y - _gy(island, P4.x, P4.z))
			if P4.y > hoop_bot - 1.48 and P4.y < hoop_top + 0.02:
				st4.band_max_x = maxf(float(st4.band_max_x), P4.x)
				st4.band_min_r = minf(float(st4.band_min_r), Vector2(P4.x - R.x, P4.z - R.z).length())
				if P4.x > 33.36:
					st4.crossed_shell = true
				if P4.x > 33.08:
					st4.crossed_outer = true
		_key(KEY_W, false)
		_key(KEY_SPACE, false)
		Input.action_release("forward")
		Input.action_release("jump")
		await _frames(20)
		var e4: Vector3 = explorer.global_position
		var flat4: float = Vector2(e4.x - R.x, e4.z - R.z).length()
		print("QA755 runjump tag=%s id=nook_del%d start=(%.2f,%.2f,%.2f) peak_above=%.3f max_x=%.3f band_max_x=%.3f band_min_r=%.3f crossed_outer=%s crossed_shell=%s end=(%.3f,%.3f,%.3f) flat=%.3f above_ground=%.3f cols=[%s]" % [
			tag, delay2, sx4, _gy(island, sx4, sz4) + 0.06, sz4, float(st4.peak), float(st4.max_x), float(st4.band_max_x), float(st4.band_min_r), str(st4.crossed_outer), str(st4.crossed_shell), e4.x, e4.y, e4.z, flat4, e4.y - _gy(island, e4.x, e4.z), _cols()])
	# Close the gate collider again, then light the hoop: lit control drop at 180 deg.
	stand.gate_open = 0.0
	stand._apply_gate()
	await _frames(4)
	stand.s = stand.length
	stand.homed = true
	stand.lit = true
	stand._place_ball(0.0, false)
	stand._apply_gate()
	stand._apply_lit_look()
	await _frames(20)
	var lit_r: float = 0.78 * 1.22
	var lit_top: float = ring_y + 1.74 * 1.22 + 0.14 * 1.22
	for a2: float in [180.0, 0.0]:
		var ang2 := deg_to_rad(a2)
		var dl2 := await _drop(R.x + cos(ang2) * lit_r, lit_top + 0.75, R.z + sin(ang2) * lit_r, 90)
		var el: Vector3 = dl2["end"]
		var fl: float = Vector2(el.x - R.x, el.z - R.z).length()
		var on_lit: bool = absf(el.y - (lit_top + 0.02)) <= 0.15 and absf(fl - lit_r) <= 0.35
		print("QA755 litdrop tag=%s ang=%.1f lit_r=%.4f lit_top=%.4f end=(%.3f,%.3f,%.3f) flat=%.3f above_ground=%.3f on_lit_hoop=%s" % [
			tag, a2, lit_r, lit_top, el.x, el.y, el.z, fl, el.y - _gy(island, el.x, el.z), str(on_lit)])


## Corrected trimmed-sector tests (audit 755): drops at the outer band and
## edge, in-air crossings away from the west post, corridor run-jumps at the
## hang line z -5.56, nook run-jumps at z -5.56.
func _hoop_tests2(island, stand, R: Vector3) -> void:
	var ring_y: float = R.y
	var hoop_bot: float = ring_y + 1.60
	var hoop_top: float = ring_y + 1.88
	print("QA755 hoop2geo tag=%s ring=(%.3f,%.3f,%.3f) hoop_bot=%.3f hoop_top=%.3f" % [tag, R.x, R.y, R.z, hoop_bot, hoop_top])
	# 1. Drops from above: outer band / edge / outside, angle 150/180/210.
	for test: Array in [[150.0, 0.92], [180.0, 0.90], [180.0, 0.92], [180.0, 0.95], [180.0, 1.00], [180.0, 1.05], [210.0, 0.92], [0.0, 0.92], [0.0, 1.00]]:
		var ang := deg_to_rad(float(test[0]))
		var rad: float = float(test[1])
		var px: float = R.x + cos(ang) * rad
		var pz: float = R.z + sin(ang) * rad
		var dl := await _drop(px, hoop_top + 0.75, pz, 90)
		var e: Vector3 = dl["end"]
		var flat: float = Vector2(e.x - R.x, e.z - R.z).length()
		var gy := _gy(island, e.x, e.z)
		var on_top: bool = e.y > hoop_top - 0.16
		var ground: bool = absf(e.y - (gy + 0.02)) <= 0.15
		print("QA755 hoopdrop2 tag=%s ang=%.1f drop_r=%.2f end=(%.3f,%.3f,%.3f) flat=%.3f above_ground=%.3f sink_below_top=%.3f on_hoop=%s on_ground=%s" % [
			tag, float(test[0]), rad, e.x, e.y, e.z, flat, e.y - gy, (hoop_top + 0.02) - e.y, str(on_top), str(ground)])
	# 2. In-air crossing at hoop height from the west (away from the west post).
	for test2: Array in [["pass2_z4.60", 32.75, -4.60, 1.30, 30], ["pass2_z5.56", 32.70, -5.56, 1.30, 30], ["pass2_z4.60_low", 32.75, -4.60, 0.90, 30]]:
		var z0: float = float(test2[2])
		var py: float = float(test2[3])
		await _place_air(float(test2[1]), py, z0, -PI * 0.5)
		var st := {"band_min_r": 99.0, "band_max_x": -99.0, "min_r_shell": 99.0, "crossed_shell": false, "crossed_outer": false, "froze": 0}
		var prev: Vector3 = explorer.global_position
		_key(KEY_W, true)
		for i in int(test2[4]):
			await physics_frame
			var P: Vector3 = explorer.global_position
			var r := Vector2(P.x - R.x, P.z - R.z).length()
			st.min_r_shell = minf(float(st.min_r_shell), r)
			if P.y > hoop_bot - 1.48 and P.y < hoop_top + 0.02:
				st.band_min_r = minf(float(st.band_min_r), r)
				st.band_max_x = maxf(float(st.band_max_x), P.x)
				if r < 0.64:
					st.crossed_shell = true
				if r < 0.92:
					st.crossed_outer = true
			if P.distance_to(prev) < 0.0005:
				st.froze = int(st.froze) + 1
			prev = P
		_key(KEY_W, false)
		Input.action_release("forward")
		await _frames(10)
		var e2: Vector3 = explorer.global_position
		var r2 := Vector2(e2.x - R.x, e2.z - R.z).length()
		print("QA755 pass2 tag=%s id=%s start=(%.3f,%.3f,%.3f) end=(%.3f,%.3f,%.3f) end_r=%.3f band_min_r=%.3f band_max_x=%.3f min_r=%.3f crossed_outer=%.2f=%s crossed_shell=%.2f=%s frozen_frames=%d floor=%s cols=[%s]" % [
			tag, String(test2[0]), float(test2[1]), py, z0, e2.x, e2.y, e2.z, r2, float(st.band_min_r), float(st.band_max_x), float(st.min_r_shell), 0.92, str(st.crossed_outer), 0.64, str(st.crossed_shell), int(st.froze), str(explorer.is_on_floor()), _cols()])
	# 3. Run-jump into the hoop from the west at the hang line z -5.56: from the
	# corridor against the closed gate, and from the nook (gate collider off).
	var yaw_e := -PI * 0.5
	for src: Array in [["corridor", 32.88], ["nook", 31.50]]:
		if String(src[0]) == "nook":
			stand.gate_open = 1.0
			stand._apply_gate()
			await _frames(6)
			print("QA755 gatestate tag=%s gate_layer=%d lit=%s gate_open=%.2f" % [tag, stand.gate_body.collision_layer, str(stand.lit), stand.gate_fraction()])
		for delay: int in [0, 2, 4, 6, 8, 10]:
			var sx: float = float(src[1])
			var sz: float = -5.56
			await _place(sx, _gy(island, sx, sz) + 0.06, sz, yaw_e)
			var st3 := {"max_x": -99.0, "band_max_x": -99.0, "band_min_r": 99.0, "peak": 0.0, "crossed_shell": false, "crossed_outer": false}
			_key(KEY_W, true)
			for i in delay:
				await physics_frame
			_key(KEY_SPACE, true)
			Input.action_press("jump")
			for i in 100:
				if explorer.velocity.y < 0.0 and Input.is_action_pressed("jump"):
					_key(KEY_SPACE, false)
				await physics_frame
				var P3: Vector3 = explorer.global_position
				var r3 := Vector2(P3.x - R.x, P3.z - R.z).length()
				st3.max_x = maxf(float(st3.max_x), P3.x)
				st3.peak = maxf(float(st3.peak), P3.y - _gy(island, P3.x, P3.z))
				if P3.y > hoop_bot - 1.48 and P3.y < hoop_top + 0.02:
					st3.band_max_x = maxf(float(st3.band_max_x), P3.x)
					st3.band_min_r = minf(float(st3.band_min_r), r3)
					if r3 < 0.64:
						st3.crossed_shell = true
					if r3 < 0.92:
						st3.crossed_outer = true
			_key(KEY_W, false)
			_key(KEY_SPACE, false)
			Input.action_release("forward")
			Input.action_release("jump")
			await _frames(20)
			var e3: Vector3 = explorer.global_position
			var flat3: float = Vector2(e3.x - R.x, e3.z - R.z).length()
			print("QA755 runjump2 tag=%s id=%s_del%d start=(%.2f,%.2f,%.2f) peak_above=%.3f max_x=%.3f band_max_x=%.3f band_min_r=%.3f crossed_outer=%s crossed_shell=%s end=(%.3f,%.3f,%.3f) flat=%.3f above_ground=%.3f floor=%s wall=%s cols=[%s]" % [
				tag, String(src[0]), delay, sx, _gy(island, sx, sz) + 0.06, sz, float(st3.peak), float(st3.max_x), float(st3.band_max_x), float(st3.band_min_r), str(st3.crossed_outer), str(st3.crossed_shell), e3.x, e3.y, e3.z, flat3, e3.y - _gy(island, e3.x, e3.z), str(explorer.is_on_floor()), str(explorer.is_on_wall()), _cols()])


func _place_air(px: float, py: float, pz: float, yaw: float) -> void:
	_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(px, py, pz)
	explorer.rotation.y = yaw
	explorer.look_pitch = 0.0
	explorer.gliding = false
	explorer.jump_hold = false
	await _frames(1)


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_755_TAG")
	if tag == "":
		tag = "before"
	mode = OS.get_environment("STARLIGHT_QA_755_MODE")
	if mode == "":
		mode = "walk"
	var reps_env := OS.get_environment("STARLIGHT_QA_755_REPS")
	if reps_env != "":
		reps = int(reps_env)
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_play()
		await _frames(2)
	_play()
	await _seconds(0.4)
	game._load_island("grove")
	var until := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == "grove" and not bool(game.warmup_running) and not bool(game.travel_queued):
			break
		await process_frame
	await _seconds(1.0)
	await _frames(20)
	var island = game.island
	var stand = get_first_node_in_group("roll_stands")
	var R: Vector3 = stand.ring_at
	var nook_y := float(stand.nook_centre().y)
	for node in island.find_children("*", "CollisionShape3D", true, false):
		var cs := node as CollisionShape3D
		var body := cs.get_parent()
		while body != null and not (body is StaticBody3D):
			body = body.get_parent()
		if body == null:
			continue
		if String(body.name) == "GateBody":
			_gate_aabb = _shape_aabb(cs)
	_post_a = AABB(Vector3(32.29, nook_y, -6.12), Vector3(0.34, 1.95, 0.26))
	_post_b = AABB(Vector3(32.29, nook_y, -4.14), Vector3(0.34, 1.95, 0.26))
	_corner = Vector3(_gate_aabb.position.x + _gate_aabb.size.x, _gate_aabb.position.y + _gate_aabb.size.y, -5.56)
	print("QA755 geo tag=%s engine=%s ring=(%.3f,%.3f,%.3f) nook=(%.3f,%.3f,%.3f) yaw=%.4f gate_aabb=(%.3f,%.3f,%.3f)-(%.3f,%.3f,%.3f) gate_layer=%d gate_open=%.2f corner=(%.3f,%.3f,%.3f)" % [
		tag, str(ProjectSettings.get_setting("physics/3d/physics_engine")), R.x, R.y, R.z,
		stand.nook_centre().x, stand.nook_centre().y, stand.nook_centre().z, stand._yaw_nook,
		_gate_aabb.position.x, _gate_aabb.position.y, _gate_aabb.position.z,
		_gate_aabb.position.x + _gate_aabb.size.x, _gate_aabb.position.y + _gate_aabb.size.y, _gate_aabb.position.z + _gate_aabb.size.z,
		stand.gate_body.collision_layer, stand.gate_fraction(), _corner.x, _corner.y, _corner.z])
	var sring := island.find_child("StandRing", true, false) as StaticBody3D
	_ring_report(sring, R)
	# Nearest unlit hoop point to the core line of a capsule flush on the gate face.
	if sring != null:
		var gf: float = _gate_aabb.position.x + _gate_aabb.size.x
		var hx: float = gf + 0.33
		var hz0: float = _gate_aabb.position.z + 0.02
		var hz1: float = _gate_aabb.position.z + _gate_aabb.size.z - 0.02
		var best_d := 99.0
		var best_name := ""
		var best_c := Vector2.ZERO
		for c in sring.get_children():
			var cs4 := c as CollisionShape3D
			if cs4 == null or not (cs4.shape is BoxShape3D):
				continue
			var nm4 := String(cs4.name)
			if not nm4.begins_with("HoopBox") or nm4.begins_with("HoopBoxLit") or cs4.disabled:
				continue
			var bx := cs4.shape as BoxShape3D
			var loc: Array = [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1)]
			var pts: Array = []
			for l in loc:
				var w: Vector3 = cs4.global_transform * Vector3(l.x * bx.size.x * 0.5, 0.0, l.y * bx.size.z * 0.5)
				pts.append(Vector2(w.x, w.z))
			for k4 in 4:
				var a4: Vector2 = pts[k4]
				var b4: Vector2 = pts[(k4 + 1) % 4]
				var q4: PackedVector2Array = Geometry2D.get_closest_points_between_segments(a4, b4, Vector2(hx, hz0), Vector2(hx, hz1))
				var dd: float = q4[0].distance_to(q4[1])
				if dd < best_d:
					best_d = dd
					best_name = nm4
					best_c = q4[0]
		print("QA755 hoopline tag=%s core_x=%.3f z=(%.3f,%.3f) nearest=%s at=(%.3f,%.3f) dist=%.4f" % [tag, hx, hz0, hz1, best_name, best_c.x, best_c.y, best_d])
	if mode == "hoop":
		await _hoop_tests(island, stand, R)
		_check(true, "755 hoop done")
		_complete()
		return
	if mode == "hoop2":
		await _hoop_tests2(island, stand, R)
		_check(true, "755 hoop2 done")
		_complete()
		return
	if mode == "scan":
		for delay: int in [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]:
			var ang := deg_to_rad(292.5)
			var dv := Vector2(cos(ang), sin(ang))
			var sx: float = R.x + dv.x * 3.0
			var sz: float = R.z + dv.y * 3.0
			await _run_jump(island, "a293_del%d" % delay, sx, sz, _yaw_from(Vector3(sx, 0, sz), Vector3(R.x, 0, R.z)), delay)
		for dist: float in [2.6, 2.7, 2.8, 2.9, 3.1, 3.2, 3.3]:
			var ang2 := deg_to_rad(292.5)
			var dv2 := Vector2(cos(ang2), sin(ang2))
			var sx2: float = R.x + dv2.x * dist
			var sz2: float = R.z + dv2.y * dist
			await _run_jump(island, "a293_d%.1f_del4" % dist, sx2, sz2, _yaw_from(Vector3(sx2, 0, sz2), Vector3(R.x, 0, R.z)), 4)
		_check(true, "755 scan done")
		_complete()
		return
	# walk mode: 7-sample approach at 2.9 m, delay 4.
	for i in reps:
		var ang := deg_to_rad(292.5)
		var dv := Vector2(cos(ang), sin(ang))
		var sx: float = R.x + dv.x * 2.9
		var sz: float = R.z + dv.y * 2.9
		await _run_jump(island, "a293_d29_del4_%d" % i, sx, sz, _yaw_from(Vector3(sx, 0, sz), Vector3(R.x, 0, R.z)), 4)
	await _walk("post_straight", 34.2, -5.99, 110)
	await _walk("post_straight_b", 34.2, -4.01, 110)
	await _walk("frame_straight", 34.2, -6.12, 110)
	await _walk("gate_axis", 34.6, -5.0, 120)
	await _walk("gate_clear", 34.6, -4.55, 120)
	await _walk("gate_corner", 34.6, -5.56, 120)
	await _walk("gate_offset", 34.6, -4.30, 120)
	await _stuck_point(island)
	stand.s = stand.length
	stand.homed = true
	stand.lit = true
	stand._place_ball(0.0, false)
	stand._apply_gate()
	stand._apply_lit_look()
	await _frames(40)
	print("QA755 open tag=%s gate_layer=%d gate_open=%.2f" % [tag, stand.gate_body.collision_layer, stand.gate_fraction()])
	await _walk("out_centre", 31.95, -5.0, 90, true)
	await _walk("out_half", 31.95, -5.60, 70, true)
	await _walk("out_inner_post", 31.95, -5.80, 70, true)
	await _walk("out_post_side", 31.95, -5.90, 70, true)
	await _walk("out_post2_side", 31.95, -4.10, 70, true)
	await _walk("out_post2_inner", 31.95, -4.20, 70, true)
	_check(true, "755 probe done")
	_complete()
