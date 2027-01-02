extends "res://tools/qa/qa_base.gd"

## Piece 754: the nook gate top-corner snag probe (headless).
## Modes (env STARLIGHT_QA_754_MODE):
##  walk : approach samples (292.5 deg run-jump, 3.0 m, 4-frame delay, 7 repeats),
##         straight-on walks into the corner posts / gate frame / closed gate,
##         hung-point placement, walks out through the opened doorway.
##  scan : straight run-jump at the closed gate face (z offsets x jump delays).
## Env: STARLIGHT_QA_754_TAG (before|after), STARLIGHT_QA_754_REPS (default 7).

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
	if sh is CylinderShape3D:
		var cy := sh as CylinderShape3D
		return gt * AABB(Vector3(-cy.radius, -cy.height * 0.5, -cy.radius), Vector3(cy.radius * 2.0, cy.height, cy.radius * 2.0))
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


## Distance from the capsule core (node P, core y +0.31..+1.15, r 0.33) to the
## gate's top ring-side edge (x hi, y hi, z lo..hi) minus the capsule radius.
func _edge_gap(P: Vector3) -> float:
	var x1 := _gate_aabb.position.x + _gate_aabb.size.x
	var y1 := _gate_aabb.position.y + _gate_aabb.size.y
	var z0 := _gate_aabb.position.z
	var z1 := z0 + _gate_aabb.size.z
	var ya := P.y + 0.31
	var yb := P.y + 1.15
	var dy := 0.0
	if y1 < ya:
		dy = ya - y1
	elif y1 > yb:
		dy = y1 - yb
	var dz := 0.0
	if P.z < z0:
		dz = z0 - P.z
	elif P.z > z1:
		dz = P.z - z1
	var d := sqrt((P.x - x1) * (P.x - x1) + dy * dy + dz * dz)
	return d - 0.33


func _corner_gap(P: Vector3) -> float:
	var ya := P.y + 0.31
	var yb := P.y + 1.15
	var cy := clampf(_corner.y, ya, yb)
	var d := Vector3(P.x - _corner.x, cy - _corner.y, P.z - _corner.z).length()
	return d - 0.33


func _new_stats(island) -> Dictionary:
	return {"island": island, "frames": 0, "path": 0.0, "peak": 0.0, "min_edge": 99.0,
		"min_corner": 99.0, "frozen": 0, "frozen_run": 0, "frozen_max": 0, "freeze_first": -1}


func _sample(st: Dictionary, P: Vector3, prev: Vector3) -> void:
	var island = st.island
	var gy := _gy(island, P.x, P.z)
	var above := P.y - gy
	var step := Vector2(P.x - prev.x, P.z - prev.z).length()
	st.frames = int(st.frames) + 1
	st.path = float(st.path) + step
	st.peak = maxf(float(st.peak), above)
	var eg := _edge_gap(P)
	if eg < float(st.min_edge):
		st.min_edge = eg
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


