extends "res://tools/qa/qa_base.gd"

## Piece 699 audit probe (read-only, independent of the 698 probe code).
## Reads the real TorusMesh parameters + ring_mesh.global_transform, the real
## Explorer CollisionShape3D capsule, samples the torus 360 x 90, walks the child
## with real W (unlit rest, real W push, lit rest, W held 90 frames on 4 sides),
## runs two real jump tests, measures the path views/visible pixels/brightness at
## the 1280x720 request (real 1920x1044 frame), and tests the arrival blocker
## (hide node, hide each overlapping instance, shift steps 0.25..2.5 m, yaw turns).
## Env: STARLIGHT_QA_699_STILLS = stills folder. Prints lines tagged AUDIT699.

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
var stills_dir := ""
var cap_shape: CollisionShape3D = null
var cap_r := -1.0
var side := Vector3.ZERO
var arrival_pos := Vector3.ZERO
var arrival_yaw := 0.0
var ring_pts: Array = []


func _scenario() -> void:
	stills_dir = OS.get_environment("STARLIGHT_QA_699_STILLS")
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
	_stand_facts()
	await _settle()
	arrival_pos = explorer.global_position
	arrival_yaw = explorer.rotation.y
	var vps: Vector2 = root.get_visible_rect().size
	print("AUDIT699 window image=%dx%d visible_rect=%.0fx%.0f display=%s" % [
		root.get_texture().get_width(), root.get_texture().get_height(), vps.x, vps.y, DisplayServer.get_name()])
	game.island.hour.apply_hour("green-noon", false)
	await _seconds(0.6)
	_ring_facts("unlit")
	print("AUDIT699 stand_site ring_at=(%.3f,%.4f,%.3f) from_at=(%.3f,%.4f,%.3f) dir=(%.2f,%.2f) length=%.2f nook=(%.2f,%.2f,%.2f) nook_dist=%.3f" % [
		stand.ring_at.x, stand.ring_at.y, stand.ring_at.z, stand.from_at.x, stand.from_at.y, stand.from_at.z,
		stand.dir.x, stand.dir.z, stand.length, stand.nook_at.x, stand.nook_at.y, stand.nook_at.z,
		Vector2(stand.nook_at.x - stand.ring_at.x, stand.nook_at.z - stand.ring_at.z).length()])
	# --- arrival (unlit, noon): visible px, blocker tests, yaw turns.
	await _measure("green-noon", "arrival", "unlit", true)
	await _arrival_tests()
	# --- unlit rest gaps and unlit hold side still.
	await _rest_gaps("unlit_rest", "unlit")
	if not stills_dir.is_empty() and DisplayServer.get_name() != "headless":
		await _hold_side_still("699-unlit-green-noon-hold-side.png")
	# --- unlit views.
	for hour in HOURS:
		await _hour(hour)
		await _measure(hour, "path21_8_eye", "unlit", true)
	for hour in ["green-noon", "night"]:
		await _hour(hour)
		await _measure(hour, "path17_1_eye", "unlit", false)
		await _measure(hour, "elbow_look", "unlit", hour == "night")
	await _hour("green-noon")
	await _measure("green-noon", "spawn_look", "unlit", false)

	# --- real W push to the seat from 2.5 m behind the ball, green-noon.
	game.island.hour.apply_hour("green-noon", false)
	await _seconds(0.3)
	var hold: float = float(stand.BALL_R) + float(stand.CHILD_R) + float(stand.PUSH_EXTRA) + float(stand.HOLD_EXTRA)
	var start: Vector3 = stand.ball_pos() - stand.dir * 2.5
	await _place(start.x, start.z, atan2(-stand.dir.x, -stand.dir.z))
	await _seconds(0.3)
	var s0: float = stand.s
	var t0 := Time.get_ticks_msec()
	var first_move_ms := -1
	_key(KEY_W, true)
	while not bool(stand.lit) and Time.get_ticks_msec() - t0 < 12000:
		await physics_frame
		if first_move_ms < 0 and float(stand.s) > s0 + 0.01:
			first_move_ms = Time.get_ticks_msec() - t0
	_key(KEY_W, false)
	var lit_ms := Time.get_ticks_msec() - t0
	await _seconds(0.6)
	_check(bool(stand.homed) and bool(stand.lit), "Real W push seats the stone and lights the ring (%d ms)" % lit_ms)
	print("AUDIT699 push first_move_ms=%d lit_ms=%d s=%.3f homed=%s lit=%s" % [first_move_ms, lit_ms, float(stand.s), str(stand.homed), str(stand.lit)])
	_report("after_push")
	_ring_facts("lit")
	print("AUDIT699 lit scale=%.3f emission=%s energy=%.2f albedo=%s" % [
		float(stand.ring_mesh.scale.x), str(stand.gold_mat.emission_enabled),
		float(stand.gold_mat.emission_energy_multiplier), stand.gold_mat.albedo_color.to_html(false)])
	await _rest_gaps("seated_rest", "lit")
	await _held_gaps()
	await _jump_tests()
	# --- lit views.
	for hour in HOURS:
		await _hour(hour)
		await _measure(hour, "path21_8_eye", "lit", true)
	for hour in ["green-noon", "night"]:
		await _hour(hour)
		await _measure(hour, "path17_1_eye", "lit", false)
		await _measure(hour, "elbow_look", "lit", hour == "night")
	await _hour("green-noon")
	await _measure("green-noon", "spawn_look", "lit", false)
	await _measure("green-noon", "arrival", "lit", true)
	if not stills_dir.is_empty() and DisplayServer.get_name() != "headless":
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
		print("AUDIT699 capsule MISSING shapes=%d" % shapes.size())
		return
	var h := float((cap_shape.shape as CapsuleShape3D).height)
	print("AUDIT699 capsule shapes=%d capsules=%d radius=%.3f height=%.3f node_y=%.3f path=%s top_above_feet=%.3f" % [
		shapes.size(), n_cap, cap_r, h, float(cap_shape.position.y), str(cap_shape.get_path()), float(cap_shape.position.y) + h * 0.5])
	_check(absf(cap_r - 0.33) < 0.001 and absf(h - 1.5) < 0.001, "Explorer capsule %.3f / %.3f" % [cap_r, h])


