extends "res://tools/qa/qa_base.gd"

## Piece 743 audit probe (independent of qa_742_solid_props.gd).
## Modes (STARLIGHT_QA_743_MODE = geom | walk | sweep):
##   geom  : reads the tree and checks the new bodies: names, counts, layer,
##           group, enable rule (lit toggle), and collider-vs-visible geometry.
##   walk  : audit walks into the hoop, perch rail, vane pole, Hollow seats and
##           stems; walk-past rows at 0.5 / 1.5 m; hoop reachability tests.
##   sweep : walks into the other solid-looking props of Hollow, the Grove roll
##           stand area and the Falls perch cap, and lists any pass-through.
## Args: <out dir>.

const PERCH := Vector2(14.0, 24.0)
const HEIGHT := 6.4
const WISH := Vector2(0.0, 8.7)
const HOLLOW_RING_R := 7.3
const LIGHT_ANGLES := [0.0, 40.0, 180.0, 220.0, 300.0, 340.0]
const SEAT_R := 0.16
const STEM_R := 0.035
const RAIL_AT := 1.74
const VANE_XZ := Vector2(1.5, 1.5)

var mode := "geom"
var cap_y := 0.0


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	mode = OS.get_environment("STARLIGHT_QA_743_MODE")
	if mode.is_empty():
		mode = "geom"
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
	print("QA743 mode=%s display=%s version=%s" % [mode, DisplayServer.get_name(),
		str(ProjectSettings.get_setting("application/config/version", "?"))])
	if mode == "walk":
		await _walk743()
	elif mode == "cage":
		await _cage743()
	elif mode == "sweep":
		await _sweep743()
	else:
		await _geom743()
	_check(true, "743 probe mode %s finished" % mode)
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
	await _frames(20)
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


## Hold W for up to `frames` physics frames on a fixed yaw, optional jump at
## frame `jump_at` (Space held, released at the apex), optional stop_at point.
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


## Walk past a prop: place at start, hold W until the flat distance to the
## target is <= 0.08, release, let her slide to a stop.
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
	print("QA743 %s path=%.2f start=(%.2f,%.2f,%.2f) target=(%.2f,%.2f) end=(%.2f,%.2f,%.2f) along=%.3f short=%.3f lateral=%.3f rise=%.3f hover=%.3f above_ground=%.3f cap_off=%.3f hit_end=%s" % [
		label, plen, (r["start"] as Vector3).x, (r["start"] as Vector3).y, (r["start"] as Vector3).z, tx, tz,
		e.x, e.y, e.z, along, short, lateral, float(r["ymax"]) - float((r["start"] as Vector3).y), float(r["hover"]),
		absf(e.y - (_gy(island, e.x, e.z) + 0.02)), absf(e.y - cap_y), str(r["hit_end"])])
	r["short"] = short
	r["lateral"] = lateral
	r["rise"] = float(r["ymax"]) - float((r["start"] as Vector3).y)
	r["above_ground"] = absf(e.y - (_gy(island, e.x, e.z) + 0.02))
	r["cap_off"] = absf(e.y - cap_y)
	return r


# --- geometry ---------------------------------------------------------------


