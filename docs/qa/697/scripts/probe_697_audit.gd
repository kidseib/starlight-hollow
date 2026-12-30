extends "res://tools/qa/qa_base.gd"

## Piece 697 audit probe (read-only, independent of the 695b probe maths).
## It reads the real TorusMesh parameters and world transform, the real
## Explorer capsule shape and the visible child model bounds, samples the torus
## surface densely (360 x 90) transformed by the mesh's own global transform,
## and walks the child with real W input into the ball from behind (real push
## to the seat) and from all four sides (back/front/left/right) in the lit
## state. It prints the capsule-to-torus clearance (dense surface, negative =
## overlap) at rest, plus a per-physics-frame trace while W is held.
## Env: STARLIGHT_QA_697_STILLS = stills folder (empty = no stills).
## Prints lines tagged AUDIT697.

const HOURS := ["green-noon", "dusk", "night"]
const RAIL_INNER := 0.75
const RAIL_OUTER := 0.91
const RAIL_TOP := 0.14
const STOP_TOP := 0.20
const STOP_ALONG := 0.28
const STOP_HALF_T := 0.11
const STOP_HALF_W := 0.83

var stand = null
var stills_dir := ""
var cap_shape: CollisionShape3D = null
var cap_r := -1.0
var side := Vector3.ZERO


func _scenario() -> void:
	stills_dir = OS.get_environment("STARLIGHT_QA_697_STILLS")
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	game._load_island("grove")
	await _wait_island("grove")
	_force_play()
	game.hud.visible = false
	stand = root.get_tree().get_first_node_in_group("roll_stands")
	if stand == null:
		_check(false, "Grove roll stand present")
		_complete()
		return
	side = Vector3.UP.cross(stand.dir).normalized()
	_capsule_facts()
	_child_model_facts()
	_ring_facts("unlit")
	game.island.hour.apply_hour("green-noon", false)
	await _seconds(0.4)
	# --- real push: start 2.5 m behind the ball, hold W to the seat.
	var start: Vector3 = stand.ball_pos() - stand.dir * 2.5
	await _place(start.x, start.z, atan2(-stand.dir.x, -stand.dir.z))
	await _seconds(0.3)
	var t0 := Time.get_ticks_msec()
	var first_move_ms := -1
	var s0: float = stand.s
	_key(KEY_W, true)
	while not bool(stand.lit) and Time.get_ticks_msec() - t0 < 12000:
		await physics_frame
		if first_move_ms < 0 and float(stand.s) > s0 + 0.01:
			first_move_ms = Time.get_ticks_msec() - t0
	_key(KEY_W, false)
	var lit_ms := Time.get_ticks_msec() - t0
	await _seconds(0.6)
	_check(bool(stand.homed) and bool(stand.lit), "Real W push seats the stone and lights the ring (%d ms)" % lit_ms)
	print("AUDIT697 push lit_ms=%d first_move_ms=%d s=%.3f homed=%s lit=%s" % [lit_ms, first_move_ms, float(stand.s), str(stand.homed), str(stand.lit)])
	_report("after_seat")
	_ring_facts("lit")
	# Walk in from behind until the stand holds her (real W, then stop).
	await _hold_walk("back", -stand.dir, true)
	_report("held_back")
	# --- the four sides with real W, lit state.
	for entry in [["front", stand.dir], ["left", side], ["right", -side], ["back", -stand.dir]]:
		var vec: Vector3 = entry[1]
		await _hold_walk(String(entry[0]), vec, false)
	# --- glow and lit look facts.
	var glow := stand.ring_node.get_node_or_null("RingGlow") as OmniLight3D
	if glow != null:
		print("AUDIT697 glow parent=%s energy=%.3f range=%.2f atten=%.2f shadow=%s pos=%s color=%s" % [
			glow.get_parent().name, glow.light_energy, glow.omni_range, glow.omni_attenuation,
			str(glow.shadow_enabled), str(glow.position), glow.light_color.to_html(false)])
	print("AUDIT697 lit scale=%.3f emission=%s energy=%.2f albedo=%s" % [
		float(stand.ring_mesh.scale.x), str(stand.gold_mat.emission_enabled),
		float(stand.gold_mat.emission_energy_multiplier), stand.gold_mat.albedo_color.to_html(false)])
	var mc: Dictionary = stand.mesh_cost()
	print("AUDIT697 stand draws=%d tris=%d" % [int(mc.draws), int(mc.tris)])
	if not stills_dir.is_empty() and DisplayServer.get_name() != "headless":
		await _stills()
	_complete()


