extends "res://tools/qa/qa_base.gd"

## Piece 698: Grove stand - hoop clear of the child capsule and readable from the path.
## Reads the real TorusMesh through ring_mesh.global_transform and the real Explorer
## CapsuleShape3D. Prints: torus facts (unlit + lit), stop/rail/stone clearance,
## capsule clearance at rest and with real W held on all four sides, and ring
## screen box / visible pixels / brightness at path views (all hours), in the
## unlit approach state and the lit seated state.
## Env: none required; stills go to out_dir when windowed.
## Prints lines tagged R698.

const HOURS := ["green-noon", "dusk", "night"]
const ELBOW := Vector3(18.0, 0.0, 12.0)
const TRAIL_SPOT := Vector3(29.0, 0.0, 7.0)
const RAIL_INNER := 0.75
const RAIL_OUTER := 0.91
const RAIL_TOP := 0.14
const STOP_TOP := 0.20
const STOP_ALONG := 0.28
const STOP_HALF_T := 0.11
const STOP_HALF_W := 0.83

var stand = null
var cap_shape: CollisionShape3D = null
var cap_r := -1.0
var arrival_pos := Vector3.ZERO
var arrival_yaw := 0.0
var elbow_pos := Vector3(18.0, 0.0, 14.5)
var walk_yaw := 0.0
var side := Vector3.ZERO
var ring_points: Array = []


func _scenario() -> void:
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
	var mc: Dictionary = stand.mesh_cost()
	var mats: int = _mats()
	var lights: int = _lights_in(stand)
	print("R698 stand draws=%d tris=%d materials=%d lights=%d" % [int(mc.draws), int(mc.tris), mats, lights])
	_check(int(mc.draws) == 8 and int(mc.tris) == 1308 and mats == 3 and lights == 1,
		"Stand cost unchanged: %d draws, %d tris, %d materials, %d light" % [int(mc.draws), int(mc.tris), mats, lights])
	var glow := stand.ring_node.get_node_or_null("RingGlow") as OmniLight3D
	if glow != null:
		print("R698 glow color=%s energy=%.3f range=%.2f atten=%.2f shadow=%s pos=%s" % [
			glow.light_color.to_html(false), glow.light_energy, glow.omni_range, glow.omni_attenuation,
			str(glow.shadow_enabled), str(glow.position)])
		_check(glow.light_color.to_html(false) == "efdfb4" and glow.light_energy > 0.0 and is_equal_approx(glow.omni_range, 5.0)
			and is_equal_approx(glow.omni_attenuation, 1.6) and not glow.shadow_enabled and glow.position.is_equal_approx(Vector3(0.0, 0.45, 0.0)),
			"RingGlow: #efdfb4, energy %.2f, 5 m, 1.6, no shadow, at (0, 0.45, 0)" % glow.light_energy)
	else:
		_check(false, "RingGlow exists")
	# The real arrival: the pose the game gives the child on arriving in the Grove.
	await _settle_cam()
	arrival_pos = explorer.global_position
	arrival_yaw = explorer.rotation.y
	game.island.hour.apply_hour("green-noon", false)
	await _seconds(0.6)
	_ring_facts("unlit")
	await _seconds(0.4)
	await _measure_hours("unlit", "arrival", true)
	await _arrival_blocker()
	await _rest_gaps("unlit_rest", "unlit")
	await _measure_state("unlit")

	# Real W push to the seat (same push as in play; no roll function called).
	game.island.hour.apply_hour("green-noon", false)
	await _seconds(0.4)
	if not bool(stand.homed):
		var hold: float = float(stand.BALL_R) + float(stand.CHILD_R) + float(stand.PUSH_EXTRA) + float(stand.HOLD_EXTRA)
		var start: Vector3 = stand.ball_pos() - stand.dir * (hold + 0.15)
		await _place_xy(start.x, start.z, atan2(-stand.dir.x, -stand.dir.z), -0.10)
		await _seconds(0.4)
		var t0 := Time.get_ticks_msec()
		_key(KEY_W, true)
		while not bool(stand.lit) and Time.get_ticks_msec() - t0 < 10000:
			await physics_frame
		_key(KEY_W, false)
		await _seconds(0.6)
	_check(bool(stand.homed) and bool(stand.lit), "Real W push seats the stone and lights the ring")
	var tms: TorusMesh = stand.ring_mesh.mesh
	print("R698 lit scale=%.3f emission=%s energy=%.2f fade=%.4f albedo=%s" % [
		float(stand.ring_mesh.scale.x), str(stand.gold_mat.emission_enabled),
		float(stand.gold_mat.emission_energy_multiplier), float(stand.gold_mat.emission_energy_multiplier),
		stand.gold_mat.albedo_color.to_html(false)])
	_check(absf(float(stand.ring_mesh.scale.x) - 1.22) < 0.001, "Lit ring scale is 1.22")
	_check(stand.gold_mat.emission_enabled and stand.gold_mat.emission_energy_multiplier >= 1.0,
		"Lit ring is emissive on the same gold material (energy %.2f)" % stand.gold_mat.emission_energy_multiplier)
	_ring_facts("lit")
	await _rest_gaps("seated_rest", "lit")
	await _held_gaps()

	# Lit (seated) path views, all hours.
	await _measure_state("lit")
	await _hold_stills()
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
	if cap_shape == null:
		_check(false, "Explorer capsule shape found")
		return
	var h := float((cap_shape.shape as CapsuleShape3D).height)
	var top_local := float(cap_shape.position.y) + h * 0.5
	var top_rel := float(cap_shape.global_position.y) + h * 0.5 - float(explorer.global_position.y)
	print("R698 capsule shapes=%d radius=%.3f height=%.3f node_pos_y=%.3f node_path=%s top_local=%.3f top_above_feet=%.3f cap_global_y=%.3f explorer_y=%.3f" % [
		shapes.size(), cap_r, h, float(cap_shape.position.y), str(cap_shape.get_path()), top_local, top_rel,
		float(cap_shape.global_position.y), float(explorer.global_position.y)])
	_check(absf(cap_r - 0.33) < 0.001 and absf(h - 1.5) < 0.001,
		"Real Explorer capsule: radius %.3f, height %.3f, top %.3f above feet" % [cap_r, h, top_rel])