func _stand_facts() -> void:
	var tm: TorusMesh = stand.ring_mesh.mesh as TorusMesh
	var mc: Dictionary = stand.mesh_cost()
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
	var lights: int = stand.find_children("*", "Light3D", true, false).size()
	print("AUDIT699 stand draws=%d tris=%d materials=%d lights=%d torus inner=%.3f outer=%.3f rings=%d segments=%d mesh_pos=%s node_scale=%s faces=%d" % [
		int(mc.draws), int(mc.tris), seen.size(), lights, float(tm.inner_radius), float(tm.outer_radius),
		tm.rings, tm.ring_segments, str(stand.ring_mesh.position), str(stand.ring_mesh.scale), tm.get_faces().size() / 3])
	var glow := stand.ring_node.get_node_or_null("RingGlow") as OmniLight3D
	if glow != null:
		print("AUDIT699 glow parent=%s color=%s energy=%.3f range=%.2f atten=%.2f shadow=%s pos=%s" % [
			glow.get_parent().name, glow.light_color.to_html(false), glow.light_energy, glow.omni_range,
			glow.omni_attenuation, str(glow.shadow_enabled), str(glow.position)])
	print("AUDIT699 child_model_mesh PlayerBody=%s" % str(explorer.get_node_or_null("PlayerBody") != null))


func _sample() -> Array:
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
	ring_pts = _sample()
	var mi: MeshInstance3D = stand.ring_mesh
	var rc: Vector3 = stand.ring_at
	var max_rho := 0.0
	var min_rho := 999.0
	var min_y := 999.0
	var max_y := -999.0
	var min_rail := 999.0
	var min_stop := 999.0
	var stone_min := 999.0
	var stone_c: Vector3 = rc + Vector3(0.0, float(stand.BALL_R), 0.0)
	for w: Vector3 in ring_pts:
		var rel: Vector3 = w - rc
		var rho := Vector2(rel.x, rel.z).length()
		var lat := absf(rel.dot(side))
		var along := rel.dot(stand.dir)
		max_rho = maxf(max_rho, rho)
		min_rho = minf(min_rho, rho)
		min_y = minf(min_y, rel.y)
		max_y = maxf(max_y, rel.y)
		if lat >= RAIL_INNER and lat <= RAIL_OUTER:
			min_rail = minf(min_rail, rel.y)
		if lat <= STOP_HALF_W and along <= -(STOP_ALONG - STOP_HALF_T) and along >= -(STOP_ALONG + STOP_HALF_T):
			min_stop = minf(min_stop, rel.y)
		stone_min = minf(stone_min, w.distance_to(stone_c) - float(stand.BALL_R))
	print("AUDIT699 ring=%s scale=%.3f samples=%d outer_rho=%.4f inner_rho=%.4f low_local=%.4f high_local=%.4f low_world=%.4f high_world=%.4f low_over_rail=%.4f rail_clear=%.4f low_over_stop=%.4f stop_clear=%.4f stone_clear=%.4f" % [
		tag, float(mi.scale.x), ring_pts.size(), max_rho, min_rho, min_y, max_y, rc.y + min_y, rc.y + max_y,
		min_rail, min_rail - RAIL_TOP, min_stop, min_stop - STOP_TOP, stone_min])
	_check(min_rail - RAIL_TOP > 0.0 and min_stop - STOP_TOP > 0.0, "Ring clears rail and far end stop (%s): rail +%.4f, stop +%.4f" % [tag, min_rail - RAIL_TOP, min_stop - STOP_TOP])