func _geom743() -> void:
	# 1. Grove roll stand: StandRing.
	_check(await _to_zone("grove"), "743 loaded grove")
	var island = game.island
	var stand = get_first_node_in_group("roll_stands")
	_check(stand != null, "743 grove roll stand present (roll_stands=%d)" % (island.roll_stands as Array).size())
	if stand == null:
		return
	var ring_node: Node3D = stand.get_node_or_null("Ring")
	var body: StaticBody3D = ring_node.get_node_or_null("StandRing") as StaticBody3D if ring_node != null else null
	_check(body != null, "743 StandRing exists as a StaticBody3D under Ring")
	if body == null:
		return
	var R: Vector3 = stand.ring_at
	print("QA743 geom stand ring_at=(%.3f,%.3f,%.3f) ground_at_ring=%.3f stand_lit=%s homed=%s stand_bodies=%s" % [
		R.x, R.y, R.z, _gy(island, R.x, R.z), str(stand.lit), str(stand.homed),
		str(_child_names(stand, "StaticBody3D").keys())])
	_check(body.collision_layer == 1 and body.collision_mask == 0, "743 StandRing layer=%d mask=%d" % [body.collision_layer, body.collision_mask])
	_check(body.is_in_group("camera_ignored_solids"), "743 StandRing in camera_ignored_solids")
	var posts: Array = []
	var base: Array = []
	var hoop: Array = []
	var litb: Array = []
	var other: Array = []
	for ch in body.get_children():
		if not (ch is CollisionShape3D):
			continue
		var nm := String(ch.name)
		var bxs := (ch as CollisionShape3D).shape as BoxShape3D
		if bxs == null:
			other.append(nm)
		elif absf(bxs.size.x - 0.06) < 0.001 and absf(bxs.size.y - 1.48) < 0.001:
			posts.append(ch)
		elif nm.begins_with("BaseBox"):
			base.append(ch)
		elif nm.begins_with("HoopBoxLit"):
			litb.append(ch)
		elif nm.begins_with("HoopBox"):
			hoop.append(ch)
		else:
			other.append(nm)
	print("QA743 geom StandRing shapes total=%d posts=%d base=%d hoop=%d lit=%d other=%s" % [
		posts.size() + base.size() + hoop.size() + litb.size() + other.size(), posts.size(), base.size(), hoop.size(), litb.size(), str(other)])
	_check(posts.size() == 2 and base.size() == 12 and hoop.size() == 24 and litb.size() == 24 and other.is_empty(),
		"743 StandRing counts: 2 posts, 12 base, 24 hoop, 24 lit; nothing else")
	# Post geometry vs visible stone multimesh.
	var post_err := 0.0
	for cs: CollisionShape3D in posts:
		var bx := cs.shape as BoxShape3D
		var pe0: float = (cs.position - Vector3(signf(cs.position.x) * 0.78, 0.96, 0.0)).length()
		var pe1: float = (bx.size - Vector3(0.06, 1.70 - 0.22, 0.06)).length()
		post_err = maxf(post_err, maxf(pe0, pe1))
		print("QA743 geom post name=%s local=(%.3f,%.3f,%.3f) size=(%.3f,%.3f,%.3f) global=(%.3f,%.3f,%.3f)" % [
			String(cs.name), cs.position.x, cs.position.y, cs.position.z, bx.size.x, bx.size.y, bx.size.z,
			cs.global_position.x, cs.global_position.y, cs.global_position.z])
	var stone_mmi: MultiMeshInstance3D = stand.find_child("StandStone", true, false) as MultiMeshInstance3D
	var vis_post_err := 0.0
	var vis_posts := 0
	if stone_mmi != null:
		for i in stone_mmi.multimesh.instance_count:
			var xf: Transform3D = stone_mmi.global_transform * stone_mmi.multimesh.get_instance_transform(i)
			var sc: Vector3 = xf.basis.get_scale()
			if absf(sc.y - 1.48) < 0.01 and absf(sc.x - 0.06) < 0.01:
				vis_posts += 1
				var nearest := 99.0
				for cs2: CollisionShape3D in posts:
					nearest = minf(nearest, xf.origin.distance_to(cs2.global_position))
				vis_post_err = maxf(vis_post_err, nearest)
	print("QA743 geom posts: collider_err=%.4f visible_posts=%d visible_vs_collider_max=%.4f" % [post_err, vis_posts, vis_post_err])
	# Base boxes vs visible BaseRing torus.
	var base_ring: MeshInstance3D = ring_node.get_node_or_null("BaseRing") as MeshInstance3D
	var btm := base_ring.mesh as TorusMesh if base_ring != null else null
	var base_err := 0.0
	var bmin := 99.0
	var bmax := 0.0
	var bymin := 99.0
	var bymax := 0.0
	for cs3: CollisionShape3D in base:
		var b3 := cs3.shape as BoxShape3D
		var rr := Vector2(cs3.position.x, cs3.position.z).length()
		bmin = minf(bmin, rr - b3.size.x * 0.5)
		bmax = maxf(bmax, rr + b3.size.x * 0.5)
		bymin = minf(bymin, cs3.position.y - b3.size.y * 0.5)
		bymax = maxf(bymax, cs3.position.y + b3.size.y * 0.5)
		base_err = maxf(base_err, absf(rr - 0.76))
		base_err = maxf(base_err, absf(b3.size.y - (0.50 - 0.14)))
	print("QA743 geom base: radial=%.3f..%.3f y=%.3f..%.3f collider_err=%.4f | visible BaseRing torus inner=%.3f outer=%.3f y=%.3f..%.3f (mesh visible y=%.3f..%.3f)" % [
		bmin, bmax, bymin, bymax, base_err, btm.inner_radius if btm != null else -1.0, btm.outer_radius if btm != null else -1.0,
		(base_ring.position.y - (btm.outer_radius - btm.inner_radius) * 0.5) if btm != null else -1.0,
		(base_ring.position.y + (btm.outer_radius - btm.inner_radius) * 0.5) if btm != null else -1.0,
		(base_ring.position.y - (btm.outer_radius - btm.inner_radius) * 0.5) if btm != null else -1.0,
		(base_ring.position.y + (btm.outer_radius - btm.inner_radius) * 0.5) if btm != null else -1.0])
	# Hoop boxes vs visible ring mesh.
	var ring_mesh: MeshInstance3D = stand.ring_mesh
	var tm := ring_mesh.mesh as TorusMesh
	var hoop_err := 0.0
	var hmin := 99.0
	var hmax := 0.0
	var hymin := 99.0
	var hymax := 0.0
	for cs4: CollisionShape3D in hoop:
		var b4 := cs4.shape as BoxShape3D
		var rr4 := Vector2(cs4.position.x, cs4.position.z).length()
		hmin = minf(hmin, rr4 - b4.size.x * 0.5)
		hmax = maxf(hmax, rr4 + b4.size.x * 0.5)
		hymin = minf(hymin, cs4.position.y - b4.size.y * 0.5)
		hymax = maxf(hymax, cs4.position.y + b4.size.y * 0.5)
		hoop_err = maxf(hoop_err, absf(rr4 - 0.78))
	# lit set
	var lmin := 99.0
	var lmax := 0.0
	var lymin := 99.0
	var lymax := 0.0
	for cs5: CollisionShape3D in litb:
		var b5 := cs5.shape as BoxShape3D
		var rr5 := Vector2(cs5.position.x, cs5.position.z).length()
		lmin = minf(lmin, rr5 - b5.size.x * 0.5)
		lmax = maxf(lmax, rr5 + b5.size.x * 0.5)
		lymin = minf(lymin, cs5.position.y - b5.size.y * 0.5)
		lymax = maxf(lymax, cs5.position.y + b5.size.y * 0.5)
	var vis_rad := (tm.outer_radius - tm.inner_radius) * 0.5
	var vis_c := (tm.outer_radius + tm.inner_radius) * 0.5
	print("QA743 geom hoop: collider radial=%.4f..%.4f y=%.4f..%.4f err=%.4f | visible torus inner=%.3f outer=%.3f centre_r=%.3f tube=%.3f at y=%.3f -> radial=%.3f..%.3f y=%.3f..%.3f | lit collider radial=%.4f..%.4f y=%.4f..%.4f; lit visible (x1.22) radial=%.4f..%.4f y=%.4f..%.4f" % [
		hmin, hmax, hymin, hymax, hoop_err, tm.inner_radius, tm.outer_radius, vis_c, vis_rad, ring_mesh.position.y,
		vis_c - vis_rad, vis_c + vis_rad, ring_mesh.position.y - vis_rad, ring_mesh.position.y + vis_rad,
		lmin, lmax, lymin, lymax,
		(tm.inner_radius * 1.22), (tm.outer_radius * 1.22), (ring_mesh.position.y - vis_rad) * 1.22, (ring_mesh.position.y + vis_rad) * 1.22])
	print("QA743 geom hoop world: ring_y=%.3f unlit_top=%.4f lit_top=%.4f ground=%.3f top_above_ground_unlit=%.4f top_above_ground_lit=%.4f" % [
		R.y, R.y + 1.88, R.y + 1.74 * 1.22 + 0.14 * 1.22, _gy(island, R.x, R.z),
		R.y + 1.88 - _gy(island, R.x, R.z), R.y + (1.74 + 0.14) * 1.22 - _gy(island, R.x, R.z)])
	# Enable rule: one set enabled at a time, following the visible lit look.
	var e0 := _enabled_count(body)
	var s0: float = ring_mesh.scale.x
	stand.lit = true
	stand._apply_lit_look()
	await _frames(6)
	var e1 := _enabled_count(body)
	var s1: float = ring_mesh.scale.x
	var h_on1 := _enabled_in(hoop)
	var l_on1 := _enabled_in(litb)
	stand.lit = false
	stand._apply_lit_look()
	await _frames(6)
	var e2 := _enabled_count(body)
	var s2: float = ring_mesh.scale.x
	var h_on2 := _enabled_in(hoop)
	var l_on2 := _enabled_in(litb)
	print("QA743 geom enable: rest enabled=%d disabled=%d (unlit hoop on=%d lit hoop on=%d mesh_scale=%.2f) | lit: enabled=%d unlit_on=%d lit_on=%d mesh_scale=%.2f | back to unlit: enabled=%d unlit_on=%d lit_on=%d mesh_scale=%.2f" % [
		e0, body.get_child_count() - e0, h_on2, l_on2, s0, e1, h_on1, l_on1, s1, e2, h_on2, l_on2, s2])
	_check(e0 == 38 and l_on2 == 0 and h_on2 == 24, "743 StandRing unlit: 38 of 62 shapes enabled (2 posts + 12 base + 24 hoop), 24 lit disabled")
	_check(e1 == 38 and h_on1 == 0 and l_on1 == 24 and absf(s1 - 1.22) < 0.001, "743 StandRing lit: 24 lit hoop enabled, 24 unlit disabled, mesh scale 1.22")
	_check(e2 == 38 and h_on2 == 24 and l_on2 == 0 and absf(s2 - 1.0) < 0.001, "743 StandRing back to unlit: 24 unlit enabled, lit disabled, mesh scale 1.0")
	await _frames(20)

	# 2. Falls wind perch: PerchRailBody.
	_check(await _to_zone("falls"), "743 loaded falls")
	island = game.island
	var wp: Node3D = island.wind_perch as Node3D
	_check(wp != null, "743 Falls wind perch present")
	if wp == null:
		return
	cap_y = float(wp.get_meta("top"))
	var rb: StaticBody3D = wp.get_node_or_null("PerchRailBody") as StaticBody3D
	_check(rb != null, "743 PerchRailBody exists under WindPerch")
	if rb == null:
		return
	print("QA743 geom perch at=(%.3f,%.3f,%.3f) top_meta=%.3f bodies_on_perch=%s" % [
		wp.global_position.x, wp.global_position.y, wp.global_position.z, cap_y, str(_child_names(wp, "StaticBody3D").keys())])
	_check(rb.collision_layer == 1 and rb.collision_mask == 0, "743 PerchRailBody layer=%d mask=%d" % [rb.collision_layer, rb.collision_mask])
	_check(rb.is_in_group("camera_ignored_solids"), "743 PerchRailBody in camera_ignored_solids")
	var rshape := {}
	for ch in rb.get_children():
		if ch is CollisionShape3D:
			rshape[String(ch.name)] = ch
	var rnames: Array = rshape.keys()
	rnames.sort()
	print("QA743 geom PerchRailBody shapes=%d names=%s" % [rshape.size(), str(rnames)])
	_check(rshape.size() == 8 and not rshape.has("RailShape5") and rshape.has("VaneRodShape") and rshape.has("RailShape0") and rshape.has("RailShape7"),
		"743 PerchRailBody: 7 rail boxes (RailShape0..4,6,7) + VaneRodShape; RailShape5 absent")
	var perch_dress: Node3D = island.find_child("PerchDress", true, false) as Node3D
	var mmi: MultiMeshInstance3D = perch_dress.get_node_or_null("PerchRail") as MultiMeshInstance3D if perch_dress != null else null
	var pos_err := 0.0
	var size_err := 0.0
	var vis_count := 0
	if mmi != null and mmi.multimesh != null:
		for i in mmi.multimesh.instance_count:
			var xf: Transform3D = mmi.global_transform * mmi.multimesh.get_instance_transform(i)
			var sc: Vector3 = xf.basis.get_scale()
			var key := "RailShape%d" % i
			if rshape.has(key):
				var cs: CollisionShape3D = rshape[key]
				var bx := cs.shape as BoxShape3D
				pos_err = maxf(pos_err, cs.global_position.distance_to(xf.origin))
				size_err = maxf(size_err, (bx.size - sc).length())
				vis_count += 1
				print("QA743 geom rail i=%d visible_world=(%.4f,%.4f,%.4f) size=(%.3f,%.3f,%.3f) collider=(%.4f,%.4f,%.4f) dpos=%.5f dsize=%.5f" % [
					i, xf.origin.x, xf.origin.y, xf.origin.z, sc.x, sc.y, sc.z,
					cs.global_position.x, cs.global_position.y, cs.global_position.z,
					cs.global_position.distance_to(xf.origin), (bx.size - sc).length()])
			else:
				print("QA743 geom rail i=%d NO COLLIDER: visible_local=(%.4f,%.4f,%.4f) size=(%.3f,%.3f,%.3f) world=(%.4f,%.4f,%.4f)" % [
					i, mmi.multimesh.get_instance_transform(i).origin.x, mmi.multimesh.get_instance_transform(i).origin.y,
					mmi.multimesh.get_instance_transform(i).origin.z, sc.x, sc.y, sc.z, xf.origin.x, xf.origin.y, xf.origin.z])
	print("QA743 geom rails: visible=8 matched=%d max_pos_err=%.5f max_size_err=%.5f" % [vis_count, pos_err, size_err])
	_check(vis_count == 7 and pos_err < 0.0001 and size_err < 0.0001, "743 rail colliders sit on the 7 visible rail transforms (max dpos %.5f, dsize %.5f)" % [pos_err, size_err])
	# Vane pole.
	var vane: Node3D = perch_dress.get_node_or_null("PerchVane") as Node3D if perch_dress != null else null
	var rod: MeshInstance3D = null
	if vane != null:
		for ch in vane.get_children():
			if ch is MeshInstance3D and (ch as MeshInstance3D).mesh is CylinderMesh:
				var cm := (ch as MeshInstance3D).mesh as CylinderMesh
				if absf(cm.height - 1.85) < 0.01:
					rod = ch
	var rod_cs: CollisionShape3D = rshape.get("VaneRodShape") as CollisionShape3D
	var rod_cyl: CylinderShape3D = rod_cs.shape as CylinderShape3D if rod_cs != null else null
	if vane != null and rod != null and rod_cyl != null:
		var viz := (vane.position + Vector3(0.0, 0.925, 0.0))
		var dpos2: float = rod_cs.global_position.distance_to(rod.global_position)
		print("QA743 geom vane vane_world=(%.3f,%.3f,%.3f) rod_visible=(%.4f,%.4f,%.4f) rod_collider=(%.4f,%.4f,%.4f) dpos=%.5f visible_r=%.3f h=%.3f collider_r=%.3f h=%.3f" % [
			vane.global_position.x, vane.global_position.y, vane.global_position.z,
			rod.global_position.x, rod.global_position.y, rod.global_position.z,
			rod_cs.global_position.x, rod_cs.global_position.y, rod_cs.global_position.z, dpos2,
			(rod.mesh as CylinderMesh).top_radius, (rod.mesh as CylinderMesh).height, rod_cyl.radius, rod_cyl.height])
		_check(dpos2 < 0.0001 and absf(rod_cyl.height - 1.85) < 0.001 and absf(rod_cyl.radius - 0.045) < 0.001,
			"743 vane pole collider is the visible rod (cyl r 0.045 h 1.85, pos delta %.5f)" % dpos2)
	# Vane head: does any rail-body shape cover the head boxes?
	var head_lo := vane.global_position + Vector3(-0.6, 1.10, -0.6)
	var head_hi := vane.global_position + Vector3(0.6, 1.75, 0.6)
	var covers := 0
	for cs6 in rshape.values():
		var c6 := cs6 as CollisionShape3D
		if c6.shape is BoxShape3D:
			var box := c6.shape as BoxShape3D
			var half := box.size * 0.5
			var a_lo := c6.global_position - half
			var a_hi := c6.global_position + half
			if a_hi.x >= head_lo.x and a_lo.x <= head_hi.x and a_hi.y >= head_lo.y and a_lo.y <= head_hi.y and a_hi.z >= head_lo.z and a_lo.z <= head_hi.z:
				covers += 1
	print("QA743 geom vane_head world_box_lo=(%.3f,%.3f,%.3f) hi=(%.3f,%.3f,%.3f) rail_box_shapes_overlapping_head=%d (rail boxes are at y %.2f..%.2f world)" % [
		head_lo.x, head_lo.y, head_lo.z, head_hi.x, head_hi.y, head_hi.z, covers,
		wp.global_position.y + 0.31 + 6.4 - 0.31, wp.global_position.y + 0.31 + 6.4 + 0.31])
	_check(covers == 0, "743 vane head (crossbar/arrow/fin/streamers, y %.2f..%.2f) has no collider shape" % [head_lo.y, head_hi.y])
	await _frames(20)

	# 3. Hollow: HollowOrbSolids742.
	_check(await _to_zone("hollow"), "743 loaded hollow")
	island = game.island
	var orb: StaticBody3D = island.find_child("HollowOrbSolids742", true, false) as StaticBody3D
	_check(orb != null, "743 HollowOrbSolids742 exists")
	if orb == null:
		return
	_check(orb.get_parent() == island, "743 HollowOrbSolids742 parent=%s (island root)" % String(orb.get_parent().name))
	_check(orb.collision_layer == 1 and orb.collision_mask == 0, "743 HollowOrbSolids742 layer=%d mask=%d" % [orb.collision_layer, orb.collision_mask])
	_check(not orb.is_in_group("camera_ignored_solids"), "743 HollowOrbSolids742 is NOT in camera_ignored_solids")
	var dress: Node3D = island.find_child("HollowDress727", true, false) as Node3D
	var seat_err := 0.0
	var stem_err := 0.0
	var mesh_err := 0.0
	var found_vis := 0
	for ch in orb.get_children():
		if not (ch is CollisionShape3D):
			continue
		var cs7 := ch as CollisionShape3D
		var nm7 := String(cs7.name)
		var cyl := cs7.shape as CylinderShape3D
		var is_seat := nm7.begins_with("GlowSeatShape")
		var idx := int(nm7.trim_prefix("GlowSeatShape" if is_seat else "GlowStemShape"))
		var vis: MeshInstance3D = null
		if dress != null:
			vis = dress.find_child(("GlowSeat%d" if is_seat else "GlowStem%d") % idx, true, false) as MeshInstance3D
		var dpos3 := 0.0
		var dmesh := 0.0
		if vis != null:
			found_vis += 1
			dpos3 = cs7.global_position.distance_to(vis.global_position)
			var vc := vis.mesh as CylinderMesh
			if vc != null:
				dmesh = absf(vc.top_radius - cyl.radius) + absf(vc.height - cyl.height)
				if is_seat:
					if dpos3 > seat_err:
						seat_err = dpos3
				else:
					if dpos3 > stem_err:
						stem_err = dpos3
				mesh_err = maxf(mesh_err, dmesh)
		print("QA743 geom orb name=%s r=%.3f h=%.3f y=%.3f centre=(%.4f,%.4f,%.4f) visible=%s vis_pos=(%.4f,%.4f,%.4f) dpos=%.5f dsize=%.5f" % [
			nm7, cyl.radius, cyl.height, cs7.position.y, cs7.global_position.x, cs7.global_position.y, cs7.global_position.z,
			String(vis.name) if vis != null else "-", vis.global_position.x if vis != null else 0.0,
			vis.global_position.y if vis != null else 0.0, vis.global_position.z if vis != null else 0.0, dpos3, dmesh])
	print("QA743 geom orb body shapes=%d visible_matched=%d seat_pos_err=%.5f stem_pos_err=%.5f size_err=%.5f" % [
		orb.get_child_count(), found_vis, seat_err, stem_err, mesh_err])
	_check(orb.get_child_count() == 12 and found_vis == 12 and seat_err < 0.0001 and stem_err < 0.0001 and mesh_err < 0.0001,
		"743 HollowOrbSolids742: 12 shapes on the 12 visible seat/stem centres (max seat %.5f, stem %.5f, size %.5f)" % [seat_err, stem_err, mesh_err])
	# Roll stands and wind perches per zone in the catalog.
	for zid: String in game.catalog.star_order:
		if not await _to_zone(zid):
			print("QA743 geom zone=%s LOAD FAILED" % zid)
			continue
		var isl2 = game.island
		var rs: Array = isl2.roll_stands
		print("QA743 geom zone=%s roll_stands=%d wind_perch=%s" % [zid, rs.size(), str(isl2.wind_perch != null)])
		await _frames(20)