func _make_points() -> Array:
	var mi: MeshInstance3D = stand.ring_mesh
	var tr: TorusMesh = mi.mesh as TorusMesh
	var xt: Transform3D = mi.global_transform
	var major: float = (float(tr.outer_radius) + float(tr.inner_radius)) * 0.5
	var tube: float = (float(tr.outer_radius) - float(tr.inner_radius)) * 0.5
	var pts: Array = []
	for i in 360:
		var th := TAU * float(i) / 360.0
		var cth := cos(th)
		var sth := sin(th)
		for j in 90:
			var ph := TAU * float(j) / 90.0
			var radius := major + tube * cos(ph)
			pts.append(xt * Vector3(radius * cth, tube * sin(ph), radius * sth))
	return pts


func _ring_facts(tag: String) -> void:
	ring_points = _make_points()
	var mi: MeshInstance3D = stand.ring_mesh
	var tr: TorusMesh = mi.mesh as TorusMesh
	var rc: Vector3 = stand.ring_at
	var max_rho := 0.0
	var min_rho := 999.0
	var min_y := 999.0
	var max_y := -999.0
	var min_y_rail := 999.0
	var min_y_stop := 999.0
	var stone_min := 999.0
	var stone_c: Vector3 = rc + Vector3(0.0, float(stand.BALL_R), 0.0)
	for w: Vector3 in ring_points:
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
		stone_min = minf(stone_min, w.distance_to(stone_c))
	stone_min -= float(stand.BALL_R)
	var rail_clear: float = min_y_rail - RAIL_TOP
	var stop_clear: float = min_y_stop - STOP_TOP
	print("R698 ring state=%s scale=%.3f samples=%d surf_outer=%.4f surf_inner=%.4f low=%.4f high=%.4f low_over_rail=%.4f rail_clear=%.4f low_over_stop=%.4f stop_clear=%.4f stone_clear=%.4f torus inner_r=%.3f outer_r=%.3f mesh_y_local=%.3f" % [
		tag, float(mi.scale.x), ring_points.size(), max_rho, min_rho, min_y, max_y, min_y_rail, rail_clear, min_y_stop, stop_clear, stone_min,
		float(tr.inner_radius), float(tr.outer_radius), float(mi.position.y)])
	_check(rail_clear >= 0.0, "Ring tube clears the rail top (%s): lowest over rail footprint %.4f m, top %.2f, clear %.4f m" % [tag, min_y_rail, RAIL_TOP, rail_clear])
	_check(stop_clear >= 0.0, "Ring tube clears the far end stop (%s): lowest over stop footprint %.4f m, top %.2f, clear %.4f m" % [tag, min_y_stop, STOP_TOP, stop_clear])
	_check(stone_min >= 0.005, "Ring clears the seated stone (%s): %.4f m to the ball surface" % [tag, stone_min])


func _capsule_clear() -> float:
	if cap_shape == null or ring_points.is_empty():
		return -999.0
	var shape := cap_shape.shape as CapsuleShape3D
	var r := float(shape.radius)
	var h := float(shape.height)
	var inv: Transform3D = cap_shape.global_transform.affine_inverse()
	var ylo := -(h * 0.5 - r)
	var yhi := h * 0.5 - r
	var best := 999.0
	for w: Vector3 in ring_points:
		var lp: Vector3 = inv * w
		var dy := 0.0
		if lp.y < ylo:
			dy = ylo - lp.y
		elif lp.y > yhi:
			dy = lp.y - yhi
		var d := sqrt(lp.x * lp.x + lp.z * lp.z + dy * dy) - r
		best = minf(best, d)
	return best


func _cap_top_world() -> float:
	var shape := cap_shape.shape as CapsuleShape3D
	return float((cap_shape.global_transform * Vector3(0.0, float(shape.height) * 0.5, 0.0)).y)