func _capsule_clear(pts: Array) -> float:
	if cap_shape == null or pts.is_empty():
		return -999.0
	var shape := cap_shape.shape as CapsuleShape3D
	var r := float(shape.radius)
	var h := float(shape.height)
	var inv: Transform3D = cap_shape.global_transform.affine_inverse()
	var ylo := -(h * 0.5 - r)
	var yhi := h * 0.5 - r
	var best := 999.0
	for w: Vector3 in pts:
		var lp: Vector3 = inv * w
		var dy := 0.0
		if lp.y < ylo:
			dy = ylo - lp.y
		elif lp.y > yhi:
			dy = lp.y - yhi
		var d := sqrt(lp.x * lp.x + lp.z * lp.z + dy * dy) - r
		best = minf(best, d)
	return best


func _cap_top() -> float:
	var shape := cap_shape.shape as CapsuleShape3D
	return float((cap_shape.global_transform * Vector3(0.0, float(shape.height) * 0.5, 0.0)).y)


func _ring_low() -> float:
	var low := 999.0
	for w: Vector3 in ring_pts:
		low = minf(low, w.y)
	return low


func _rest_gaps(tag: String, ring_state: String) -> void:
	for entry in [["back", -stand.dir], ["front", stand.dir], ["left", side], ["right", -side]]:
		var vec: Vector3 = entry[1]
		var at: Vector3 = stand.ring_at + vec * 1.2
		await _place(at.x, at.z, atan2(-(stand.ring_at.x - at.x), -(stand.ring_at.z - at.z)))
		await _seconds(0.6)
		var p: Vector3 = explorer.global_position
		var flat := Vector2(p.x - stand.ring_at.x, p.z - stand.ring_at.z).length()
		var clear := _capsule_clear(ring_pts)
		var top := _cap_top()
		var low := _ring_low()
		print("AUDIT699 gap state=%s ring=%s side=%s flat=%.4f clear=%.4f feet_y=%.4f cap_top_world=%.4f ring_low_world=%.4f vertical=%.4f ring_origin_y=%.4f feet_minus_origin=%.4f" % [
			tag, ring_state, String(entry[0]), flat, clear, p.y, top, low, low - top, stand.ring_at.y, p.y - stand.ring_at.y])
		_check(clear >= 0.02, "Capsule clears %s torus at %s %s: %.4f m" % [ring_state, tag, String(entry[0]), clear])


func _held_gaps() -> void:
	for entry in [["back", -stand.dir], ["front", stand.dir], ["left", side], ["right", -side]]:
		var vec: Vector3 = entry[1]
		var from: Vector3 = stand.ring_at + vec * 2.4
		await _place(from.x, from.z, atan2(-(stand.ring_at.x - from.x), -(stand.ring_at.z - from.z)))
		await _seconds(0.25)
		_key(KEY_W, true)
		var flat_min := 99.0
		var flat_max := 0.0
		var clear_min := 999.0
		var clear_end := 999.0
		var under := 0
		var low := 0
		var min_flat := 0.0
		var min_frames := 0
		for i in 90:
			await physics_frame
			var p: Vector3 = explorer.global_position
			var flat := Vector2(p.x - stand.ring_at.x, p.z - stand.ring_at.z).length()
			var clear := _capsule_clear(ring_pts)
			flat_min = minf(flat_min, flat)
			flat_max = maxf(flat_max, flat)
			if clear < clear_min:
				clear_min = clear
				min_flat = flat
				min_frames = i + 1
			clear_end = clear
			if flat <= 1.22:
				under += 1
			if clear < 0.02:
				low += 1
		_key(KEY_W, false)
		await _seconds(0.2)
		print("AUDIT699 gap state=seated_held ring=lit side=%s frames=90 flat_min=%.4f flat_max=%.4f clear_min=%.4f at_frame=%d flat_at_min=%.4f clear_end=%.4f flat_le_1_22_frames=%d clear_below_002_frames=%d" % [
			String(entry[0]), flat_min, flat_max, clear_min, min_frames, min_flat, clear_end, under, low])
		_check(clear_min >= 0.02, "Capsule clears lit torus while W held %s: %.4f m" % [String(entry[0]), clear_min])