func _child_names(node: Node, cls: String) -> Dictionary:
	var out := {}
	for ch in node.find_children("*", cls, true, false):
		out[String(ch.name)] = true
	return out


func _enabled_count(body: StaticBody3D) -> int:
	var n := 0
	for ch in body.get_children():
		if ch is CollisionShape3D and not (ch as CollisionShape3D).disabled:
			n += 1
	return n


func _enabled_in(arr: Array) -> int:
	var n := 0
	for cs: CollisionShape3D in arr:
		if not cs.disabled:
			n += 1
	return n


# --- walks ------------------------------------------------------------------


func _walk743() -> void:
	# Grove hoop: my own approaches.
	_check(await _to_zone("grove"), "743 walk loaded grove")
	var island = game.island
	var stand = get_first_node_in_group("roll_stands")
	var R: Vector3 = stand.ring_at
	var gy: float = _gy(island, R.x, R.z)
	print("QA743 walk hoop ring_at=(%.3f,%.3f,%.3f) ground=%.3f" % [R.x, R.y, R.z, gy])
	var approaches := [
		["hoop_from_n", Vector2(0.0, 2.6)],
		["hoop_from_s", Vector2(0.0, -2.6)],
		["hoop_from_nw", Vector2(-2.2, 2.0)],
		["hoop_from_se", Vector2(1.9, -1.9)],
	]
	for ap: Array in approaches:
		var off: Vector2 = ap[1]
		var sx: float = R.x + off.x
		var sz: float = R.z + off.y
		var gy0: float = _gy(island, sx, sz)
		var yaw := _yaw_from(Vector3(sx, 0, sz), Vector3(R.x, 0, R.z))
		await _place(sx, gy0 + 0.06, sz, yaw)
		var r := await _walk(110, yaw, R, true, -1, Vector3(R.x, 0, R.z), island, true)
		var end: Vector3 = r["end"]
		var flat := Vector2(end.x - R.x, end.z - R.z).length()
		print("QA743 %s start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) flat_min=%.3f flat_end=%.3f visible_outer_gap=%.3f hover=%.3f moved=%.2f through=%s" % [
			String(ap[0]), sx, gy0 + 0.06, sz, end.x, end.y, end.z, float(r["dmin"]), flat,
			flat - 0.84 - 0.33, float(r["hover"]), float(r["moved"]), str(flat < 0.84)])
		_check(float(r["dmin"]) > 1.0 and float(r["dmin"]) < 1.4, "743 %s: never inside the base ring (closest flat %.3f m from axis = %.3f m gap to the 0.84 m visible outer)" % [String(ap[0]), float(r["dmin"]), float(r["dmin"]) - 0.84 - 0.33])
	# Hoop walk-past at 0.5 / 1.5 m from the 0.92 m outer edge.
	var hover_max_hoop := 0.0
	for off_m: float in [0.5, 1.5]:
		var lat: float = 0.92 + off_m
		var sx2: float = R.x + lat
		var r2 := await _go_past("hoop_past_%03d" % int(off_m * 100.0), sx2, _gy(island, sx2, R.z + 1.3) + 0.06, R.z + 1.3, sx2, R.z - 1.3, R, island, false)
		hover_max_hoop = maxf(hover_max_hoop, float(r2["hover"]))
	# Hoop reachability (item 10).
	var hoop_top: float = R.y + 1.88
	var hoop_top_node: float = hoop_top + 0.02
	await _place(R.x, gy + 0.06, R.z + 1.30, _yaw_from(Vector3(R.x, 0, R.z + 1.30), R))
	var jg := await _walk(90, _yaw_from(Vector3(R.x, 0, R.z + 1.30), R), R, false, 2, Vector3.ZERO, null, false)
	print("QA743 hoop_jump_ground start_y=%.3f peak_y=%.4f rise=%.4f hoop_top_node_y=%.4f shortfall=%.4f" % [
		(jg["start"] as Vector3).y, float(jg["ymax"]), float(jg["ymax"]) - float((jg["start"] as Vector3).y), hoop_top_node, hoop_top_node - float(jg["ymax"])])
	var runs := [
		["hoop_run_from_n", Vector2(0.0, 2.6), 0],
		["hoop_run_from_n_220", Vector2(0.0, 2.2), 0],
		["hoop_run_from_s", Vector2(0.0, -2.6), 0],
		["hoop_run_from_nw", Vector2(-2.2, 2.0), 0],
		["hoop_run_from_e", Vector2(2.6, 0.0), 0],
		["hoop_run_from_e_220", Vector2(2.2, 0.0), 0],
		["hoop_run_from_e_320", Vector2(3.2, 0.0), 0],
		["hoop_run_from_e_delay12", Vector2(2.6, 0.0), 12],
		["hoop_run_from_n_delay12", Vector2(0.0, 2.6), 12],
		["hoop_run_from_s_delay12", Vector2(0.0, -2.6), 12],
	]
	var any_on_hoop := false
	for rn: Array in runs:
		var o2: Vector2 = rn[1]
		var delay: int = int(rn[2])
		var sx3: float = R.x + o2.x
		var sz3: float = R.z + o2.y
		var gy3: float = _gy(island, sx3, sz3)
		var yaw3 := _yaw_from(Vector3(sx3, 0, sz3), Vector3(R.x, 0, R.z))
		await _place(sx3, gy3 + 0.06, sz3, yaw3)
		var r3 := await _walk(130, yaw3, R, true, delay if delay == 0 else -1, Vector3.ZERO, island, false)
		if delay > 0:
			# Walk in for `delay` frames, then run-jump while still holding W.
			await _place(sx3, gy3 + 0.06, sz3, yaw3)
			_key(KEY_W, true)
			for i in delay:
				await physics_frame
			_key(KEY_SPACE, true)
			Input.action_press("jump")
			await _walk(120, yaw3, R, false, 0, Vector3.ZERO, island, false)
			_key(KEY_W, false)
			Input.action_release("forward")
			await _frames(12)
		var e3: Vector3 = explorer.global_position
		var flat3 := Vector2(e3.x - R.x, e3.z - R.z).length()
		var inside: bool = flat3 < 0.58
		var on_hoop: bool = absf(e3.y - hoop_top_node) < 0.12 and flat3 >= 0.55 and flat3 <= 1.15
		any_on_hoop = any_on_hoop or on_hoop
		print("QA743 %s delay=%d start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) flat_end=%.3f inside_base_ring=%s on_hoop=%s" % [
			String(rn[0]), delay, sx3, gy3 + 0.06, sz3, e3.x, e3.y, e3.z, flat3, str(inside), str(on_hoop)])
	# After a run that lands inside the base ring, jump out again (not trapped).
	if true:
		var ex_s := R.x + 2.6
		var gy_s: float = _gy(island, ex_s, R.z)
		var yaw_s := _yaw_from(Vector3(ex_s, 0, R.z), Vector3(R.x, 0, R.z))
		await _place(ex_s, gy_s + 0.06, R.z, yaw_s)
		await _walk(130, yaw_s, R, true, 0, Vector3.ZERO, island, false)
		var pi: Vector3 = explorer.global_position
		var flat_i := Vector2(pi.x - R.x, pi.z - R.z).length()
		await _walk(100, yaw_s, R, true, 0, Vector3.ZERO, island, false)
		var pe: Vector3 = explorer.global_position
		print("QA743 hoop_inside_then_jump landed_flat=%.3f landed_y=%.3f after_jump_end=(%.2f,%.2f,%.2f) flat=%.3f escaped=%s candidate_hoop_top=%.3f" % [
			flat_i, pi.y, pe.x, pe.y, pe.z, Vector2(pe.x - R.x, pe.z - R.z).length(),
			str(Vector2(pe.x - R.x, pe.z - R.z).length() > 1.0), hoop_top_node])
	await _place(R.x, gy + 0.06, R.z, 0.0)
	var ji := await _walk(90, 0.0, R, false, 2, Vector3.ZERO, null, false)
	print("QA743 hoop_jump_inside (teleported to ring centre) rise=%.4f peak_y=%.4f shortfall_to_hoop_top=%.4f end_flat=%.3f" % [
		float(ji["ymax"]) - float((ji["start"] as Vector3).y), float(ji["ymax"]), hoop_top_node - float(ji["ymax"]),
		Vector2((ji["end"] as Vector3).x - R.x, (ji["end"] as Vector3).z - R.z).length()])
	# Seated ball: drop onto it and jump at it.
	stand.s = stand.length
	stand.homed = true
	stand.lit = true
	stand._place_ball(0.0, false)
	stand._apply_gate()
	stand._apply_lit_look()
	await _frames(40)
	var ball_p: Vector3 = stand.ball_pos()
	var ball_top_node: float = ball_p.y + 0.55 + 0.02
	var db2 := await _drop(ball_p.x, ball_p.y + 0.55 + 0.5, ball_p.z, 90)
	var eb2: Vector3 = db2["end"]
	var flatb := Vector2(eb2.x - ball_p.x, eb2.z - ball_p.z).length()
	print("QA743 ball_drop_seated ball=(%.2f,%.2f,%.2f) top_node_y=%.3f end=(%.2f,%.2f,%.2f) flat_from_ball=%.3f on_ball=%s" % [
		ball_p.x, ball_p.y, ball_p.z, ball_top_node, eb2.x, eb2.y, eb2.z, flatb, str(flatb < 0.55 and eb2.y > ball_p.y + 0.8)])
	var sx4: float = ball_p.x
	var sz4: float = ball_p.z + 1.35
	await _place(sx4, gy + 0.06, sz4, _yaw_from(Vector3(sx4, 0, sz4), Vector3(ball_p.x, 0, ball_p.z)))
	var rj := await _walk(110, _yaw_from(Vector3(sx4, 0, sz4), Vector3(ball_p.x, 0, ball_p.z)), Vector3(ball_p.x, 0, ball_p.z), true, 0, Vector3.ZERO, island, false)
	var ej: Vector3 = rj["end"]
	print("QA743 ball_jump_from_135 start=(%.2f,%.2f,%.2f) peak_y=%.4f end=(%.2f,%.2f,%.2f) flat_from_ball=%.3f on_ball=%s" % [
		sx4, gy + 0.06, sz4, float(rj["ymax"]), ej.x, ej.y, ej.z, Vector2(ej.x - ball_p.x, ej.z - ball_p.z).length(),
		str(Vector2(ej.x - ball_p.x, ej.z - ball_p.z).length() < 0.55 and ej.y > ball_p.y + 0.8)])
	# Gate/nook reachability (gate closed first): jump at the closed gate, then
	# open the gate and walk into the nook through the doorway to the pedestal.
	var nook_at: Vector3 = stand.nook_at
	print("QA743 nook nook_at=(%.2f,%.2f,%.2f) gate=(%.2f,%.2f,%.2f)" % [nook_at.x, nook_at.y, nook_at.z,
		stand.gate.global_position.x, stand.gate.global_position.y, stand.gate.global_position.z])
	await _frames(20)

	# Falls perch.
	_check(await _to_zone("falls"), "743 walk loaded falls")
	island = game.island
	var wp: Node3D = island.wind_perch as Node3D
	var top: float = float(wp.get_meta("top"))
	await _place(PERCH.x, top + 0.20, PERCH.y, 0.0)
	await _frames(24)
	cap_y = explorer.global_position.y
	print("QA743 perch at=(%.2f,%.2f) top_meta=%.3f cap_stand_y=%.3f" % [PERCH.x, PERCH.y, top, cap_y])
	var dirs := [["rail_n", Vector2(0.0, 1.0)], ["rail_s", Vector2(0.0, -1.0)], ["rail_e", Vector2(1.0, 0.0)], ["rail_w", Vector2(-1.0, 0.0)]]
	for rl: Array in dirs:
		var dv: Vector2 = rl[1]
		var yaw2 := _yaw_from(Vector3(PERCH.x, 0, PERCH.y), Vector3(PERCH.x + dv.x, 0, PERCH.y + dv.y))
		await _place(PERCH.x, cap_y + 0.05, PERCH.y, yaw2)
		var r4 := await _walk(80, yaw2, Vector3(PERCH.x + dv.x * RAIL_AT, 0, PERCH.y + dv.y * RAIL_AT), true)
		var e4: Vector3 = r4["end"]
		var along := (e4.x - PERCH.x) * dv.x + (e4.z - PERCH.y) * dv.y
		var fell: bool = e4.y < cap_y - 0.5
		print("QA743 %s start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) along=%.3f rail_inner_face=1.68 gap_to_face=%.3f fell=%s" % [
			String(rl[0]), PERCH.x, cap_y + 0.05, PERCH.y, e4.x, e4.y, e4.z, along, 1.68 - along - 0.33, str(fell)])
		if String(rl[0]) == "rail_w":
			_check(fell and along > RAIL_AT, "743 rail_w: west bar still open (along %.3f, fell=%s) - the stated not-fixed item" % [along, str(fell)])
		else:
			_check(not fell and along > 1.25 and along < 1.42, "743 %s: rail stops the child on the cap (along %.3f, gap to face %.3f)" % [String(rl[0]), along, 1.68 - along - 0.33])
	var diag := Vector2(1.0, 1.0).normalized()
	var yawd := _yaw_from(Vector3(PERCH.x, 0, PERCH.y), Vector3(PERCH.x + diag.x, 0, PERCH.y + diag.y))
	await _place(PERCH.x, cap_y + 0.05, PERCH.y, yawd)
	var rd := await _walk(80, yawd, Vector3(PERCH.x + RAIL_AT, 0, PERCH.y + RAIL_AT), true)
	var ed: Vector3 = rd["end"]
	print("QA743 rail_ne end=(%.2f,%.2f,%.2f) dx=%.3f dz=%.3f fell=%s" % [ed.x, ed.y, ed.z, ed.x - PERCH.x, ed.z - PERCH.y, str(ed.y < cap_y - 0.5)])
	var rod_w := Vector3(PERCH.x + VANE_XZ.x, cap_y, PERCH.y + VANE_XZ.y)
	var vw := [["vane_w", Vector2(-1.1, 0.0)], ["vane_s", Vector2(0.0, -1.1)]]
	for vv: Array in vw:
		var o: Vector2 = vv[1]
		var sx5: float = PERCH.x + VANE_XZ.x + o.x
		var sz5: float = PERCH.y + VANE_XZ.y + o.y
		var yaw5 := _yaw_from(Vector3(sx5, 0, sz5), Vector3(PERCH.x + VANE_XZ.x, 0, PERCH.y + VANE_XZ.y))
		await _place(sx5, cap_y + 0.05, sz5, yaw5)
		var r5 := await _walk(70, yaw5, Vector3(PERCH.x + VANE_XZ.x, 0, PERCH.y + VANE_XZ.y), true)
		var e5: Vector3 = r5["end"]
		print("QA743 %s start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) rod_min=%.3f gap_to_rod=%.3f fell=%s" % [
			String(vv[0]), sx5, cap_y + 0.05, sz5, e5.x, e5.y, e5.z, float(r5["dmin"]), float(r5["dmin"]) - 0.045 - 0.33, str(e5.y < cap_y - 0.5)])
		_check(float(r5["dmin"]) > 0.30 and e5.y >= cap_y - 0.5, "743 %s: vane pole stops the child (rod axis %.3f m, gap %.3f)" % [String(vv[0]), float(r5["dmin"]), float(r5["dmin"]) - 0.045 - 0.33])
	# Walk-past on the cap: north rail at 0.5/1.5 m inside; vane pole at 0.5/1.5 m.
	var cap_short := 0.0
	var cap_lat := 0.0
	var cap_hover := 0.0
	var vpast := [["vane_past_050", 1.0, 0.0, 0.9, 0.9], ["vane_past_150", 0.0, 0.2, 1.0, 0.8]]
	for inside: float in [0.5, 1.5]:
		var pz: float = PERCH.y + RAIL_AT - inside
		var r6 := await _go_past("rail_past_%03d" % int(inside * 100.0), PERCH.x - 0.9, cap_y + 0.05, pz, PERCH.x + 0.8, pz, Vector3(PERCH.x, 0, PERCH.y + RAIL_AT), island, true)
		cap_short = maxf(cap_short, float(r6["short"]))
		cap_lat = maxf(cap_lat, float(r6["lateral"]))
	for vp: Array in vpast:
		var dx: float = float(vp[1])
		var z0: float = float(vp[2])
		var z1: float = float(vp[3])
		var r7 := await _go_past(String(vp[0]), PERCH.x + dx, cap_y + 0.05, PERCH.y + z0, PERCH.x + dx, PERCH.y + z1, rod_w, island, true)
		cap_short = maxf(cap_short, float(r7["short"]))
		cap_lat = maxf(cap_lat, float(r7["lateral"]))
	# Vane head overlap probe: stand where the north rail stops the child 0.45 m
	# west of the vane pole and read the head height against the capsule.
	var yaw_h := _yaw_from(Vector3(PERCH.x + 1.05, 0, PERCH.y - 0.8), Vector3(PERCH.x + 1.05, 0, PERCH.y + 2.0))
	await _place(PERCH.x + 1.05, cap_y + 0.05, PERCH.y - 0.6, yaw_h)
	var rh := await _walk(80, yaw_h, Vector3(PERCH.x + 1.05, 0, PERCH.y + 2.0), true)
	var eh: Vector3 = rh["end"]
	var vane_node: Node3D = island.find_child("PerchVane", true, false) as Node3D
	var vd := Vector2(eh.x - vane_node.global_position.x, eh.z - vane_node.global_position.z).length()
	var cross_y := vane_node.global_position.y + 1.62
	var stream_y := vane_node.global_position.y + 1.36
	print("QA743 vane_head stop=(%.2f,%.2f,%.2f) flat_to_vane_axis=%.3f crossbar_y=%.3f streamer_y=%.3f capsule_y=%.3f..%.3f crossbar_reach=0.525 capsule_at_stop_vs_crossbar=%.3f streamer_y_minus_cap=%.3f" % [
		eh.x, eh.y, eh.z, vd, cross_y, stream_y, cap_y, cap_y + 1.48, 0.525 - vd, stream_y - cap_y])
	await _frames(20)

	# Hollow seats and stems.
	_check(await _to_zone("hollow"), "743 walk loaded hollow")
	island = game.island
	var seats := _hollow_seats(island)
	var stop_min := 99.0
	var hover_max := 0.0
	var short_max := 0.0
	var lat_max := 0.0
	for s: Dictionary in seats:
		var c := Vector2(float(s["x"]), float(s["z"]))
		var radial: Vector2 = s["radial"]
		var tangent: Vector2 = s["tangent"]
		var gy4: float = float(s["gy"])
		# Radial in from 1.8 m outside.
		var p0 := c + radial * 1.8
		var yaw6 := _yaw_from(Vector3(p0.x, 0, p0.y), Vector3(c.x, 0, c.y))
		await _place(p0.x, _gy(island, p0.x, p0.y) + 0.06, p0.y, yaw6)
		var ra := await _walk(90, yaw6, Vector3(c.x, 0, c.y), true, -1, Vector3(c.x, 0, c.y), island, true)
		var ea: Vector3 = ra["end"]
		var da: float = float(ra["dmin"])
		# Tangential from -1.8 m.
		var q0 := c - tangent * 1.8
		var yaw7 := _yaw_from(Vector3(q0.x, 0, q0.y), Vector3(c.x, 0, c.y))
		await _place(q0.x, _gy(island, q0.x, q0.y) + 0.06, q0.y, yaw7)
		var rb := await _walk(90, yaw7, Vector3(c.x, 0, c.y), true, -1, Vector3(c.x, 0, c.y), island, true)
		var eb: Vector3 = rb["end"]
		var db: float = float(rb["dmin"])
		stop_min = minf(stop_min, minf(da, db))
		hover_max = maxf(hover_max, maxf(float(ra["hover"]), float(rb["hover"])))
		print("QA743 seat%d_in start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) axis_min=%.3f gap_to_seat_edge=%.3f hover=%.3f through=%s" % [
			int(s["i"]), p0.x, _gy(island, p0.x, p0.y) + 0.06, p0.y, ea.x, ea.y, ea.z, da, da - SEAT_R - 0.33, float(ra["hover"]), str(da < 0.30)])
		print("QA743 seat%d_tan start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) axis_min=%.3f gap_to_seat_edge=%.3f hover=%.3f through=%s" % [
			int(s["i"]), q0.x, _gy(island, q0.x, q0.y) + 0.06, q0.y, eb.x, eb.y, eb.z, db, db - SEAT_R - 0.33, float(rb["hover"]), str(db < 0.30)])
		_check(da >= 0.40 and db >= 0.40, "743 seat%d: seat/stem stop the child (radial min %.3f, tangent min %.3f m from the axis)" % [int(s["i"]), da, db])
		for off: float in [0.5, 1.5]:
			var p: Vector2 = c - radial * off
			var a0: Vector2 = p - tangent * 1.1
			var a1: Vector2 = p + tangent * 1.1
			var r8 := await _go_past("seat%d_past_%03d" % [int(s["i"]), int(off * 100.0)], a0.x, _gy(island, a0.x, a0.y) + 0.06, a0.y, a1.x, a1.y, Vector3(c.x, 0, c.y), island, false)
			short_max = maxf(short_max, float(r8["short"]))
			lat_max = maxf(lat_max, float(r8["lateral"]))
			hover_max = maxf(hover_max, float(r8["hover"]))
	print("QA743 hollow summary stop_min=%.3f hover_max=%.3f past_short_max=%.3f past_lateral_max=%.3f" % [stop_min, hover_max, short_max, lat_max])