func _ring_low_world() -> float:
	if ring_points.is_empty():
		return 0.0
	var low := 999.0
	for w: Vector3 in ring_points:
		low = minf(low, w.y)
	return low


func _rest_gaps(tag: String, ring_state: String) -> void:
	var hold: float = float(stand.BALL_R) + float(stand.CHILD_R) + float(stand.PUSH_EXTRA) + float(stand.HOLD_EXTRA)
	for entry in [["back", -stand.dir], ["front", stand.dir], ["left", side], ["right", -side]]:
		var vec: Vector3 = entry[1]
		var at: Vector3 = stand.ring_at + vec * hold
		await _place_xy(at.x, at.z, atan2(-(stand.ring_at.x - at.x), -(stand.ring_at.z - at.z)), -0.25)
		await _seconds(0.6)
		var p: Vector3 = explorer.global_position
		var flat := Vector2(p.x - stand.ring_at.x, p.z - stand.ring_at.z).length()
		var clear := _capsule_clear()
		var top := _cap_top_world()
		var low := _ring_low_world()
		var vert := low - top
		print("R698 gap state=%s ring=%s side=%s flat=%.4f clear=%.4f cap_top_y=%.4f ring_low_y=%.4f vertical=%.4f hold=%.3f" % [
			tag, ring_state, String(entry[0]), flat, clear, top, low, vert, hold])
		if tag == "seated_rest":
			_check(absf(flat - hold) <= 0.03, "Child is held flat at the hold ring (%s, %s): flat %.4f, hold %.3f" % [tag, String(entry[0]), flat, hold])
		_check(clear >= 0.02, "Capsule clears the %s torus at %s (%s): %.4f m on the dense torus surface (>= 0.02)" % [ring_state, tag, String(entry[0]), clear])
		if tag == "seated_rest":
			_check(clear >= 0.05, "Seated lit hoop clears the held-flat capsule by >= 0.05 m (%s): %.4f m" % [String(entry[0]), clear])


func _held_gaps() -> void:
	var hold: float = float(stand.BALL_R) + float(stand.CHILD_R) + float(stand.PUSH_EXTRA) + float(stand.HOLD_EXTRA)
	for entry in [["back", -stand.dir], ["front", stand.dir], ["left", side], ["right", -side]]:
		var vec: Vector3 = entry[1]
		var from: Vector3 = stand.ring_at + vec * 2.4
		await _place_xy(from.x, from.z, atan2(-(stand.ring_at.x - from.x), -(stand.ring_at.z - from.z)), -0.15)
		await _seconds(0.25)
		_key(KEY_W, true)
		var flat_min := 99.0
		var flat_max := 0.0
		var clear_min := 999.0
		var clear_end := 999.0
		var under_frames := 0
		var low_frames := 0
		for i in 90:
			await physics_frame
			var p: Vector3 = explorer.global_position
			var flat := Vector2(p.x - stand.ring_at.x, p.z - stand.ring_at.z).length()
			var clear := _capsule_clear()
			flat_min = minf(flat_min, flat)
			flat_max = maxf(flat_max, flat)
			clear_min = minf(clear_min, clear)
			clear_end = clear
			if flat <= hold + 0.02:
				under_frames += 1
			if clear < 0.02:
				low_frames += 1
		_key(KEY_W, false)
		await _seconds(0.2)
		print("R698 gap state=seated_held ring=lit side=%s frames=90 flat_min=%.4f flat_max=%.4f clear_min=%.4f clear_end=%.4f under_hold_frames=%d frames_below_002=%d hold=%.3f" % [
			String(entry[0]), flat_min, flat_max, clear_min, clear_end, under_frames, low_frames, hold])
		_check(clear_min >= 0.02, "Capsule clears the lit torus while W is held (%s): min %.4f m over 90 frames (>= 0.02)" % [String(entry[0]), clear_min])
	# leave the child at the back hold point, at rest
	var back: Vector3 = stand.ring_at - stand.dir * hold
	await _place_xy(back.x, back.z, atan2(-stand.dir.x, -stand.dir.z), -0.20)


# --- views and measurement -------------------------------------------------