func _jump_tests() -> void:
	# (a) Jump in place at the back hold ring (lit): does the capsule cross the hoop?
	var hold := 1.2
	var back: Vector3 = stand.ring_at - stand.dir * hold
	await _place(back.x, back.z, atan2(-stand.dir.x, -stand.dir.z))
	await _seconds(0.4)
	_key(KEY_SPACE, true)
	var cmin := 999.0
	var low := 0
	var top_max := 0.0
	var feet_max := 0.0
	for i in 150:
		await physics_frame
		var c := _capsule_clear(ring_pts)
		cmin = minf(cmin, c)
		if c < 0.0:
			low += 1
		top_max = maxf(top_max, _cap_top())
		feet_max = maxf(feet_max, float(explorer.global_position.y))
	_key(KEY_SPACE, false)
	await _seconds(0.5)
	var p1: Vector3 = explorer.global_position
	print("AUDIT699 jump_in_place_at_hold frames=150 feet_max=%.3f cap_top_max=%.3f clear_min=%.4f frames_overlap=%d end_flat=%.3f" % [
		feet_max, top_max, cmin, low, Vector2(p1.x - stand.ring_at.x, p1.z - stand.ring_at.z).length()])
	# (b) Running jump from 2.2 m behind the ring with W + Space held.
	var from: Vector3 = stand.ring_at - stand.dir * 2.2
	await _place(from.x, from.z, atan2(-stand.dir.x, -stand.dir.z))
	await _seconds(0.4)
	_key(KEY_W, true)
	var cmin2 := 999.0
	var low2 := 0
	var flat_min2 := 99.0
	var feet_max2 := 0.0
	var cross := 0
	var cmin_flat := 0.0
	for i in 240:
		if i == 20:
			_key(KEY_SPACE, true)
		await physics_frame
		var p: Vector3 = explorer.global_position
		var flat := Vector2(p.x - stand.ring_at.x, p.z - stand.ring_at.z).length()
		var c := _capsule_clear(ring_pts)
		if c < cmin2:
			cmin2 = c
			cmin_flat = flat
		if flat < flat_min2:
			flat_min2 = flat
		if c < 0.0:
			low2 += 1
		if flat < 0.6:
			cross += 1
		feet_max2 = maxf(feet_max2, p.y)
	_key(KEY_W, false)
	_key(KEY_SPACE, false)
	await _seconds(0.6)
	var p2: Vector3 = explorer.global_position
	print("AUDIT699 jump_running_W_plus_Space frames=240 feet_max=%.3f flat_min=%.3f clear_min=%.4f at_flat=%.3f frames_overlap=%d frames_flat_below_0_6=%d end_flat=%.3f" % [
		feet_max2, flat_min2, cmin2, cmin_flat, low2, cross, Vector2(p2.x - stand.ring_at.x, p2.z - stand.ring_at.z).length()])


func _report(tag: String) -> void:
	var p: Vector3 = explorer.global_position
	var flat := Vector2(p.x - stand.ring_at.x, p.z - stand.ring_at.z).length()
	print("AUDIT699 state=%s child=(%.2f,%.3f,%.2f) flat=%.3f clear=%.4f cap_top=%.4f ring_low=%.4f" % [
		tag, p.x, p.y, p.z, flat, _capsule_clear(ring_pts), _cap_top(), _ring_low()])


# --- views ------------------------------------------------------------------

func _hour(hour: String) -> void:
	game.island.hour.apply_hour(hour, false)
	await _seconds(0.6)


func _settle() -> void:
	for i in 34:
		await physics_frame


func _place(x: float, z: float, yaw: float, pitch: float = -0.10) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(x, game.island._ground_at(x, z) + 0.06, z)
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._chase_started = false
	await _frames(14)


func _grab() -> Image:
	for i in 2:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	return img


func _box(cam: Camera3D, pscale: Vector2, n: int, m: int) -> Array:
	var mi: MeshInstance3D = stand.ring_mesh
	var tr: TorusMesh = mi.mesh as TorusMesh
	var major: float = (float(tr.inner_radius) + float(tr.outer_radius)) * 0.5
	var tube: float = (float(tr.outer_radius) - float(tr.inner_radius)) * 0.5
	var xt: Transform3D = mi.global_transform
	var rmin := Vector2(99999, 99999)
	var rmax := Vector2(-99999, -99999)
	for i in n:
		var th := TAU * float(i) / float(n)
		for j in m:
			var ph := TAU * float(j) / float(m)
			var radius := major + tube * cos(ph)
			var wp: Vector3 = xt * Vector3(radius * cos(th), tube * sin(ph), radius * sin(th))
			if cam.is_position_behind(wp):
				continue
			var sp: Vector2 = cam.unproject_position(wp) * pscale
			rmin = Vector2(minf(rmin.x, sp.x), minf(rmin.y, sp.y))
			rmax = Vector2(maxf(rmax.x, sp.x), maxf(rmax.y, sp.y))
	return [rmin, rmax]