func _dump_hung(island, label: String) -> void:
	explorer.velocity = Vector3.ZERO
	await _frames(2)
	for k in 8:
		await physics_frame
		var q: Vector3 = explorer.global_position
		var v: Vector3 = explorer.velocity
		print("QA754 hung tag=%s case=%s k=%d pos=(%.3f,%.3f,%.3f) vel=(%.3f,%.3f,%.3f) above=%.3f floor=%s wall=%s cols=[%s]" % [
			tag, label, k, q.x, q.y, q.z, v.x, v.y, v.z, q.y - _gy(island, q.x, q.z), str(explorer.is_on_floor()), str(explorer.is_on_wall()), _cols()])
	var qh: Vector3 = explorer.global_position
	var sp := SphereShape3D.new()
	sp.radius = 0.33 + 0.04 + 0.04
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sp
	q.collision_mask = 1
	q.collide_with_bodies = true
	q.transform = Transform3D(Basis.IDENTITY, Vector3(qh.x, qh.y + 1.15, qh.z))
	var res: Array = explorer.get_world_3d().direct_space_state.intersect_shape(q, 32)
	var hits := PackedStringArray()
	for r in res:
		var col = r.collider
		var pstr := ""
		if r.has("point"):
			var pp: Vector3 = r.point
			pstr = "@(%.3f,%.3f,%.3f)n(%.2f,%.2f,%.2f)" % [pp.x, pp.y, pp.z, r.normal.x, r.normal.y, r.normal.z]
		hits.append("%s#%s%s" % [col.name, str(r.shape), pstr])
	print("QA754 touch tag=%s case=%s sphere_r=%.3f at=(%.3f,%.3f,%.3f) n=%d [%s]" % [tag, label, sp.radius, qh.x, qh.y + 1.15, qh.z, res.size(), ", ".join(hits)])
	for dir: String in ["east", "west"]:
		var yy := -PI * 0.5 if dir == "east" else PI * 0.5
		explorer.rotation.y = yy
		await _frames(2)
		_key(KEY_W, true)
		for i in 30:
			await physics_frame
		_key(KEY_W, false)
		Input.action_release("forward")
		var q2: Vector3 = explorer.global_position
		print("QA754 hunghold tag=%s case=%s dir=%s pos=(%.3f,%.3f,%.3f) above=%.3f cols=[%s]" % [
			tag, label, dir, q2.x, q2.y, q2.z, q2.y - _gy(island, q2.x, q2.z), _cols()])
		await _frames(4)


## One W run-jump: W held for `delay` frames, then Space+jump for 130 frames, then 12 settle.
func _run_jump(island, label: String, sx: float, sz: float, yaw: float, delay: int, dump: bool) -> Dictionary:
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
	print("QA754 ap tag=%s case=%s frames=%d path_m=%.3f end=(%.3f,%.3f,%.3f) above=%.3f elevated=%s stall_frames=%d stall_longest=%d first_stall_frame=%d min_edge_gap=%.4f min_corner_gap=%.4f peak_above=%.3f floor=%s wall=%s cols=[%s]" % [
		tag, label, int(st.frames), float(st.path), e.x, e.y, e.z, above, str(elevated), int(st.frozen), int(st.frozen_max),
		int(st.freeze_first), float(st.min_edge), float(st.min_corner), float(st.peak), str(explorer.is_on_floor()), str(explorer.is_on_wall()), _cols()])
	if stuck and dump:
		await _dump_hung(island, label)
	return {"stuck": stuck, "end": e, "above": above}