func _measure_state(state: String) -> void:
	if state == "lit":
		await _place_xy(arrival_pos.x, arrival_pos.z, arrival_yaw, -0.10)
		await _settle_cam()
		await _measure_hours(state, "arrival", true)
	# Same arrival spot, turned to look at the stand.
	await _place_xy(arrival_pos.x, arrival_pos.z, arrival_yaw, -0.10)
	_aim_shot_at(_stand_mid(0.4))
	await _settle_cam()
	await _measure_hours(state, "spawn_look", false)
	# Walk in from the spawn along the real trail to the elbow, as a child does.
	await _place_xy(arrival_pos.x, arrival_pos.z, arrival_yaw, -0.10)
	await _seconds(0.3)
	await _stroll_to(ELBOW, 8.0)
	await _seconds(0.4)
	elbow_pos = explorer.global_position
	var walk_dir: Vector3 = Vector3(elbow_pos.x - arrival_pos.x, 0.0, elbow_pos.z - arrival_pos.z).normalized()
	walk_yaw = atan2(-walk_dir.x, -walk_dir.z)
	_face_yaw(walk_yaw, 0.0)
	await _settle_cam()
	await _measure_hours(state, "elbow_walk", false)
	_aim_shot_at(_stand_mid(0.4))
	await _settle_cam()
	await _measure_hours(state, "elbow_look", state == "lit")
	# First-person eye view at the elbow (legacy elbow_eye), then exact eye
	# distances 21.8 m and 17.1 m along the ring -> elbow line.
	await _place_xy(elbow_pos.x, elbow_pos.z, walk_yaw, -0.10)
	explorer.toggle_view()
	await _frames(4)
	_aim_at(stand.ring_mesh.global_position)
	await _settle_cam()
	_aim_at(stand.ring_mesh.global_position)
	await _frames(6)
	await _measure_hours(state, "elbow_eye", false)
	for dist in [21.8, 17.1]:
		var vname := "path%s_eye" % ("21_8" if absf(float(dist) - 21.8) < 0.01 else "17_1")
		var to_elbow := Vector2(ELBOW.x - stand.ring_at.x, ELBOW.z - stand.ring_at.z).normalized()
		var px := float(stand.ring_at.x) + to_elbow.x * float(dist)
		var pz := float(stand.ring_at.z) + to_elbow.y * float(dist)
		await _place_xy(px, pz, atan2(-(stand.ring_at.x - px), -(stand.ring_at.z - pz)), -0.10)
		_aim_at(stand.ring_mesh.global_position)
		await _settle_cam()
		_aim_at(stand.ring_mesh.global_position)
		await _frames(6)
		await _measure_hours(state, vname, true)
	explorer.toggle_view()
	await _frames(6)
	# The trail spot (legacy trail_spot, camera 17.1 m from the ring).
	await _place_xy(TRAIL_SPOT.x, TRAIL_SPOT.z, 0.0, -0.10)
	_aim_shot_at(_stand_mid(0.35))
	await _settle_cam()
	await _measure_hours(state, "trail_spot", false)


func _measure_hours(state: String, view: String, save_still: bool) -> void:
	for hour in HOURS:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.6)
		await _measure(hour, view, state, save_still)


func _settle_cam() -> void:
	for i in 34:
		await physics_frame