func _hollow_seats(island) -> Array:
	var out: Array = []
	for i in LIGHT_ANGLES.size():
		var a := deg_to_rad(float(LIGHT_ANGLES[i]))
		var px: float = WISH.x + cos(a) * HOLLOW_RING_R
		var pz: float = WISH.y + sin(a) * HOLLOW_RING_R
		var gy: float = _gy(island, px, pz)
		out.append({"i": i, "x": px, "z": pz, "gy": gy, "radial": Vector2(cos(a), sin(a)), "tangent": Vector2(-sin(a), cos(a))})
	return out


# --- cage test: can a run-jump land inside the base ring, and can she leave? ---


func _cage743() -> void:
	_check(await _to_zone("grove"), "743 cage loaded grove")
	var island = game.island
	var stand = get_first_node_in_group("roll_stands")
	var R: Vector3 = stand.ring_at
	var gy: float = _gy(island, R.x, R.z)
	print("QA743 cage ring=(%.2f,%.2f,%.2f) ground=%.3f base_top_above_ground=%.3f hoop_bottom_above_ground=%.3f hoop_top_above_ground=%.3f capsule_h=1.48" % [
		R.x, R.y, R.z, gy, R.y + 0.50 - gy, R.y + 1.60 - gy, R.y + 1.88 - gy])
	var inside_list: Array = []
	for dist_m in [2.0, 2.2, 2.4, 2.5, 2.6, 2.7, 2.8, 3.0, 3.2, 3.4, 3.6]:
		var sx: float = R.x + dist_m
		var g0: float = _gy(island, sx, R.z)
		var yaw := _yaw_from(Vector3(sx, 0, R.z), Vector3(R.x, 0, R.z))
		await _place(sx, g0 + 0.06, R.z, yaw)
		var rr := await _walk(150, yaw, R, true, 0, Vector3.ZERO, island, false)
		var e: Vector3 = rr["end"]
		var flat := Vector2(e.x - R.x, e.z - R.z).length()
		var inside := flat < 0.58
		if inside:
			inside_list.append(Vector2(dist_m, flat))
		print("QA743 cage run_e dist=%.2f start=(%.2f,%.2f,%.2f) peak_y=%.3f end=(%.2f,%.2f,%.2f) flat_end=%.3f inside=%s" % [
			dist_m, sx, g0 + 0.06, R.z, float(rr["ymax"]), e.x, e.y, e.z, flat, str(inside)])
	for delay in [0, 4, 8, 12, 16]:
		var sx2: float = R.x + 3.0
		var g1: float = _gy(island, sx2, R.z)
		var yaw2 := _yaw_from(Vector3(sx2, 0, R.z), Vector3(R.x, 0, R.z))
		await _place(sx2, g1 + 0.06, R.z, yaw2)
		_key(KEY_W, true)
		for i in delay:
			await physics_frame
		_key(KEY_SPACE, true)
		Input.action_press("jump")
		for i in 130:
			if explorer.velocity.y < 0.0 and Input.is_action_pressed("jump"):
				_key(KEY_SPACE, false)
			await physics_frame
		_key(KEY_W, false)
		_key(KEY_SPACE, false)
		Input.action_release("forward")
		Input.action_release("jump")
		await _frames(12)
		var e2: Vector3 = explorer.global_position
		var flat2 := Vector2(e2.x - R.x, e2.z - R.z).length()
		var inside2 := flat2 < 0.58
		if inside2:
			inside_list.append(Vector2(3.0, flat2))
		print("QA743 cage run_e_300 delay=%d start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) flat_end=%.3f inside=%s" % [
			delay, sx2, g1 + 0.06, R.z, e2.x, e2.y, e2.z, flat2, str(inside2)])
	# Put her inside the cage the way the run did and try to leave: walk each of
	# 8 directions with a jump, then hold a long W+jump run, then walk alone.
	print("QA743 cage inside_landings=%d" % inside_list.size())
	var sx3: float = R.x + 2.6
	var g3: float = _gy(island, sx3, R.z)
	var yaw3 := _yaw_from(Vector3(sx3, 0, R.z), Vector3(R.x, 0, R.z))
	await _place(sx3, g3 + 0.06, R.z, yaw3)
	await _walk(150, yaw3, R, true, 0, Vector3.ZERO, island, false)
	var landed: Vector3 = explorer.global_position
	var landed_flat := Vector2(landed.x - R.x, landed.z - R.z).length()
	print("QA743 cage landed inside=(%.2f,%.2f,%.2f) flat=%.3f" % [landed.x, landed.y, landed.z, landed_flat])
	var best_flat := 0.0
	var best_y := -99.0
	for k in 8:
		var ang := TAU * float(k) / 8.0
		var dirv := Vector2(cos(ang), sin(ang))
		var yaw4 := _yaw_from(Vector3(R.x, 0, R.z), Vector3(R.x + dirv.x, 0, R.z + dirv.y))
		await _place(R.x + dirv.x * landed_flat * -1.0, landed.y, R.z + dirv.y * landed_flat * -1.0, yaw4)
		# place is above; restore the landed spot (the ring centre offset)
		explorer.global_position = Vector3(R.x - dirv.x * 0.05, landed.y, R.z - dirv.y * 0.05)
		explorer.rotation.y = yaw4
		await _frames(6)
		var re := await _walk(140, yaw4, R, true, 0, Vector3.ZERO, island, false)
		var ee: Vector3 = re["end"]
		var ff := Vector2(ee.x - R.x, ee.z - R.z).length()
		best_flat = maxf(best_flat, ff)
		best_y = maxf(best_y, float(re["ymax"]))
		print("QA743 cage escape dir=%d end=(%.2f,%.2f,%.2f) flat=%.3f peak_y=%.3f" % [k, ee.x, ee.y, ee.z, ff, float(re["ymax"])])
	# One more: land inside again, then hold W+Space for 400 frames to the east.
	await _place(sx3, g3 + 0.06, R.z, yaw3)
	await _walk(150, yaw3, R, true, 0, Vector3.ZERO, island, false)
	var l2: Vector3 = explorer.global_position
	var east_yaw := _yaw_from(Vector3(R.x, 0, R.z), Vector3(R.x + 1.0, 0, R.z))
	await _place(R.x, l2.y, R.z, east_yaw)
	explorer.global_position = Vector3(l2.x, l2.y, l2.z)
	await _frames(4)
	var long := await _walk(400, east_yaw, R, true, 0, Vector3.ZERO, island, false)
	var le: Vector3 = long["end"]
	print("QA743 cage long_hold_east start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) flat=%.3f peak_y=%.3f" % [
		l2.x, l2.y, l2.z, le.x, le.y, le.z, Vector2(le.x - R.x, le.z - R.z).length(), float(long["ymax"])])
	print("QA743 cage summary inside_landings=%d escape_best_flat=%.3f escape_best_peak_y=%.3f base_top_world=%.3f hoop_bottom_world=%.3f" % [
		inside_list.size(), best_flat, best_y, R.y + 0.50, R.y + 1.60])