func _capsule_facts() -> void:
	var shapes: Array = explorer.find_children("*", "CollisionShape3D", true, false)
	var n_cap := 0
	for n in shapes:
		var cs := n as CollisionShape3D
		if cs.shape is CapsuleShape3D and n_cap == 0:
			cap_shape = cs
			cap_r = float((cs.shape as CapsuleShape3D).radius)
			n_cap += 1
	print("AUDIT697 capsule nodes=%d capsules=%d radius=%.3f height=%.3f node=%s" % [
		shapes.size(), n_cap, cap_r, float((cap_shape.shape as CapsuleShape3D).height), str(cap_shape.get_path())])
	_check(cap_shape != null and absf(cap_r - 0.33) < 0.001, "Explorer capsule shape radius is %.3f m" % cap_r)


## Visible child model bounds in the explorer's local frame (for the transient
## question: the capsule is the collision skin, the model is narrower).
func _child_model_facts() -> void:
	var pb := explorer.get_node_or_null("PlayerBody")
	if pb == null:
		print("AUDIT697 model PlayerBody missing")
		return
	var mn := Vector3(999, 999, 999)
	var mx := Vector3(-999, -999, -999)
	var inv: Transform3D = explorer.global_transform.affine_inverse()
	for n in pb.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var rel: Transform3D = inv * mi.global_transform
		var bb: AABB = mi.mesh.get_aabb()
		for k in 8:
			var lp: Vector3 = rel * bb.get_endpoint(k)
			mn = Vector3(minf(mn.x, lp.x), minf(mn.y, lp.y), minf(mn.z, lp.z))
			mx = Vector3(maxf(mx.x, lp.x), maxf(mx.y, lp.y), maxf(mx.z, lp.z))
	print("AUDIT697 model local_aabb=(%.2f,%.2f,%.2f)-(%.2f,%.2f,%.2f) half_x=%.3f half_z=%.3f (mesh incl. held item)" % [
		mn.x, mn.y, mn.z, mx.x, mx.y, mx.z, maxf(absf(mn.x), absf(mx.x)), maxf(absf(mn.z), absf(mx.z))])
	# Visible model radial extent at the hoop's height band (local y 0.14..0.40).
	var leg_r := 0.0
	var leg_n := 0
	for n in pb.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var rel: Transform3D = inv * mi.global_transform
		for v in mi.mesh.get_faces():
			var lp: Vector3 = rel * v
			if lp.y >= 0.14 and lp.y <= 0.40:
				leg_r = maxf(leg_r, sqrt(lp.x * lp.x + lp.z * lp.z))
				leg_n += 1
	print("AUDIT697 model radial_at_hoop_height(0.14..0.40)=%.3f m over %d face points" % [leg_r, leg_n])