func _vis(img_on: Image, img_off: Image, x0: int, y0: int, x1: int, y1: int) -> Dictionary:
	var w := img_on.get_width()
	var h := img_on.get_height()
	var a := img_on.get_data()
	var b := img_off.get_data()
	var n := 0
	var max_lum := 0.0
	var lum_sum := 0.0
	var sum_r := 0.0
	var sum_g := 0.0
	var sum_b := 0.0
	var bg_lum := 0.0
	for y in range(clampi(y0, 0, h), clampi(y1, 0, h)):
		for x in range(clampi(x0, 0, w), clampi(x1, 0, w)):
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
			bg_lum += 0.299 * float(b[o]) + 0.587 * float(b[o + 1]) + 0.114 * float(b[o + 2])
			n += 1
	var d := {"n": n, "max_lum": max_lum, "mean_lum": 0.0, "rgb": "0,0,0", "bg_lum": 0.0, "delta": 0.0}
	if n > 0:
		d.mean_lum = lum_sum / float(n)
		d.rgb = "%.0f,%.0f,%.0f" % [sum_r / float(n), sum_g / float(n), sum_b / float(n)]
		d.bg_lum = bg_lum / float(n)
		d.delta = float(d.mean_lum) - float(d.bg_lum)
	return d


func _stand_off(img_on: Image, img_off: Image, box: Array) -> int:
	var w := img_on.get_width()
	var h := img_on.get_height()
	var a := img_on.get_data()
	var b := img_off.get_data()
	var rmin: Vector2 = box[0]
	var rmax: Vector2 = box[1]
	var margin := 48
	var gx0 := int(floor(rmin.x - margin))
	var gy0 := int(floor(rmin.y - margin))
	var gx1 := int(ceil(rmax.x + margin))
	var gy1 := int(ceil(rmax.y + margin))
	var n := 0
	for y in range(clampi(gy0, 0, h), clampi(gy1, 0, h)):
		for x in range(clampi(gx0, 0, w), clampi(gx1, 0, w)):
			var o := (y * w + x) * 3
			if maxi(absi(int(a[o]) - int(b[o])), maxi(absi(int(a[o + 1]) - int(b[o + 1])), absi(int(a[o + 2]) - int(b[o + 2])))) >= 10:
				n += 1
	return n