# --- sweep ------------------------------------------------------------------


## Walk straight at a point in `at` from `from_dist` away along `dir` (unit 2D).
## Reports whether she ends inside `r` of the point (pass-through) or stops.
func _into(label: String, x: float, z: float, dir: Vector2, from_dist: float, r: float, island, frames := 100) -> void:
	var sx: float = x + dir.x * from_dist
	var sz: float = z + dir.y * from_dist
	var gy0: float = _gy(island, sx, sz)
	var yaw := _yaw_from(Vector3(sx, 0, sz), Vector3(x, 0, z))
	await _place(sx, gy0 + 0.06, sz, yaw)
	var rr := await _walk(frames, yaw, Vector3(x, 0, z), true, -1, Vector3(x, 0, z), island, true)
	var e: Vector3 = rr["end"]
	var dist := Vector2(e.x - x, e.z - z).length()
	var fwd := Vector3(-dir.x, 0.0, -dir.y)
	var beyond := (Vector3(e.x - sx, 0.0, e.z - sz)).dot(fwd) - from_dist
	var passed := beyond > 0.05
	print("QA743 sweep %s target=(%.2f,%.2f) r=%.2f start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) dist_to_centre=%.3f beyond_target=%.3f moved=%.2f hover=%.3f PASSED_CENTRE=%s" % [
		label, x, z, r, sx, gy0 + 0.06, sz, e.x, e.y, e.z, dist, beyond, float(rr["moved"]), float(rr["hover"]), str(passed)])