## Dense sample of the real torus surface (mesh local grid through the mesh's
## own world transform): outer/inner radius, lowest height, lowest height over
## the rail tops and over the far end stop.
func _ring_facts(tag: String) -> void:
	var mi: MeshInstance3D = stand.ring_mesh
	var tr: TorusMesh = mi.mesh as TorusMesh
	var xt: Transform3D = mi.global_transform
	var rc: Vector3 = stand.ring_at
	var max_rho := 0.0
	var min_rho := 999.0
	var min_y := 999.0
	var max_y := -999.0
	var min_y_rail := 999.0
	var min_y_stop := 999.0
	var n := 0
	for i in 360:
		var th := TAU * float(i) / 360.0
		for j in 90:
			var ph := TAU * float(j) / 90.0
			var lp := Vector3((float(tr.outer_radius) + float(tr.inner_radius)) * 0.5 + (float(tr.outer_radius) - float(tr.inner_radius)) * 0.5 * cos(ph), 0.0, 0.0)
			var radius := (float(tr.outer_radius) + float(tr.inner_radius)) * 0.5 + (float(tr.outer_radius) - float(tr.inner_radius)) * 0.5 * cos(ph)
			lp = Vector3(radius * cos(th), (float(tr.outer_radius) - float(tr.inner_radius)) * 0.5 * sin(ph), radius * sin(th))
			var w: Vector3 = xt * lp
			var rel: Vector3 = w - rc
			var rho := Vector2(rel.x, rel.z).length()
			var lat := absf(rel.dot(side))
			var along := rel.dot(stand.dir)
			max_rho = maxf(max_rho, rho)
			min_rho = minf(min_rho, rho)
			min_y = minf(min_y, rel.y)
			max_y = maxf(max_y, rel.y)
			if lat >= RAIL_INNER and lat <= RAIL_OUTER:
				min_y_rail = minf(min_y_rail, rel.y)
			if lat <= STOP_HALF_W and along <= -(STOP_ALONG - STOP_HALF_T) and along >= -(STOP_ALONG + STOP_HALF_T):
				min_y_stop = minf(min_y_stop, rel.y)
			n += 1
	print("AUDIT697 ring=%s samples=%d scale=%.3f surf_outer_rho=%.4f surf_inner_rho=%.4f surf_low_y=%.4f surf_high_y=%.4f low_over_rail=%.4f rail_top=%.3f (clear %.4f) low_over_far_stop=%.4f stop_top=%.3f | torus inner_r=%.3f outer_r=%.3f mesh_pos_y=%.3f" % [
		tag, n, float(mi.scale.x), max_rho, min_rho, min_y, max_y, min_y_rail, RAIL_TOP, min_y_rail - RAIL_TOP, min_y_stop, STOP_TOP,
		float(tr.inner_radius), float(tr.outer_radius), float(mi.position.y)])


## Real W walk from 2.4 m out on `vec` toward the ring centre. Records the
## per-physics-frame flat distance while W is held (trace=true prints it),
## then measures after release.
func _hold_walk(what: String, vec: Vector3, trace: bool) -> void:
	var rc: Vector3 = stand.ring_at
	var from: Vector3 = rc + vec * 2.4
	await _place(from.x, from.z, atan2(-(rc.x - from.x), -(rc.z - from.z)))
	await _seconds(0.25)
	_key(KEY_W, true)
	for i in 90:
		await physics_frame
	var m1 := _measure_now("held_w_" + what, false)
	if trace:
		var flats: Array = []
		var clears: Array = []
		for i in 40:
			await physics_frame
			var bp: Vector3 = stand.ball_pos()
			var p: Vector3 = explorer.global_position
			flats.append(Vector2(p.x - bp.x, p.z - bp.z).length())
			clears.append(_capsule_clearance())
		var fmin := 99.0
		var fmax := 0.0
		var cmin := 99.0
		var over := 0
		for k in flats.size():
			fmin = minf(fmin, float(flats[k]))
			fmax = maxf(fmax, float(flats[k]))
			cmin = minf(cmin, float(clears[k]))
			if float(clears[k]) < 0.0:
				over += 1
		var series := ""
		for k in mini(flats.size(), 16):
			series += "%.3f " % float(flats[k])
		print("AUDIT697 trace side=%s frames=%d flat_min=%.3f flat_max=%.3f capsule_clear_min=%.4f frames_with_overlap=%d first16=[%s]" % [
			what, flats.size(), fmin, fmax, cmin, over, series])
	_key(KEY_W, false)
	await _seconds(0.35)
	var m2 := _measure_now("released_" + what, true)
	print("AUDIT697 side=%s during_W flat_ball=%.3f flat_ring=%.3f cap_clear=%.4f | after_release flat_ball=%.3f flat_ring=%.3f cap_clear=%.4f" % [
		what, m1.x, m1.y, m1.z, m2.x, m2.y, m2.z])


func _measure_now(tag: String, want_check: bool) -> Vector3:
	var bp: Vector3 = stand.ball_pos()
	var rc: Vector3 = stand.ring_at
	var p: Vector3 = cap_shape.global_position
	var flat_ball := Vector2(p.x - bp.x, p.z - bp.z).length()
	var flat_ring := Vector2(p.x - rc.x, p.z - rc.z).length()
	var clear := _capsule_clearance()
	if want_check:
		_check(clear >= 0.0, "Capsule clear of the torus at rest (%s): %.4f m on the dense torus surface" % [tag, clear])
	return Vector3(flat_ball, flat_ring, clear)