func _measure(hour: String, view: String, state: String, save_still: bool) -> void:
	game.hud.visible = false
	if (view == "arrival" or view == "spawn_look" or view == "elbow_look") and not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	if view == "arrival":
		await _place(arrival_pos.x, arrival_pos.z, arrival_yaw, -0.10)
		await _settle()
	elif view == "spawn_look":
		await _place(arrival_pos.x, arrival_pos.z, arrival_yaw, -0.10)
		_aim_shot_at(_stand_mid(0.4))
		await _settle()
	elif view == "elbow_look":
		await _place(18.1, 14.5, 0.0, -0.10)
		_aim_shot_at(_stand_mid(0.4))
		await _settle()
	elif view == "path17_1_eye" or view == "path21_8_eye":
		var dist := 21.8 if view == "path21_8_eye" else 17.1
		var to_elbow := Vector2(ELBOW.x - stand.ring_at.x, ELBOW.z - stand.ring_at.z).normalized()
		var px := float(stand.ring_at.x) + to_elbow.x * dist
		var pz := float(stand.ring_at.z) + to_elbow.y * dist
		if explorer.third_person:
			explorer.toggle_view()
		await _place(px, pz, atan2(-(stand.ring_at.x - px), -(stand.ring_at.z - pz)), -0.10)
		_aim_at(stand.ring_mesh.global_position)
		await _settle()
		_aim_at(stand.ring_mesh.global_position)
		await _frames(6)
		if view == "path21_8_eye" and save_still and not stills_dir.is_empty() and DisplayServer.get_name() != "headless":
			_aim_at(stand.ring_mesh.global_position)
			await _frames(3)
			await _still("699-%s-%s-%s.png" % [state, hour, view])
	var img_on: Image = await _grab()
	if save_still and view != "path21_8_eye" and save_still and not stills_dir.is_empty() and DisplayServer.get_name() != "headless":
		img_on.save_png(stills_dir.path_join("699-%s-%s-%s.png" % [state, hour, view]))
	var vps: Vector2 = root.get_visible_rect().size
	var pscale := Vector2(float(img_on.get_width()) / vps.x, float(img_on.get_height()) / vps.y)
	var cam: Camera3D = explorer.camera
	var dense: Array = _box(cam, pscale, 96, 32)
	var leg: Array = _box(cam, pscale, 16, 8)
	var rmin: Vector2 = dense[0]
	var rmax: Vector2 = dense[1]
	var lmin: Vector2 = leg[0]
	var lmax: Vector2 = leg[1]
	var tm: TorusMesh = stand.ring_mesh.mesh as TorusMesh
	var outer: float = float(tm.outer_radius) * float(stand.ring_mesh.scale.x)
	var cam_d: float = cam.global_position.distance_to(stand.ring_mesh.global_position)
	var focal: float = (float(img_on.get_height()) * 0.5) / tan(deg_to_rad(cam.fov * 0.5))
	var proj_w: float = 2.0 * outer / cam_d * focal
	stand.visible = false
	var img_off: Image = await _grab()
	stand.visible = true
	await _frames(2)
	var stats: Dictionary = _vis(img_on, img_off, int(floor(rmin.x)) - 2, int(floor(rmin.y)) - 2, int(ceil(rmax.x)) + 2, int(ceil(rmax.y)) + 2)
	var spx: int = _stand_off(img_on, img_off, dense)
	var p: Vector3 = explorer.global_position
	print("AUDIT699 tag=%s hour=%s view=%s state=%s img=%dx%d pscale=%.2f child=(%.1f,%.1f) child_ring=%.1f child_mid=%.1f cam=(%.1f,%.1f,%.1f) fov=%.1f cam_dist_ring=%.1f ring_outer_scaled=%.4f dense_px=%.1fx%.1f legacy16x8_px=%.1fx%.1f analytic_dia=%.1f bbox=(%.0f,%.0f)-(%.0f,%.0f) vis_px=%d max_lum=%.1f mean_lum=%.1f rgb=(%s) bg_lum=%.1f delta=%.1f stand_px=%d" % [
		state, hour, view, state, img_on.get_width(), img_on.get_height(), pscale.x, p.x, p.z,
		Vector2(p.x - stand.ring_at.x, p.z - stand.ring_at.z).length(),
		Vector2(p.x - _stand_mid(0.0).x, p.z - _stand_mid(0.0).z).length(),
		cam.global_position.x, cam.global_position.y, cam.global_position.z, cam.fov, cam_d, outer,
		rmax.x - rmin.x, rmax.y - rmin.y, lmax.x - lmin.x, lmax.y - lmin.y, proj_w,
		rmin.x, rmin.y, rmax.x, rmax.y, int(stats.n), float(stats.max_lum), float(stats.mean_lum), String(stats.rgb),
		float(stats.bg_lum), float(stats.delta), spx])


func _stand_mid(up: float) -> Vector3:
	return stand.from_at.lerp(stand.ring_at, 0.5) + Vector3(0.0, up, 0.0)


func _still(name_text: String) -> void:
	if stills_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_png(stills_dir.path_join(name_text))