func _sweep743() -> void:
	# Hollow.
	_check(await _to_zone("hollow"), "743 sweep loaded hollow")
	var island = game.island
	print("QA743 sweep hollow layer1_bodies=%d" % island.find_children("*", "StaticBody3D", true, false).filter(func(b): return (b as StaticBody3D).collision_layer == 1).size())
	await _into("hollow_moonsolid0", 8.63, 17.88, Vector2(0.0, 1.0), 2.2, 0.50, island)
	await _into("hollow_moonsolid2", 15.12, 21.63, Vector2(0.0, -1.0), 2.2, 0.58, island)
	await _into("hollow_seat_kerb0", 7.30, 8.70, Vector2(-1.0, 0.0), 1.8, 0.55, island)
	await _into("hollow_seat_kerb180", -7.30, 8.70, Vector2(1.0, 0.0), 1.8, 0.55, island)
	await _into("hollow_hourglass", 5.80, 22.50, Vector2(1.0, 0.0), 1.9, 0.55, island)
	await _into("hollow_wish_lantern_centre", 0.0, 8.70, Vector2(1.0, 0.0), 1.9, 0.45, island)
	await _into("hollow_wish_lantern_w", -5.40, 24.70, Vector2(1.0, 0.0), 1.9, 0.45, island)
	await _into("hollow_wish_lantern_e", 4.70, 10.90, Vector2(0.0, 1.0), 1.9, 0.45, island)
	await _into("hollow_loose_stone", 20.25, 25.21, Vector2(-1.0, 0.0), 2.2, 0.55, island)
	await _into("hollow_friend1", 16.00, 13.00, Vector2(0.0, 1.0), 2.6, 1.10, island)
	await _into("hollow_curio0", 9.50, 7.40, Vector2(0.0, 1.0), 2.2, 0.55, island)
	await _into("hollow_honey_sculpt", 1.17, 25.86, Vector2(0.0, 1.0), 1.8, 0.45, island)
	await _into("hollow_path_lantern_12", 0.80, 12.00, Vector2(-1.0, 0.0), 1.6, 0.15, island)
	await _into("hollow_return_lantern", 22.00, 30.00, Vector2(1.0, 0.0), 5.0, 2.0, island)
	await _frames(20)
	# Grove roll stand area.
	_check(await _to_zone("grove"), "743 sweep loaded grove")
	island = game.island
	var stand = get_first_node_in_group("roll_stands")
	var R: Vector3 = stand.ring_at
	# Trough near rail: cross the trough at z = -1.0 from west to east.
	var gy1: float = _gy(island, 31.6, -1.0)
	await _place(31.6, gy1 + 0.06, -1.0, _yaw_from(Vector3(31.6, 0, -1.0), Vector3(36.4, 0, -1.0)))
	var rc1 := await _walk(140, _yaw_from(Vector3(31.6, 0, -1.0), Vector3(36.4, 0, -1.0)), Vector3(31.6, 0, -1.0), true)
	var ec1: Vector3 = rc1["end"]
	print("QA743 sweep grove_trough_rails start=(31.60,%.2f,-1.00) end=(%.2f,%.2f,%.2f) moved=%.2f crossed=%s (visible rails at x 33.17 and 34.83, 0.14 m high)" % [
		gy1 + 0.06, ec1.x, ec1.y, ec1.z, float(rc1["moved"]), str(ec1.x > 35.5)])
	# Start end stop at z = 4.28 (0.20 m high): walk across it along the trough.
	var gy2: float = _gy(island, 34.0, 6.2)
	await _place(34.0, gy2 + 0.06, 6.2, _yaw_from(Vector3(34.0, 0, 6.2), Vector3(34.0, 0, 2.0)))
	var rc2 := await _walk(120, _yaw_from(Vector3(34.0, 0, 6.2), Vector3(34.0, 0, 2.0)), Vector3(34.0, 0, 6.2), true)
	var ec2: Vector3 = rc2["end"]
	print("QA743 sweep grove_start_end_stop start=(34.00,%.2f,6.20) end=(%.2f,%.2f,%.2f) moved=%.2f crossed=%s (visible stop at z 4.17..4.39, 0.20 m high; ball holds her at 1.20 m unless homed)" % [
		gy2 + 0.06, ec2.x, ec2.y, ec2.z, float(rc2["moved"]), str(ec2.z < 3.8)])
	# Nook back wall from outside (west).
	var nook_at: Vector3 = stand.nook_at
	var gy3: float = _gy(island, nook_at.x - 2.4, nook_at.z)
	await _place(nook_at.x - 2.4, gy3 + 0.06, nook_at.z, _yaw_from(Vector3(nook_at.x - 2.4, 0, nook_at.z), Vector3(nook_at.x, 0, nook_at.z)))
	var rc3 := await _walk(110, _yaw_from(Vector3(nook_at.x - 2.4, 0, nook_at.z), Vector3(nook_at.x, 0, nook_at.z)), Vector3(nook_at.x, 0, nook_at.z), true)
	var ec3: Vector3 = rc3["end"]
	print("QA743 sweep grove_nook_backwall start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) dist_to_nook_centre=%.3f blocked_outside=%s" % [
		nook_at.x - 2.4, gy3 + 0.06, nook_at.z, ec3.x, ec3.y, ec3.z, Vector2(ec3.x - nook_at.x, ec3.z - nook_at.z).length(),
		str(Vector2(ec3.x - nook_at.x, ec3.z - nook_at.z).length() > 1.0)])
	# Home the stand (ball to the ring, gate sinks), then walk into the nook from
	# the doorway to the visible nook pedestal (0.42 m cube, 0.52 m high, at the
	# nook centre - visible, no body of its own).
	stand.s = stand.length
	stand.homed = true
	stand.lit = true
	stand._place_ball(0.0, false)
	stand._apply_gate()
	stand._apply_lit_look()
	await _frames(40)
	var p_sx: float = nook_at.x + 0.72
	var gy5: float = _gy(island, p_sx, nook_at.z)
	var yaw5 := _yaw_from(Vector3(p_sx, 0, nook_at.z), Vector3(nook_at.x, 0, nook_at.z))
	await _place(p_sx, gy5 + 0.06, nook_at.z, yaw5)
	var rc5 := await _walk(90, yaw5, Vector3(nook_at.x, 0, nook_at.z), true)
	var ec5: Vector3 = rc5["end"]
	print("QA743 sweep grove_nook_pedestal (homed) start=(%.2f,%.2f,%.2f) nook_centre=(%.2f,%.2f,%.2f) pedestal_r=0.21 contact_if_solid=%.2f end=(%.2f,%.2f,%.2f) dist_to_centre=%.3f beyond=%s" % [
		p_sx, gy5 + 0.06, nook_at.z, nook_at.x, nook_at.y, nook_at.z, nook_at.x + 0.21 + 0.33, ec5.x, ec5.y, ec5.z,
		Vector2(ec5.x - nook_at.x, ec5.z - nook_at.z).length(), str(ec5.x < nook_at.x - 0.10)])
	await _frames(20)
	# Falls perch cap: all visible solid things (rails, vane pole, vane head).
	_check(await _to_zone("falls"), "743 sweep loaded falls")
	island = game.island
	var wp: Node3D = island.wind_perch as Node3D
	await _place(PERCH.x, float(wp.get_meta("top")) + 0.20, PERCH.y, 0.0)
	await _frames(24)
	cap_y = explorer.global_position.y
	print("QA743 sweep falls_cap cap_y=%.3f" % cap_y)
	await _frames(20)