func _report(tag: String) -> void:
	var bp: Vector3 = stand.ball_pos()
	var rc: Vector3 = stand.ring_at
	var p: Vector3 = cap_shape.global_position
	var flat_ball := Vector2(p.x - bp.x, p.z - bp.z).length()
	var flat_ring := Vector2(p.x - rc.x, p.z - rc.z).length()
	var clear := _capsule_clearance()
	print("AUDIT697 state=%s child=(%.2f,%.2f) capsule_node=(%.2f,%.3f,%.2f) ball=(%.2f,%.2f) ring=(%.2f,%.2f) flat_ball=%.3f flat_ring=%.3f capsule_clear=%.4f capsule_r=%.3f" % [
		tag, explorer.global_position.x, explorer.global_position.z, p.x, p.y, p.z, bp.x, bp.z, rc.x, rc.z,
		flat_ball, flat_ring, clear, cap_r])


## Smallest distance from the real capsule (vertical axis segment, radius r)
## to the real torus surface, sampled 360 x 90 through the mesh's own world
## transform. Negative = overlap.
func _capsule_clearance() -> float:
	var mi: MeshInstance3D = stand.ring_mesh
	var tr: TorusMesh = mi.mesh as TorusMesh
	var xt: Transform3D = mi.global_transform
	var r := cap_r
	var h := float((cap_shape.shape as CapsuleShape3D).height)
	var c: Vector3 = cap_shape.global_position
	var y0 := c.y - (h * 0.5 - r)
	var y1 := c.y + (h * 0.5 - r)
	var major: float = (float(tr.outer_radius) + float(tr.inner_radius)) * 0.5
	var tube: float = (float(tr.outer_radius) - float(tr.inner_radius)) * 0.5
	var best := 999.0
	for i in 360:
		var th := TAU * float(i) / 360.0
		var cth := cos(th)
		var sth := sin(th)
		for j in 90:
			var ph := TAU * float(j) / 90.0
			var radius := major + tube * cos(ph)
			var w: Vector3 = xt * Vector3(radius * cth, tube * sin(ph), radius * sth)
			var hd := Vector2(w.x - c.x, w.z - c.z).length()
			var dy := 0.0
			if w.y < y0:
				dy = y0 - w.y
			elif w.y > y1:
				dy = w.y - y1
			best = minf(best, sqrt(hd * hd + dy * dy) - r)
	return best


func _stills() -> void:
	var back: Vector3 = stand.ring_at - stand.dir * 2.4
	for hour in HOURS:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.5)
		await _place(back.x, back.z, atan2(-stand.dir.x, -stand.dir.z))
		_key(KEY_W, true)
		for i in 75:
			await physics_frame
		_key(KEY_W, false)
		await _seconds(0.5)
		_aim_shot_at(stand.ring_at + Vector3(0.0, 0.30, 0.0))
		await _seconds(0.4)
		game.hud.visible = false
		await _still("697-lit-%s-hold-chase.png" % hour)
		_report("still_" + hour)
		var cam := Camera3D.new()
		cam.fov = 50.0
		cam.near = 0.1
		cam.far = 120.0
		root.add_child(cam)
		var cpos: Vector3 = stand.ring_at + Vector3(3.4, 0.0, -0.8)
		cpos.y = float(game.island._ground_at(cpos.x, cpos.z)) + 1.55
		cam.global_position = cpos
		var target: Vector3 = stand.ring_at + Vector3(0.0, 0.28, 1.20 * 0.45)
		cam.look_at(target, Vector3.UP)
		cam.make_current()
		for i in 4:
			await process_frame
		game.hud.visible = false
		await _still("697-lit-%s-hold-side.png" % hour)
		explorer.camera.make_current()
		cam.queue_free()
		await _seconds(0.2)


func _place(x: float, z: float, yaw: float) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(x, game.island._ground_at(x, z) + 0.06, z)
	explorer.rotation.y = yaw
	explorer.look_pitch = -0.15
	explorer._chase_started = false
	for i in 14:
		await physics_frame


func _wait_island(id: String) -> void:
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == id and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	_force_play()
	game.hud.visible = false


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _still(name_text: String) -> void:
	if stills_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_png(stills_dir.path_join(name_text))