func _arrival_tests() -> void:
	if DisplayServer.get_name() == "headless":
		return
	game.hud.visible = false
	await _place(arrival_pos.x, arrival_pos.z, arrival_yaw, -0.10)
	await _settle()
	var cam: Camera3D = explorer.camera
	var img_on: Image = await _grab()
	var vps: Vector2 = root.get_visible_rect().size
	var pscale := Vector2(float(img_on.get_width()) / vps.x, float(img_on.get_height()) / vps.y)
	var box: Array = _box(cam, pscale, 96, 32)
	var rmin: Vector2 = box[0]
	var rmax: Vector2 = box[1]
	var x0 := int(floor(rmin.x)) - 2
	var y0 := int(floor(rmin.y)) - 2
	var x1 := int(ceil(rmax.x)) + 2
	var y1 := int(ceil(rmax.y)) + 2
	stand.visible = false
	var img_off: Image = await _grab()
	stand.visible = true
	var base: Dictionary = _vis(img_on, img_off, x0, y0, x1, y1)
	print("AUDIT699 arrival base ring_bbox=(%.0f,%.0f)-(%.0f,%.0f) vis_px=%d cam_dist_ring=%.1f child_yaw=%.3f" % [
		rmin.x, rmin.y, rmax.x, rmax.y, int(base.n), cam.global_position.distance_to(stand.ring_mesh.global_position), arrival_yaw])
	var trees: Array = game.island.find_children("ScatterTrees_*", "MultiMeshInstance3D", true, false)
	var all_vis: Array = []
	for t in trees:
		all_vis.append(t.visible)
	for t in trees:
		t.visible = false
	var on_all: Image = await _grab()
	stand.visible = false
	var off_all: Image = await _grab()
	stand.visible = true
	var all_st: Dictionary = _vis(on_all, off_all, x0, y0, x1, y1)
	print("AUDIT699 arrival hide_all_trees nodes=%d vis_px=%d" % [trees.size(), int(all_st.n)])
	for t in trees:
		t.visible = false
		stand.visible = true
		var on1: Image = await _grab()
		stand.visible = false
		var off1: Image = await _grab()
		stand.visible = true
		t.visible = true
		var st: Dictionary = _vis(on1, off1, x0, y0, x1, y1)
		print("AUDIT699 arrival tree_node=%s instances=%d vis_px=%d" % [t.name, t.multimesh.instance_count if t.multimesh != null else -1, int(st.n)])
	# every tree instance whose projected AABB overlaps the ring box
	var cands: Array = []
	for t in trees:
		var t2: MultiMeshInstance3D = t
		if t2.multimesh == null or t2.multimesh.mesh == null:
			continue
		var bb: AABB = t2.multimesh.mesh.get_aabb()
		for i in t2.multimesh.instance_count:
			var itr: Transform3D = t2.global_transform * t2.multimesh.get_instance_transform(i)
			var origin: Vector3 = itr.origin
			var d: float = cam.global_position.distance_to(origin)
			if d > 90.0 or d < 1.0:
				continue
			var tmin := Vector2(99999, 99999)
			var tmax := Vector2(-99999, -99999)
			for k in 8:
				var wp: Vector3 = itr * bb.get_endpoint(k)
				if cam.is_position_behind(wp):
					continue
				var sp: Vector2 = cam.unproject_position(wp) * pscale
				tmin = Vector2(minf(tmin.x, sp.x), minf(tmin.y, sp.y))
				tmax = Vector2(maxf(tmax.x, sp.x), maxf(tmax.y, sp.y))
			if tmin.x > 90000.0:
				continue
			var overlap := not (tmax.x < rmin.x - 4.0 or tmin.x > rmax.x + 4.0 or tmax.y < rmin.y - 4.0 or tmin.y > rmax.y + 4.0)
			if overlap:
				cands.append([t2, i, origin, d, tmin, tmax, itr.basis.get_scale().y])
				print("AUDIT699 arrival candidate node=%s idx=%d origin=(%.2f,%.2f,%.2f) inst_scale=%.2f dist=%.1f screen=(%.0f,%.0f)-(%.0f,%.0f) ring=(%.0f,%.0f)-(%.0f,%.0f)" % [
					t2.name, i, origin.x, origin.y, origin.z, itr.basis.get_scale().y, d, tmin.x, tmin.y, tmax.x, tmax.y, rmin.x, rmin.y, rmax.x, rmax.y])
	# hide each candidate instance on its own
	for c in cands:
		var t2: MultiMeshInstance3D = c[0]
		var idx: int = int(c[1])
		var mm: MultiMesh = t2.multimesh
		var saved: Transform3D = mm.get_instance_transform(idx)
		var origin: Vector3 = c[2]
		var far := Transform3D(saved.basis, origin + Vector3(0.0, -500.0, 0.0))
		mm.set_instance_transform(idx, far)
		stand.visible = true
		var on_h: Image = await _grab()
		stand.visible = false
		var off_h: Image = await _grab()
		stand.visible = true
		var st_h: Dictionary = _vis(on_h, off_h, x0, y0, x1, y1)
		print("AUDIT699 arrival hide_instance node=%s idx=%d vis_px=%d" % [t2.name, idx, int(st_h.n)])
		mm.set_instance_transform(idx, saved)
	# the first overlapping instance: shift steps 0.25 .. 2.5 m both signs along the lateral axis
	if not cands.is_empty():
		var c0: Array = cands[0]
		var t2: MultiMeshInstance3D = c0[0]
		var idx: int = int(c0[1])
		var origin: Vector3 = c0[2]
		var mm: MultiMesh = t2.multimesh
		var saved: Transform3D = mm.get_instance_transform(idx)
		var to_ring := Vector3(stand.ring_mesh.global_position.x - cam.global_position.x, 0.0, stand.ring_mesh.global_position.z - cam.global_position.z).normalized()
		var lat := Vector3(-to_ring.z, 0.0, to_ring.x)
		var steps := [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5]
		for sh in steps:
			for sgn in [-1.0, 1.0]:
				var shifted := Transform3D(saved.basis, origin + lat * float(sh) * float(sgn))
				mm.set_instance_transform(idx, shifted)
				stand.visible = true
				var on_s: Image = await _grab()
				stand.visible = false
				var off_s: Image = await _grab()
				stand.visible = true
				var st_s: Dictionary = _vis(on_s, off_s, x0, y0, x1, y1)
				var itr2: Transform3D = t2.global_transform * shifted
				var bb2: AABB = mm.mesh.get_aabb()
				var tn := Vector2(99999, 99999)
				var tx := Vector2(-99999, -99999)
				for k in 8:
					var wp2: Vector3 = itr2 * bb2.get_endpoint(k)
					if cam.is_position_behind(wp2):
						continue
					var sp2: Vector2 = cam.unproject_position(wp2) * pscale
					tn = Vector2(minf(tn.x, sp2.x), minf(tn.y, sp2.y))
					tx = Vector2(maxf(tx.x, sp2.x), maxf(tx.y, sp2.y))
				print("AUDIT699 arrival shift idx=%d shift=%.2f world=(%.2f,%.2f,%.2f) screen=(%.0f,%.0f)-(%.0f,%.0f) vis_px=%d" % [
					idx, float(sh) * float(sgn), itr2.origin.x, itr2.origin.y, itr2.origin.z, tn.x, tn.y, tx.x, tx.y, int(st_s.n)])
		mm.set_instance_transform(idx, saved)
		# tree colliders near the instance origin
		var near := 0
		for n in game.island.find_children("*", "StaticBody3D", true, false):
			var sb := n as StaticBody3D
			if sb.global_position.distance_to(Vector3(origin.x, sb.global_position.y, origin.z)) < 0.3:
				near += 1
		print("AUDIT699 arrival tree_colliders_at_origin=%d origin=(%.2f,%.2f,%.2f)" % [near, origin.x, origin.z, origin.y])
	# yaw turns from the arrival spot: does a facing change alone reveal the ring?
	var to_stand := Vector3(stand.ring_mesh.global_position.x - explorer.global_position.x, 0.0, stand.ring_mesh.global_position.z - explorer.global_position.z)
	var yaw_to := atan2(-to_stand.x, -to_stand.z)
	var dyaw := wrapf(yaw_to - arrival_yaw, -PI, PI)
	print("AUDIT699 arrival yaw_test arrival_yaw=%.3f yaw_to_ring=%.3f delta_deg=%.1f" % [arrival_yaw, yaw_to, rad_to_deg(dyaw)])
	for frac in [0.05, 0.1, 0.15, 0.2, 0.25, 0.35, 0.5, 1.0]:
		await _place(arrival_pos.x, arrival_pos.z, arrival_yaw + dyaw * float(frac), -0.10)
		await _settle()
		var on_y: Image = await _grab()
		var camy: Camera3D = explorer.camera
		var boxy: Array = _box(camy, pscale, 96, 32)
		var rmy: Vector2 = boxy[0]
		var rxy: Vector2 = boxy[1]
		stand.visible = false
		var off_y: Image = await _grab()
		stand.visible = true
		var sty: Dictionary = _vis(on_y, off_y, int(floor(rmy.x)) - 2, int(floor(rmy.y)) - 2, int(ceil(rxy.x)) + 2, int(ceil(rxy.y)) + 2)
		print("AUDIT699 arrival yaw_turn_frac=%.2f deg=%.1f vis_px=%d cam_to_ring=%.1f" % [
			float(frac), rad_to_deg(dyaw * float(frac)), int(sty.n), camy.global_position.distance_to(stand.ring_mesh.global_position)])
	await _place(arrival_pos.x, arrival_pos.z, arrival_yaw, -0.10)
	await _settle()