func _stroll_to(target: Vector3, seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	_key(KEY_W, true)
	while Time.get_ticks_msec() < until:
		await physics_frame
		var p: Vector3 = explorer.global_position
		if Vector2(p.x - target.x, p.z - target.z).length() < 0.35:
			break
		explorer.rotation.y = atan2(-(target.x - p.x), -(target.z - p.z))
	_key(KEY_W, false)
	await _seconds(0.3)


func _place_xy(x: float, z: float, yaw: float, pitch: float = -0.10) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(x, game.island._ground_at(x, z) + 0.06, z)
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._chase_started = false
	await _frames(14)


func _face_yaw(yaw: float, pitch: float) -> void:
	explorer.rotation.y = yaw
	explorer.look_pitch = clampf(pitch, -explorer.LOOK_PITCH_LIMIT, explorer.LOOK_PITCH_LIMIT)
	explorer._chase_started = false


func _stand_mid(up: float) -> Vector3:
	return stand.from_at.lerp(stand.ring_at, 0.5) + Vector3(0.0, up, 0.0)


func _grab() -> Image:
	for i in 2:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	return img


func _ring_screen_box(cam: Camera3D, pscale: Vector2) -> Array:
	var tm: TorusMesh = stand.ring_mesh.mesh
	# The mesh parameters are unscaled; ring_mesh.global_transform carries the
	# instance scale (1.22 lit), so the sample points below are local mesh points.
	var major: float = (float(tm.inner_radius) + float(tm.outer_radius)) * 0.5
	var tube: float = (float(tm.outer_radius) - float(tm.inner_radius)) * 0.5
	var xt: Transform3D = stand.ring_mesh.global_transform
	var rmin := Vector2(99999, 99999)
	var rmax := Vector2(-99999, -99999)
	var behind := false
	for i in 96:
		var th := TAU * float(i) / 96.0
		for j in 32:
			var ph := TAU * float(j) / 32.0
			var radius := major + tube * cos(ph)
			var wp: Vector3 = xt * Vector3(radius * cos(th), tube * sin(ph), radius * sin(th))
			if cam.is_position_behind(wp):
				behind = true
				continue
			var sp: Vector2 = cam.unproject_position(wp) * pscale
			rmin = Vector2(minf(rmin.x, sp.x), minf(rmin.y, sp.y))
			rmax = Vector2(maxf(rmax.x, sp.x), maxf(rmax.y, sp.y))
	return [rmin, rmax, behind]


func _ring_visible(img_on: Image, img_off: Image, rx0: int, ry0: int, rx1: int, ry1: int) -> Dictionary:
	var w := img_on.get_width()
	var h := img_on.get_height()
	var a := img_on.get_data()
	var b := img_off.get_data()
	var mask: Array = []
	var sum_r := 0.0
	var sum_g := 0.0
	var sum_b := 0.0
	var max_lum := 0.0
	var lum_sum := 0.0
	var bg_r := 0.0
	var bg_g := 0.0
	var bg_b := 0.0
	var bg_lum := 0.0
	for y in range(clampi(ry0, 0, h), clampi(ry1, 0, h)):
		for x in range(clampi(rx0, 0, w), clampi(rx1, 0, w)):
			var o := (y * w + x) * 3
			var dr := absi(int(a[o]) - int(b[o]))
			var dg := absi(int(a[o + 1]) - int(b[o + 1]))
			var db := absi(int(a[o + 2]) - int(b[o + 2]))
			if maxi(dr, maxi(dg, db)) < 10:
				continue
			var r := float(a[o])
			var gg := float(a[o + 1])
			var bb := float(a[o + 2])
			var lum := 0.299 * r + 0.587 * gg + 0.114 * bb
			max_lum = maxf(max_lum, lum)
			lum_sum += lum
			sum_r += r
			sum_g += gg
			sum_b += bb
			var br := float(b[o])
			var bg := float(b[o + 1])
			var bbl := float(b[o + 2])
			bg_r += br
			bg_g += bg
			bg_b += bbl
			bg_lum += 0.299 * br + 0.587 * bg + 0.114 * bbl
			mask.append(o)
	var n := mask.size()
	var d := {"n": n, "max_lum": max_lum, "mean_lum": 0.0, "rgb": "0,0,0", "bg_lum": 0.0, "bg_rgb": "0,0,0", "delta": 0.0}
	if n > 0:
		d.mean_lum = lum_sum / float(n)
		d.rgb = "%.0f,%.0f,%.0f" % [sum_r / float(n), sum_g / float(n), sum_b / float(n)]
		d.bg_lum = bg_lum / float(n)
		d.bg_rgb = "%.0f,%.0f,%.0f" % [bg_r / float(n), bg_g / float(n), bg_b / float(n)]
		d.delta = float(d.mean_lum) - float(d.bg_lum)
	return d


func _measure(hour: String, view: String, state: String, save_still: bool) -> void:
	var cam: Camera3D = explorer.camera
	game.hud.visible = false
	var img_on: Image = await _grab()
	var vps: Vector2 = root.get_visible_rect().size
	var pscale := Vector2(float(img_on.get_width()) / vps.x, float(img_on.get_height()) / vps.y)
	if save_still and DisplayServer.get_name() != "headless":
		img_on.save_png(out_dir.path_join("698-%s-%s-%s.png" % [state, hour, view]))
	var box: Array = _ring_screen_box(cam, pscale)
	var rmin: Vector2 = box[0]
	var rmax: Vector2 = box[1]
	var behind: bool = box[2]
	var ring_w := rmax.x - rmin.x if not rmin.x > 90000.0 else -1.0
	var ring_h := rmax.y - rmin.y if not rmin.x > 90000.0 else -1.0
	var tm: TorusMesh = stand.ring_mesh.mesh
	var sc: float = stand.ring_mesh.scale.x
	# Legacy 16 x 8 sample (same as the 695/695b probe) for a like-for-like number.
	var lmin := Vector2(99999, 99999)
	var lmax := Vector2(-99999, -99999)
	var lmajor: float = (float(tm.inner_radius) + float(tm.outer_radius)) * 0.5
	var ltube: float = (float(tm.outer_radius) - float(tm.inner_radius)) * 0.5
	var lxt: Transform3D = stand.ring_mesh.global_transform
	for i in 16:
		var th := TAU * float(i) / 16.0
		for j in 8:
			var ph := TAU * float(j) / 8.0
			var radius := lmajor + ltube * cos(ph)
			var wp: Vector3 = lxt * Vector3(radius * cos(th), ltube * sin(ph), radius * sin(th))
			if cam.is_position_behind(wp):
				continue
			var sp: Vector2 = cam.unproject_position(wp) * pscale
			lmin = Vector2(minf(lmin.x, sp.x), minf(lmin.y, sp.y))
			lmax = Vector2(maxf(lmax.x, sp.x), maxf(lmax.y, sp.y))
	var ring_w16 := lmax.x - lmin.x if not lmin.x > 90000.0 else -1.0
	var ring_h16 := lmax.y - lmin.y if not lmin.x > 90000.0 else -1.0
	var smin := Vector2(99999, 99999)
	var smax := Vector2(-99999, -99999)
	for n in stand.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if not g.visible:
			continue
		var bb: AABB = g.get_aabb()
		for k in 8:
			var wp2: Vector3 = g.global_transform * bb.get_endpoint(k)
			if cam.is_position_behind(wp2):
				continue
			var sp2: Vector2 = cam.unproject_position(wp2) * pscale
			smin = Vector2(minf(smin.x, sp2.x), minf(smin.y, sp2.y))
			smax = Vector2(maxf(smax.x, sp2.x), maxf(smax.y, sp2.y))
	# Hide the stand (and its glow light) and grab the same frame again.
	stand.visible = false
	var img_off: Image = await _grab()
	stand.visible = true
	for i in 2:
		await process_frame
	var w := img_on.get_width()
	var h := img_on.get_height()
	var a := img_on.get_data()
	var b := img_off.get_data()
	var margin := 48
	var gx0 := int(floor(minf(smin.x, rmin.x) - margin))
	var gy0 := int(floor(minf(smin.y, rmin.y) - margin))
	var gx1 := int(ceil(maxf(smax.x, rmax.x) + margin))
	var gy1 := int(ceil(maxf(smax.y, rmax.y) + margin))
	var stand_px := 0
	for y in range(clampi(gy0, 0, h), clampi(gy1, 0, h)):
		for x in range(clampi(gx0, 0, w), clampi(gx1, 0, w)):
			var o := (y * w + x) * 3
			var dr := absi(int(a[o]) - int(b[o]))
			var dg := absi(int(a[o + 1]) - int(b[o + 1]))
			var db := absi(int(a[o + 2]) - int(b[o + 2]))
			if maxi(dr, maxi(dg, db)) >= 10:
				stand_px += 1
	var rx0 := int(floor(rmin.x)) - 2
	var ry0 := int(floor(rmin.y)) - 2
	var rx1 := int(ceil(rmax.x)) + 2
	var ry1 := int(ceil(rmax.y)) + 2
	var ring_stats: Dictionary = _ring_visible(img_on, img_off, rx0, ry0, rx1, ry1)
	var ring_region := maxi(0, mini(rx1, w - 1) - maxi(rx0, 0) + 1) * maxi(0, mini(ry1, h - 1) - maxi(ry0, 0) + 1)
	var cam_d := cam.global_position.distance_to(stand.ring_mesh.global_position)
	var cp: Vector3 = explorer.global_position
	var child_ring := Vector2(cp.x - stand.ring_at.x, cp.z - stand.ring_at.z).length()
	var mid: Vector3 = _stand_mid(0.0)
	var child_mid := Vector2(cp.x - mid.x, cp.z - mid.z).length()
	var cam_mid := Vector2(cam.global_position.x - mid.x, cam.global_position.z - mid.z).length()
	print("R698 tag=%s hour=%s view=%s img=%dx%d child=(%.1f,%.1f) child_ring=%.1f child_mid=%.1f cam=(%.1f,%.1f,%.1f) fov=%.1f cam_dist_ring=%.1f cam_dist_mid=%.1f ring_outer_r=%.3f ring_tube=%.3f ring_px_w=%.1f ring_px_h=%.1f ring_px16_w=%.1f ring_px16_h=%.1f ring_bbox=(%.0f,%.0f)-(%.0f,%.0f) stand_bbox=(%.0f,%.0f)-(%.0f,%.0f) ring_region_px=%d ring_visible_px=%d ring_max_lum=%.1f ring_mean_lum=%.1f ring_rgb=(%s) bg_mean_lum=%.1f bg_rgb=(%s) lum_delta=%.1f stand_px=%d behind_cam=%s" % [
		state, hour, view, w, h, cp.x, cp.z, child_ring, child_mid, cam.global_position.x, cam.global_position.y, cam.global_position.z,
		cam.fov, cam_d, cam_mid, float(tm.outer_radius) * sc, (float(tm.outer_radius) - float(tm.inner_radius)) * sc,
		ring_w, ring_h, ring_w16, ring_h16, rmin.x, rmin.y, rmax.x, rmax.y, smin.x, smin.y, smax.x, smax.y,
		ring_region, int(ring_stats.n), float(ring_stats.max_lum), float(ring_stats.mean_lum), String(ring_stats.rgb),
		float(ring_stats.bg_lum), String(ring_stats.bg_rgb), float(ring_stats.delta), stand_px, str(behind)])
	# Hard requirement 4: the unlit path ring's night peak (207.7 in 695b) stays <= 190.
	# The lit emissive ring peak is reported too; its emission (GOLD_GLOW) is unchanged.
	if hour == "night" and state == "unlit" and (view == "path21_8_eye" or view == "elbow_look" or view == "elbow_eye"):
		if int(ring_stats.n) > 0:
			_check(float(ring_stats.max_lum) <= 190.0,
				"Unlit night peak pixel at %s stays <= 190: %.1f" % [view, float(ring_stats.max_lum)])
		else:
			_check(false, "Night ring visible at %s (%s)" % [view, state])
	# Hard requirement 2: ring box at the 21.8 m path views beats 695's 43.5 x 10.4 px (lit state).
	if state == "lit" and (view == "path21_8_eye" or view == "elbow_look"):
		_check(ring_w > 43.5 and ring_h > 10.4,
			"Lit ring screen box at %s, %s beats 695's 43.5 x 10.4 px: %.1f x %.1f px" % [view, hour, ring_w, ring_h])


func _arrival_blocker() -> void:
	if DisplayServer.get_name() == "headless":
		return
	# Measure the arrival view ring pixels, then test tree nodes one by one.
	var cam: Camera3D = explorer.camera
	game.island.hour.apply_hour("green-noon", false)
	await _seconds(0.6)
	var img_on: Image = await _grab()
	var vps: Vector2 = root.get_visible_rect().size
	var pscale := Vector2(float(img_on.get_width()) / vps.x, float(img_on.get_height()) / vps.y)
	var box: Array = _ring_screen_box(cam, pscale)
	var rmin: Vector2 = box[0]
	var rmax: Vector2 = box[1]
	var rx0 := int(floor(rmin.x)) - 2
	var ry0 := int(floor(rmin.y)) - 2
	var rx1 := int(ceil(rmax.x)) + 2
	var ry1 := int(ceil(rmax.y)) + 2
	stand.visible = false
	var img_off: Image = await _grab()
	stand.visible = true
	var base: Dictionary = _ring_visible(img_on, img_off, rx0, ry0, rx1, ry1)
	var ring_dist: float = cam.global_position.distance_to(stand.ring_mesh.global_position)
	print("R698 blocker base arrival ring_bbox=(%.0f,%.0f)-(%.0f,%.0f) ring_visible_px=%d tree_dist=%.1f" % [rmin.x, rmin.y, rmax.x, rmax.y, int(base.n), ring_dist])
	var trees: Array = game.island.find_children("ScatterTrees_*", "MultiMeshInstance3D", true, false)
	var all_vis: Array = []
	for t in trees:
		all_vis.append(t.visible)
	# hide ALL trees at once
	for t in trees:
		t.visible = false
	stand.visible = true
	var on_all: Image = await _grab()
	stand.visible = false
	var off_all: Image = await _grab()
	stand.visible = true
	var all_stats: Dictionary = _ring_visible(on_all, off_all, rx0, ry0, rx1, ry1)
	print("R698 blocker hide_all_trees nodes=%d ring_visible_px=%d" % [trees.size(), int(all_stats.n)])
	for i in trees.size():
		var t: MultiMeshInstance3D = trees[i]
		t.visible = false
		stand.visible = true
		var on1: Image = await _grab()
		stand.visible = false
		var off1: Image = await _grab()
		stand.visible = true
		t.visible = true
		var st: Dictionary = _ring_visible(on1, off1, rx0, ry0, rx1, ry1)
		print("R698 blocker tree_node=%s instances=%d ring_visible_px=%d" % [t.name, t.multimesh.instance_count if t.multimesh != null else 0, int(st.n)])
	# Find instances of every tree multimesh whose projected AABB overlaps the ring box.
	var cand_tree: MultiMeshInstance3D = null
	var cand_idx := -1
	var cand_origin := Vector3.ZERO
	var cand_scale := 1.0
	for t in trees:
		var t2: MultiMeshInstance3D = t
		if t2.multimesh == null or t2.multimesh.mesh == null:
			continue
		var bb: AABB = t2.multimesh.mesh.get_aabb()
		for i in t2.multimesh.instance_count:
			var itr: Transform3D = t2.global_transform * t2.multimesh.get_instance_transform(i)
			var origin: Vector3 = itr.origin
			var d: float = cam.global_position.distance_to(origin)
			if d > ring_dist + 40.0 or d < 1.0:
				continue
			var tmin := Vector2(99999, 99999)
			var tmax := Vector2(-99999, -99999)
			var behind := false
			for k in 8:
				var wp: Vector3 = itr * bb.get_endpoint(k)
				if cam.is_position_behind(wp):
					behind = true
					continue
				var sp: Vector2 = cam.unproject_position(wp) * pscale
				tmin = Vector2(minf(tmin.x, sp.x), minf(tmin.y, sp.y))
				tmax = Vector2(maxf(tmax.x, sp.x), maxf(tmax.y, sp.y))
			if behind or tmin.x > 90000.0:
				continue
			var overlap := not (tmax.x < rmin.x - 4.0 or tmin.x > rmax.x + 4.0 or tmax.y < rmin.y - 4.0 or tmin.y > rmax.y + 4.0)
			if not overlap:
				continue
			var scale_m: float = itr.basis.get_scale().y / 100.0
			print("R698 blocker_candidate node=%s idx=%d origin=(%.2f,%.2f,%.2f) scale=%.2f dist=%.1f screen=(%.0f,%.0f)-(%.0f,%.0f) ring=(%.0f,%.0f)-(%.0f,%.0f)" % [
				t2.name, i, origin.x, origin.y, origin.z, scale_m, d, tmin.x, tmin.y, tmax.x, tmax.y, rmin.x, rmin.y, rmax.x, rmax.y])
			if cand_tree == null:
				cand_tree = t2
				cand_idx = i
				cand_origin = origin
				cand_scale = scale_m
	for i in trees.size():
		trees[i].visible = all_vis[i]
	# Test the one candidate tree instance on its own: hide it, then shift it sideways.
	if cand_tree != null and cand_tree.multimesh != null:
		var mm: MultiMesh = cand_tree.multimesh
		var saved: Transform3D = mm.get_instance_transform(cand_idx)
		var far := Transform3D(saved.basis, cand_origin + Vector3(0.0, -500.0, 0.0))
		mm.set_instance_transform(cand_idx, far)
		stand.visible = true
		var on_h: Image = await _grab()
		stand.visible = false
		var off_h: Image = await _grab()
		stand.visible = true
		var hide_stats: Dictionary = _ring_visible(on_h, off_h, rx0, ry0, rx1, ry1)
		var to_ring := Vector3(stand.ring_mesh.global_position.x - cam.global_position.x, 0.0, stand.ring_mesh.global_position.z - cam.global_position.z).normalized()
		var lat := Vector3(-to_ring.z, 0.0, to_ring.x)
		print("R698 blocker hide_instance node=%s idx=%d origin=(%.2f,%.2f,%.2f) scale=%.2f ring_visible_px=%d" % [
			cand_tree.name, cand_idx, cand_origin.x, cand_origin.y, cand_origin.z, cand_scale, int(hide_stats.n)])
		for sh in [-6.0, -5.0, -4.0, -3.0, -2.0, 2.0, 3.0, 4.0, 5.0, 6.0]:
			var shifted := Transform3D(saved.basis, cand_origin + lat * float(sh))
			mm.set_instance_transform(cand_idx, shifted)
			stand.visible = true
			var on_s: Image = await _grab()
			stand.visible = false
			var off_s: Image = await _grab()
			stand.visible = true
			var st_s: Dictionary = _ring_visible(on_s, off_s, rx0, ry0, rx1, ry1)
			print("R698 blocker shift_instance idx=%d shift=%.1f ring_visible_px=%d" % [cand_idx, float(sh), int(st_s.n)])
		mm.set_instance_transform(cand_idx, saved)
		stand.visible = true
		await _grab()
	# Also test hiding every other MultiMeshInstance3D family (shrubs, rocks, blossoms).
	var scen_parent: Node = trees[0].get_parent() if not trees.is_empty() else null
	if scen_parent != null:
		for ch in scen_parent.get_children():
			var mmi := ch as MultiMeshInstance3D
			if mmi == null or not mmi.visible or String(mmi.name).begins_with("ScatterTrees_"):
				continue
			if String(mmi.name) in ["ScatterGrass", "ScatterFlowerStems", "ScatterFlowerHeads"]:
				continue
			mmi.visible = false
			stand.visible = true
			var on2: Image = await _grab()
			stand.visible = false
			var off2: Image = await _grab()
			stand.visible = true
			mmi.visible = true
			var st2: Dictionary = _ring_visible(on2, off2, rx0, ry0, rx1, ry1)
			if int(st2.n) > 0:
				print("R698 blocker family_hide node=%s ring_visible_px=%d" % [mmi.name, int(st2.n)])
	for i in 2:
		await process_frame


func _hold_stills() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var hold: float = float(stand.BALL_R) + float(stand.CHILD_R) + float(stand.PUSH_EXTRA) + float(stand.HOLD_EXTRA)
	var back: Vector3 = stand.ring_at - stand.dir * hold
	var yaw := atan2(-stand.dir.x, -stand.dir.z)
	for hour in HOURS:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.5)
		await _place_xy(back.x, back.z, yaw, -0.12)
		_aim_shot_at(stand.ring_mesh.global_position)
		await _seconds(0.5)
		game.hud.visible = false
		for i in 3:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out_dir.path_join("698-lit-%s-hold-chase.png" % hour))
		var cam := Camera3D.new()
		cam.fov = 50.0
		cam.near = 0.1
		cam.far = 120.0
		root.add_child(cam)
		var cpos: Vector3 = stand.ring_at + Vector3(3.4, 0.0, -0.8)
		cpos.y = float(game.island._ground_at(cpos.x, cpos.z)) + 1.55
		cam.global_position = cpos
		cam.look_at(stand.ring_at + Vector3(0.0, 1.15, hold * 0.45), Vector3.UP)
		cam.make_current()
		for i in 4:
			await process_frame
		game.hud.visible = false
		for i in 3:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out_dir.path_join("698-lit-%s-hold-side.png" % hour))
		explorer.camera.make_current()
		cam.queue_free()
		await _seconds(0.2)


func _mats() -> int:
	var seen: Array = []
	for n in stand.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if not g.visible:
			continue
		var mat: Material = g.material_override
		if mat == null and g is MeshInstance3D and g.mesh != null and g.mesh.get_surface_count() > 0:
			mat = g.mesh.surface_get_material(0)
		if mat != null and not seen.has(mat):
			seen.append(mat)
	return seen.size()


func _lights_in(node: Node) -> int:
	return node.find_children("*", "Light3D", true, false).size()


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