func _stuck_point(island) -> void:
	var p := Vector3(_gate_aabb.position.x + _gate_aabb.size.x + 0.331, _gate_aabb.position.y + _gate_aabb.size.y - 1.154, -5.56)
	await _place(p.x, p.y, p.z, 0.0)
	var ys := PackedStringArray()
	for i in 12:
		await physics_frame
		if i in [0, 1, 2, 3, 5, 9, 11]:
			ys.append("%.3f" % explorer.global_position.y)
	var e: Vector3 = explorer.global_position
	print("QA754 stuckpoint tag=%s start_y=%.3f y_at_frames=%s end=(%.3f,%.3f,%.3f) above=%.3f floor=%s wall=%s" % [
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
	print("QA754 walk tag=%s id=%s start=(%.2f,-,%.2f) end=(%.3f,%.3f,%.3f) above=%.3f peak_above=%.3f floor=%s wall=%s gap_gate_col=%.3f gap_jamb_col=%.3f gap_post_vis=%.3f" % [
		tag, id, x0, z, e.x, e.y, e.z, above, peak_above, str(explorer.is_on_floor()), str(explorer.is_on_wall()),
		e.x - 0.33 - gate_face, e.x - 0.33 - 32.525, e.x - 0.33 - post_face])


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_754_TAG")
	if tag == "":
		tag = "before"
	mode = OS.get_environment("STARLIGHT_QA_754_MODE")
	if mode == "":
		mode = "walk"
	var reps_env := OS.get_environment("STARLIGHT_QA_754_REPS")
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
	print("QA754 geo tag=%s engine=%s ring=(%.3f,%.3f,%.3f) nook=(%.3f,%.3f,%.3f) yaw=%.4f gate_aabb=(%.3f,%.3f,%.3f)-(%.3f,%.3f,%.3f) gate_layer=%d gate_open=%.2f corner=(%.3f,%.3f,%.3f) postA=(%.3f,%.3f,%.3f)-(%.3f,%.3f,%.3f) postB=(%.3f,%.3f,%.3f)-(%.3f,%.3f,%.3f)" % [
		tag, str(ProjectSettings.get_setting("physics/3d/physics_engine")), R.x, R.y, R.z,
		stand.nook_centre().x, stand.nook_centre().y, stand.nook_centre().z, stand._yaw_nook,
		_gate_aabb.position.x, _gate_aabb.position.y, _gate_aabb.position.z,
		_gate_aabb.position.x + _gate_aabb.size.x, _gate_aabb.position.y + _gate_aabb.size.y, _gate_aabb.position.z + _gate_aabb.size.z,
		stand.gate_body.collision_layer, stand.gate_fraction(), _corner.x, _corner.y, _corner.z,
		_post_a.position.x, _post_a.position.y, _post_a.position.z, _post_a.end.x, _post_a.end.y, _post_a.end.z,
		_post_b.position.x, _post_b.position.y, _post_b.position.z, _post_b.end.x, _post_b.end.y, _post_b.end.z])
	var pb := explorer.get_node_or_null("PlayerBody")
	if pb != null:
		var lo := Vector3(99, 99, 99)
		var hi := Vector3(-99, -99, -99)
		var ex := explorer.global_position
		for n2 in pb.find_children("*", "MeshInstance3D", true, false):
			var mi := n2 as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var ab: AABB = mi.global_transform * mi.get_aabb()
			lo = Vector3(minf(lo.x, ab.position.x - ex.x), minf(lo.y, ab.position.y), minf(lo.z, ab.position.z - ex.z))
			hi = Vector3(maxf(hi.x, ab.end.x - ex.x), maxf(hi.y, ab.end.y), maxf(hi.z, ab.end.z - ex.z))
		print("QA754 body tag=%s player_aabb_rel_x=(%.3f,%.3f) rel_z=(%.3f,%.3f) half_width_max=%.3f" % [tag, lo.x, hi.x, lo.z, hi.z, maxf(maxf(absf(lo.x), absf(hi.x)), maxf(absf(lo.z), absf(hi.z)))])
	var sring := island.find_child("StandRing", true, false) as StaticBody3D
	if sring != null:
		var nb := 0
		var npost := 0
		var nhoop := 0
		var nlit := 0
		var inner: Array = []
		for c in sring.get_children():
			var cs3 := c as CollisionShape3D
			if cs3 == null or not (cs3.shape is BoxShape3D):
				continue
			var nm := String(cs3.name)
			if nm.begins_with("BaseBox"):
				nb += 1
				var box := cs3.shape as BoxShape3D
				for sz in [-1.0, 1.0]:
					var w: Vector3 = cs3.global_transform * Vector3(-box.size.x * 0.5, 0.0, sz * box.size.z * 0.5)
					inner.append(fposmod(rad_to_deg(atan2(w.z - R.z, w.x - R.x)), 360.0))
			elif nm.begins_with("HoopBoxLit"):
				nlit += 1
			elif nm.begins_with("HoopBox"):
				nhoop += 1
			else:
				npost += 1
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
		print("QA754 ring tag=%s base_boxes=%d post_boxes=%d hoop_boxes=%d hoop_lit=%d open_from=%.4f open_to=%.4f open_deg=%.4f" % [tag, nb, npost, nhoop, nlit, g_lo, g_hi, g_best])
	print("QA754 ring body=%s shapes=%d" % [sring.name, sring.get_child_count()])
	# 754: nearest unlit hoop box to the core line of a capsule flush against the
	# closed gate face (x = gate face + 0.33, z over the gate face extent).
	var gf: float = _gate_aabb.position.x + _gate_aabb.size.x
	var hx: float = gf + 0.33
	var hz0: float = _gate_aabb.position.z + 0.02
	var hz1: float = _gate_aabb.position.z + _gate_aabb.size.z - 0.02
	var best_d := 99.0
	var best_name := ""
	var best_c := Vector2.ZERO
	if sring != null:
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
	print("QA754 hoopline tag=%s core_x=%.3f z=(%.3f,%.3f) nearest=%s at=(%.3f,%.3f) dist=%.4f" % [tag, hx, hz0, hz1, best_name, best_c.x, best_c.y, best_d])
	if mode == "scan":
		for delay: int in [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]:
			var ang := deg_to_rad(292.5)
			var dv := Vector2(cos(ang), sin(ang))
			var sx: float = R.x + dv.x * 3.0
			var sz: float = R.z + dv.y * 3.0
			await _run_jump(island, "a293_del%d" % delay, sx, sz, _yaw_from(Vector3(sx, 0, sz), Vector3(R.x, 0, R.z)), delay, true)
		for dist: float in [2.6, 2.7, 2.8, 2.9, 3.1, 3.2, 3.3]:
			var ang2 := deg_to_rad(292.5)
			var dv2 := Vector2(cos(ang2), sin(ang2))
			var sx2: float = R.x + dv2.x * dist
			var sz2: float = R.z + dv2.y * dist
			await _run_jump(island, "a293_d%.1f_del4" % dist, sx2, sz2, _yaw_from(Vector3(sx2, 0, sz2), Vector3(R.x, 0, R.z)), 4, true)
		_check(true, "754 scan done")
		_complete()
		return
	# 1. Approach samples: run-jump from 292.5 deg, 2.9 m from the ring, 4-frame delay.
	for i in reps:
		var ang := deg_to_rad(292.5)
		var dv := Vector2(cos(ang), sin(ang))
		var sx: float = R.x + dv.x * 2.9
		var sz: float = R.z + dv.y * 2.9
		await _run_jump(island, "a293_d29_del4_%d" % i, sx, sz, _yaw_from(Vector3(sx, 0, sz), Vector3(R.x, 0, R.z)), 4, true)
	# 2. Straight-on walks with the gate closed.
	await _walk("post_straight", 34.2, -5.99, 110)
	await _walk("post_straight_b", 34.2, -4.01, 110)
	await _walk("frame_straight", 34.2, -6.12, 110)
	await _walk("gate_axis", 34.6, -5.0, 120)
	await _walk("gate_clear", 34.6, -4.55, 120)
	await _walk("gate_corner", 34.6, -5.56, 120)
	await _walk("gate_offset", 34.6, -4.30, 120)
	# 3. Hung geometry point, then the gate opened: walks out of the nook.
	await _stuck_point(island)
	stand.s = stand.length
	stand.homed = true
	stand.lit = true
	stand._place_ball(0.0, false)
	stand._apply_gate()
	stand._apply_lit_look()
	await _frames(40)
	print("QA754 open tag=%s gate_layer=%d gate_open=%.2f" % [tag, stand.gate_body.collision_layer, stand.gate_fraction()])
	await _walk("out_centre", 31.95, -5.0, 90, true)
	await _walk("out_half", 31.95, -5.60, 70, true)
	await _walk("out_inner_post", 31.95, -5.80, 70, true)
	await _walk("out_post_side", 31.95, -5.90, 70, true)
	await _walk("out_post2_side", 31.95, -4.10, 70, true)
	await _walk("out_post2_inner", 31.95, -4.20, 70, true)
	_check(true, "754 probe done")
	_complete()