func _hold_side_still(name_text: String) -> void:
	var hold := 1.2
	var back: Vector3 = stand.ring_at - stand.dir * hold
	await _place(back.x, back.z, atan2(-stand.dir.x, -stand.dir.z), -0.12)
	_aim_shot_at(stand.ring_mesh.global_position)
	await _seconds(0.4)
	game.hud.visible = false
	var cam := Camera3D.new()
	cam.fov = 50.0
	cam.near = 0.1
	cam.far = 120.0
	root.add_child(cam)
	var cpos: Vector3 = stand.ring_at + Vector3(3.4, 0.0, -0.8)
	cpos.y = float(game.island._ground_at(cpos.x, cpos.z)) + 1.55
	cam.global_position = cpos
	cam.look_at(stand.ring_at + Vector3(0.0, 1.2, hold * 0.45), Vector3.UP)
	cam.make_current()
	for i in 4:
		await process_frame
	game.hud.visible = false
	await _still(name_text)
	explorer.camera.make_current()
	cam.queue_free()
	await _seconds(0.2)


func _hold_stills() -> void:
	var hold := 1.2
	var back: Vector3 = stand.ring_at - stand.dir * hold
	var yaw := atan2(-stand.dir.x, -stand.dir.z)
	for hour in HOURS:
		if hour == "dusk":
			continue
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.5)
		await _place(back.x, back.z, yaw, -0.12)
		_aim_shot_at(stand.ring_mesh.global_position)
		await _seconds(0.5)
		game.hud.visible = false
		await _still("699-lit-%s-hold-chase.png" % hour)
		await _hold_side_still("699-lit-%s-hold-side.png" % hour)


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
