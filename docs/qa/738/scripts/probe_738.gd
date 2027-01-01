extends "res://tools/qa/qa_base.gd"

## Piece 738 audit probe: independent checks on 737 (read-only audit).
## Written for the audit, not shared with 737's probe.
## Modes (STARLIGHT_QA_738_MODE):
##   aim     : moon-face and ring-orb aim points, first and third person,
##             before/after, with the probe's own visible-geometry ray test.
##   edge    : new-gate failure modes: eye inside orb/ring spheres, away turns,
##             nearer-surface vs other target boxes, direct rule checks.
##   camscan : chase camera sweep around the six moon stones (108,864 samples),
##             before rule (735) and after rule (737 stone ray), live checks.
##   camera  : live chase camera stands, bad stand, centre ray, eye push.
##   stones  : MoonSolid collider shapes vs visible meshes, stand on each top,
##             push into each stone, through walks, eye camera.
##   geom    : live MoonOrbits ring orb nodes vs the 737 metadata (merge off).
##   batches : HollowDress727 batch children, tris, materials.
##   stills  : reproduce 3 stills (bad stand, lane_north moon shot, first person
##             inside box aimed at the moon bottom), day.
## Env: STARLIGHT_QA_738_STATE = before | after (label only).
## Args: <still_dir>.

const DRESS := "HollowDress727"
const OBS := Vector2(10.0, 23.0)
const STANDS := [
	["lane_north", 10.0, 26.4],
	["arc150", 7.40, 24.50],
	["arc170", 7.05, 23.52],
	["arc190", 7.05, 22.48],
	["arc210", 7.40, 21.50],
	["arc230", 8.07, 20.70],
	["far_outside", 2.0, 25.5],
]
const INSIDE_STANDS := ["lane_north", "arc150", "arc170", "arc190", "arc210"]
const EXTRA_STANDS := [["box_sw", 8.30, 26.20], ["box_se", 12.40, 26.00], ["box_nw", 7.20, 21.40], ["box_ne", 12.90, 21.90]]

var still_dir := ""
var state := "after"
var mode := "all"
var island_root: Node = null
var all_lines: Array = []
var last_narrated: Array = []


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	state = OS.get_environment("STARLIGHT_QA_738_STATE")
	if state.is_empty():
		state = "after"
	mode = OS.get_environment("STARLIGHT_QA_738_MODE")
	if mode.is_empty():
		mode = "all"
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_play()
		await _frames(2)
	_play()
	await _seconds(0.5)
	game._load_island("hollow")
	await _wait_island("hollow")
	_play()
	game.hud.visible = false
	await _frames(8)
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "hollow", "738 loaded Lantern Hollow (%s)" % str(island.id if island != null else "none"))
	print("QA738 window state=%s mode=%s image=%dx%d display=%s version=%s merge=%s" % [
		state, mode, root.get_texture().get_width(), root.get_texture().get_height(),
		DisplayServer.get_name(), str(ProjectSettings.get_setting("application/config/version", "?")),
		"off" if OS.get_environment("STARLIGHT_QA_NO_MERGE") == "1" else "on"])
	island_root = island
	all_lines = []
	last_narrated = []
	if island.has_signal("narrated") and not island.narrated.is_connected(_on_narrated):
		island.narrated.connect(_on_narrated)
	if mode == "aim" or mode == "all":
		await _aim738(island)
	if mode == "edge" or mode == "all":
		await _edge738(island)
	if mode == "camscan":
		await _camscan738(island)
	if mode == "camera" or mode == "all":
		await _camera738(island)
	if mode == "stones" or mode == "all":
		await _stones738(island)
	if mode == "geom":
		_geom738(island)
	if mode == "batches":
		_batches738(island)
	if mode == "stills":
		await _stills738(island)
	_check(true, "738 probe mode %s finished" % mode)
	_complete()


func _on_narrated(lines: Array) -> void:
	last_narrated = lines.duplicate()
	for line in lines:
		all_lines.append(str(line))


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


func _gy(island, x: float, z: float) -> float:
	var h := float(island._terrain_height(x, z))
	if not is_finite(h) or h == INF:
		h = float(island._ground_at(x, z))
	return h


func _box_of(mi: MeshInstance3D) -> Array:
	var xf: Transform3D = mi.global_transform
	var aabb: AABB = mi.mesh.get_aabb()
	var lo := Vector3(1.0e9, 1.0e9, 1.0e9)
	var hi := Vector3(-1.0e9, -1.0e9, -1.0e9)
	for k in 8:
		var local := aabb.position + Vector3(aabb.size.x if k & 1 else 0.0, aabb.size.y if k & 2 else 0.0, aabb.size.z if k & 4 else 0.0)
		var w: Vector3 = xf * local
		lo = Vector3(minf(lo.x, w.x), minf(lo.y, w.y), minf(lo.z, w.z))
		hi = Vector3(maxf(hi.x, w.x), maxf(hi.y, w.y), maxf(hi.z, w.z))
	return [lo, hi]


func _mat_hex(mi: MeshInstance3D) -> String:
	if mi.mesh == null or mi.mesh.get_surface_count() == 0:
		return "?"
	var m: Material = mi.get_active_material(0)
	if m is StandardMaterial3D:
		return "#" + (m as StandardMaterial3D).albedo_color.to_html(false)
	return m.get_class() if m != null else "none"


func _chain(n: Node) -> String:
	if n == null:
		return "none"
	var s := String(n.name)
	var up := n.get_parent()
	var hops := 0
	while up != null and hops < 4 and up != island_root:
		s += "<" + String(up.name)
		up = up.get_parent()
		hops += 1
	return s


func _in_box(target: Node, point: Vector3) -> bool:
	for ch in target.get_children():
		var cs := ch as CollisionShape3D
		if cs == null or cs.shape is not BoxShape3D:
			continue
		var half: Vector3 = (cs.shape as BoxShape3D).size * 0.5
		var local: Vector3 = cs.global_transform.affine_inverse() * point
		return absf(local.x) <= half.x and absf(local.y) <= half.y and absf(local.z) <= half.z
	return false


func _ray_q(eye: Vector3, at: Vector3, mask: int) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(eye, at)
	q.collide_with_areas = true
	q.collision_mask = mask
	return (game.get_world_3d() as World3D).direct_space_state.intersect_ray(q)


func _moon_geo(island) -> Dictionary:
	var lm: Node3D = island.get("landmark") as Node3D
	var target: ZapTarget = island.get("landmark_target") as ZapTarget
	var xf: Transform3D = lm.global_transform
	var sc: float = xf.basis.get_scale().x
	var centre: Vector3 = xf * Vector3(0.0, 2.30, 0.0)
	var r: float = 1.26 * sc
	var orbs: Array = []
	for k in 7:
		var ang := TAU * float(k) / 7.0
		orbs.append({"pos": xf * Vector3(cos(ang) * 2.52, 2.30 + sin(ang) * 2.52, 0.0), "r": 0.12 * sc})
	return {"lm": lm, "target": target, "xf": xf, "scale": sc, "centre": centre, "r": r, "orbs": orbs}


func _moon_pt(geo: Dictionary, local_off: Vector3) -> Vector3:
	return (geo["xf"] as Transform3D) * (Vector3(0.0, 2.30, 0.0) + local_off)


func _aim_points(geo: Dictionary) -> Array:
	var pts: Array = [
		["target_centre", (geo["target"] as Node3D).global_position],
		["moon_centre", geo["centre"]],
		["moon_top", _moon_pt(geo, Vector3(0, 1.26, 0))],
		["moon_bottom", _moon_pt(geo, Vector3(0, -1.26, 0))],
		["moon_east", _moon_pt(geo, Vector3(1.26, 0, 0))],
		["moon_west", _moon_pt(geo, Vector3(-1.26, 0, 0))],
		["moon_north", _moon_pt(geo, Vector3(0, 0, 1.26))],
		["moon_south", _moon_pt(geo, Vector3(0, 0, -1.26))],
		["moon_ne", _moon_pt(geo, Vector3(0.891, 0.891, 0))],
		["moon_nw", _moon_pt(geo, Vector3(-0.891, 0.891, 0))],
		["moon_se", _moon_pt(geo, Vector3(0.891, -0.891, 0))],
		["moon_sw", _moon_pt(geo, Vector3(-0.891, -0.891, 0))],
		["moon_lane_top", _moon_pt(geo, Vector3(0, 0.891, 0.891))],
		["moon_lane_bottom", _moon_pt(geo, Vector3(0, -0.891, 0.891))],
		["moon_bottom_rim_e", _moon_pt(geo, Vector3(0.63, -1.091, 0))],
		["moon_bottom_rim_w", _moon_pt(geo, Vector3(-0.63, -1.091, 0))],
	]
	var orbs: Array = geo["orbs"]
	for i in orbs.size():
		pts.append(["ring_orb%d" % i, (orbs[i] as Dictionary)["pos"]])
	return pts


func _ray_sphere_d(from: Vector3, dir: Vector3, centre: Vector3, radius: float) -> float:
	# My own ray-sphere test: distance to the front surface, or -1 when the
	# ray misses or starts inside the sphere.
	var to := centre - from
	var dist2 := to.length_squared()
	if dist2 <= radius * radius:
		return -1.0
	var along := to.dot(dir)
	if along <= 0.0:
		return -1.0
	var perp2 := dist2 - along * along
	if perp2 > radius * radius:
		return -1.0
	return along - sqrt(radius * radius - perp2)


func _my_vis(from: Vector3, dir: Vector3, geo: Dictionary, pad: float) -> float:
	var d := dir.normalized()
	var best := -1.0
	var fd := _ray_sphere_d(from, d, geo["centre"], float(geo["r"]) + pad)
	if fd >= 0.0:
		best = fd
	for o in (geo["orbs"] as Array):
		var od := _ray_sphere_d(from, d, o["pos"], float(o["r"]) + pad)
		if od >= 0.0 and (best < 0.0 or od < best):
			best = od
	return best


func _my_vis_what(from: Vector3, dir: Vector3, geo: Dictionary, pad: float) -> String:
	var d := dir.normalized()
	var best := -1.0
	var what := "none"
	var fd := _ray_sphere_d(from, d, geo["centre"], float(geo["r"]) + pad)
	if fd >= 0.0:
		best = fd
		what = "moon"
	var orbs: Array = geo["orbs"]
	for i in orbs.size():
		var o: Dictionary = orbs[i]
		var od := _ray_sphere_d(from, d, o["pos"], float(o["r"]) + pad)
		if od >= 0.0 and (best < 0.0 or od < best):
			best = od
			what = "ring_orb%d" % i
	return "%s@%.2f" % [what, best]


func _cooldown(island) -> float:
	if island.get("wonder_cooldown") == null:
		return 0.0
	return float(island.get("wonder_cooldown"))


func _do_shot(island) -> Dictionary:
	if island.get("wonder_cooldown") != null:
		island.set("wonder_cooldown", 0.0)
	all_lines = []
	explorer.pending_zap = true
	await _frames(5)
	var wl: Array = island.get("wonder_line")
	var cd := _cooldown(island)
	var moon_line: bool = wl.size() > 0 and all_lines.has(str(wl[0]))
	explorer.pending_zap = false
	var cur_name := "none"
	if explorer.current_target != null:
		cur_name = _chain(explorer.current_target as Node)
	return {"fired": cd > 0.0 and moon_line, "moon_line": moon_line, "cooldown": cd,
		"lines": "|".join(PackedStringArray(all_lines)), "current": cur_name}


func _place(island, px: float, pz: float, third: bool) -> void:
	_play()
	explorer.third_person = third
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(px, _gy(island, px, pz) + 0.08, pz)
	await _seconds(0.25)
	_play()


func _aim738(island) -> void:
	_play()
	var geo := _moon_geo(island)
	var target: ZapTarget = geo["target"] as ZapTarget
	var lm: Node3D = geo["lm"] as Node3D
	var pts := _aim_points(geo)
	var meta_txt := "none"
	if lm.has_meta("wonder_face_centre") and lm.has_meta("wonder_face_radius"):
		var mc: Vector3 = (geo["xf"] as Transform3D) * (lm.get_meta("wonder_face_centre") as Vector3)
		var mr: float = float(lm.get_meta("wonder_face_radius")) * float(geo["scale"])
		var orbs_n: int = (lm.get_meta("wonder_face_orbs") as Array).size() if lm.has_meta("wonder_face_orbs") else -1
		meta_txt = "centre=(%.3f,%.3f,%.3f) r=%.3f orbs=%d" % [mc.x, mc.y, mc.z, mr, orbs_n]
	print("QA738 aim_begin state=%s target=(%.2f,%.2f,%.2f) moon_centre=(%.2f,%.2f,%.2f) moon_r=%.3f ring_orbs=%d metaline=[%s] points=%d" % [
		state, (target as Node3D).global_position.x, (target as Node3D).global_position.y, (target as Node3D).global_position.z,
		float((geo["centre"] as Vector3).x), float((geo["centre"] as Vector3).y), float((geo["centre"] as Vector3).z),
		float(geo["r"]), (geo["orbs"] as Array).size(), meta_txt, pts.size()])
	var fi_total := 0
	var fi_fired := 0
	var fi_vis := 0
	var fi_fail: Array = []
	var fi_vis_fail: Array = []
	var fo_total := 0
	var fo_fired := 0
	var fo_fail: Array = []
	var tp_total := 0
	var tp_fired := 0
	var tp_fail: Array = []
	var tp_vis_fail: Array = []
	var lane_top := false
	var misfire: Array = []
	var misfire_fp: Array = []
	var misfire_tp: Array = []
	var pad_only: Array = []
	for view in ["first", "third"]:
		for st: Array in STANDS:
			var px: float = float(st[1])
			var pz: float = float(st[2])
			for pt: Array in pts:
				var aimp: Vector3 = pt[1]
				await _place(island, px, pz, view == "third")
				if explorer.third_person:
					_aim_shot_at(aimp)
				else:
					_aim_at(aimp)
				await _frames(14)
				_play()
				explorer.camera.make_current()
				await _frames(4)
				var cam: Camera3D = explorer.camera
				var cpos: Vector3 = cam.global_position
				var fwd: Vector3 = -cam.global_basis.z
				var eye: Vector3 = cpos if not explorer.third_person else explorer.global_position + Vector3(0, 1.45, 0)
				var inside: bool = _in_box(target, eye)
				var vraw := _my_vis(cpos, fwd, geo, 0.0)
				var vpad := _my_vis(cpos, fwd, geo, 0.05)
				var ahit := "none"
				var adist := -1.0
				if explorer.aim.is_colliding():
					ahit = _chain(explorer.aim.get_collider() as Node)
					adist = cpos.distance_to(explorer.aim.get_collision_point())
				var res := await _do_shot(island)
				var fired: bool = res["fired"]
				print("QA738 aim state=%s view=%s stand=%s point=%s eye_in_box=%s cam=(%.2f,%.2f,%.2f) eye=(%.2f,%.2f,%.2f) vis_raw=%.2f vis_pad=%.2f aim_hit=%s@%.2f fired=%s cd=%.2f current=%s lines=[%s]" % [
					state, view, String(st[0]), String(pt[0]), str(inside), cpos.x, cpos.y, cpos.z, eye.x, eye.y, eye.z,
					vraw, vpad, ahit, adist, str(fired), float(res["cooldown"]), String(res["current"]), String(res["lines"])])
				if fired and vraw < 0.0:
					misfire.append("%s/%s/%s" % [view, String(st[0]), String(pt[0])])
					if view == "first":
						misfire_fp.append("%s/%s" % [String(st[0]), String(pt[0])])
					else:
						misfire_tp.append("%s/%s" % [String(st[0]), String(pt[0])])
					if vpad >= 0.0:
						pad_only.append("%s/%s/%s" % [view, String(st[0]), String(pt[0])])
				if view == "first":
					if INSIDE_STANDS.has(String(st[0])):
						fi_total += 1
						if fired:
							fi_fired += 1
						else:
							fi_fail.append("%s/%s" % [String(st[0]), String(pt[0])])
						if vpad >= 0.0:
							fi_vis += 1
							if not fired:
								fi_vis_fail.append("%s/%s" % [String(st[0]), String(pt[0])])
					else:
						fo_total += 1
						if fired:
							fo_fired += 1
						else:
							fo_fail.append("%s/%s" % [String(st[0]), String(pt[0])])
				else:
					tp_total += 1
					if fired:
						tp_fired += 1
					else:
						tp_fail.append("%s/%s" % [String(st[0]), String(pt[0])])
						if vpad >= 0.0:
							tp_vis_fail.append("%s/%s" % [String(st[0]), String(pt[0])])
					if String(st[0]) == "lane_north" and String(pt[0]) == "moon_top":
						lane_top = fired
	print("QA738 aim_summary state=%s points=%d first_inside_fired=%d/%d first_inside_vis_hit=%d first_inside_vis_hit_not_fired=[%s] first_outside_fired=%d/%d third_fired=%d/%d lane_north_moon_top=%s" % [
		state, pts.size(), fi_fired, fi_total, fi_vis, " ".join(PackedStringArray(fi_vis_fail)), fo_fired, fo_total, tp_fired, tp_total, str(lane_top)])
	print("QA738 aim_fail_first_inside state=%s [%s]" % [state, " ".join(PackedStringArray(fi_fail))])
	print("QA738 aim_fail_first_outside state=%s [%s]" % [state, " ".join(PackedStringArray(fo_fail))])
	print("QA738 aim_fail_third state=%s [%s]" % [state, " ".join(PackedStringArray(tp_fail))])
	print("QA738 aim_third_vis_hit_not_fired state=%s [%s]" % [state, " ".join(PackedStringArray(tp_vis_fail))])
	print("QA738 aim_fired_without_visible_hit state=%s first=[%s] third=[%s] pad_only=[%s]" % [state, " ".join(PackedStringArray(misfire_fp)), " ".join(PackedStringArray(misfire_tp)), " ".join(PackedStringArray(pad_only))])
	_check(fi_total > 0 and fi_fired == fi_total, "738 %s every inside-box first-person aimed point at the visible moon and ring fires (%d/%d)" % [state, fi_fired, fi_total])
	_check(misfire_fp.is_empty(), "738 %s no first-person shot fired without the camera ray hitting the visible moon or ring (%d)" % [state, misfire_fp.size()])
	_check(lane_top, "738 %s lane_north third-person moon-top shot fires" % state)
	explorer.third_person = true
	explorer.look_pitch = 0.0
	explorer.rotation.y = 0.0


func _edge738(island) -> void:
	_play()
	var geo := _moon_geo(island)
	var target: ZapTarget = geo["target"] as ZapTarget
	var stones := _stone_meshes(island)
	var orbs: Array = geo["orbs"]
	# 1. Reachable ground stands inside the target box: can the eye be inside
	# the visible moon orb or a ring orb sphere?
	var n_in := 0
	var n_eye_moon := 0
	var n_eye_orb := 0
	var min_moon := 99.0
	var min_orb := 99.0
	var min_moon_box := Vector3.ZERO
	for xi in 32:
		for zi in 32:
			var x := 6.9 + 0.2 * float(xi)
			var z := 21.0 + 0.2 * float(zi)
			var gy := _gy(island, x, z)
			if not is_finite(gy):
				continue
			var eye := Vector3(x, gy + 1.42, z)
			if not _in_box(target, eye):
				continue
			if Vector2(x - OBS.x, z - OBS.y).length() <= 2.95:
				continue
			var ok := true
			for s in stones:
				if Vector2(x - float(s.x), z - float(s.z)).length() <= float(s.r) + 0.14 + 0.47:
					ok = false
			if not ok:
				continue
			n_in += 1
			var dm := eye.distance_to(geo["centre"]) - float(geo["r"])
			if dm < min_moon:
				min_moon = dm
				min_moon_box = eye
			if dm <= 0.0:
				n_eye_moon += 1
			for o in orbs:
				var dorb: float = eye.distance_to(o["pos"]) - float(o["r"])
				min_orb = minf(min_orb, dorb)
				if dorb <= 0.0:
					n_eye_orb += 1
	print("QA738 eye_grid state=%s stands=%d eye_inside_moon=%d eye_inside_ring_orb=%d min_moon_clear=%.3f at=(%.2f,%.2f,%.2f) min_ring_clear=%.3f" % [
		state, n_in, n_eye_moon, n_eye_orb, min_moon, min_moon_box.x, min_moon_box.y, min_moon_box.z, min_orb])
	# 2. Physically standable spots whose eye is inside a ring orb sphere.
	var feasible: Array = []
	for oi in orbs.size():
		var op: Vector3 = (orbs[oi] as Dictionary)["pos"]
		var orr: float = float((orbs[oi] as Dictionary)["r"]) + 0.05
		var best_d := 99.0
		var best_spot := Vector3.ZERO
		var best_inside_box := false
		for ai in 24:
			var ang := TAU * float(ai) / 24.0
			for ri in 8:
				var rr := 0.05 * float(ri)
				var x2: float = op.x + cos(ang) * rr
				var z2: float = op.z + sin(ang) * rr
				var gy2 := _gy(island, x2, z2)
				if not is_finite(gy2):
					continue
				if Vector2(x2 - OBS.x, z2 - OBS.y).length() <= 2.95:
					continue
				var bad := false
				for s in stones:
					if Vector2(x2 - float(s.x), z2 - float(s.z)).length() <= float(s.r) + 0.14 + 0.47:
						bad = true
				if bad:
					continue
				var eye2 := Vector3(x2, gy2 + 1.42, z2)
				var dd := eye2.distance_to(op)
				if dd < best_d:
					best_d = dd
					best_spot = Vector3(x2, gy2, z2)
					best_inside_box = _in_box(target, eye2)
		if best_d <= orr:
			feasible.append({"orb": oi, "d": best_d, "r": float((orbs[oi] as Dictionary)["r"]), "spot": best_spot, "in_box": best_inside_box})
	var feas_txt: Array = []
	for f in feasible:
		feas_txt.append("orb%d d=%.3f r=%.3f in_box=%s" % [int(f["orb"]), float(f["d"]), float(f["r"]), str(f["in_box"])])
	print("QA738 ring_feasible state=%s spots=%d [%s]" % [state, feasible.size(), " ".join(PackedStringArray(feas_txt))])
	var live_orb_n := 0
	for f2 in feasible.slice(0, 4):
		var sp: Vector3 = (f2["spot"] as Vector3)
		var op2: Vector3 = (orbs[int(f2["orb"])] as Dictionary)["pos"]
		await _place(island, sp.x, sp.z, false)
		_aim_at(op2)
		await _frames(14)
		_play()
		explorer.camera.make_current()
		await _frames(4)
		var cam2: Camera3D = explorer.camera
		var cpos2: Vector3 = cam2.global_position
		var vraw2 := _my_vis(cpos2, -cam2.global_basis.z, geo, 0.0)
		var vpad2 := _my_vis(cpos2, -cam2.global_basis.z, geo, 0.05)
		var r2 := await _do_shot(island)
		live_orb_n += 1
		print("QA738 ring_live state=%s orb=%d stand=(%.2f,%.2f) eye=(%.2f,%.2f,%.2f) orb_centre=(%.2f,%.2f,%.2f) orb_r=%.3f eye_orb_dist=%.3f eye_in_box=%s vis_raw=%.2f vis_pad=%.2f fired=%s lines=[%s]" % [
			state, int(f2["orb"]), sp.x, sp.z, cpos2.x, cpos2.y, cpos2.z, op2.x, op2.y, op2.z, float(f2["r"]),
			cpos2.distance_to(op2), str(_in_box(target, cpos2)), vraw2, vpad2, str(r2["fired"]), String(r2["lines"])])
	# 3. Direct rule unit checks (737 function exists only on the after tree).
	if explorer.has_method("_inside_visible_distance"):
		var mc3: Vector3 = geo["centre"]
		var orb4: Vector3 = (orbs[4] as Dictionary)["pos"]
		var d_m_in: float = float(explorer.call("_inside_visible_distance", target, mc3 + Vector3(0.10, 0, 0), (mc3 - (mc3 + Vector3(0.10, 0, 0))).normalized()))
		var d_o_in: float = float(explorer.call("_inside_visible_distance", target, orb4 + Vector3(0.10, 0, 0), (orb4 - (orb4 + Vector3(0.10, 0, 0))).normalized()))
		var d_m_out: float = float(explorer.call("_inside_visible_distance", target, mc3 + Vector3(0, 0, 2.0), Vector3(0, 0, -1)))
		var d_m_far: float = float(explorer.call("_inside_visible_distance", target, mc3 + Vector3(3.0, 0, 0), Vector3(-1, 0, 0)))
		print("QA738 rule state=%s eye_0.10_inside_moon_facing_centre=%.3f eye_0.10_inside_orb4_facing_centre=%.3f eye_2.00_outside_moon_facing_centre=%.3f (moon r %.3f) eye_3.00_outside=%.3f" % [
			state, d_m_in, d_o_in, d_m_out, float(geo["r"]) + 0.05, d_m_far])
	# 4. First-person aimed and away turns from inside-box stands (actual camera forward).
	var sweep_stands: Array = []
	for st: Array in STANDS:
		if INSIDE_STANDS.has(String(st[0])):
			sweep_stands.append(st)
	for ex: Array in EXTRA_STANDS:
		sweep_stands.append(ex)
	var turns := [0.0, 45.0, 135.0, 180.0, -90.0, 90.0]
	var aimed_total := 0
	var aimed_fired := 0
	var away_total := 0
	var away_fired_raw := 0
	var away_fired_pad := 0
	var away_fired_unexpl := 0
	var away_missed_vis: Array = []
	var away_fired_list: Array = []
	var sweep_in_box := 0
	for st2: Array in sweep_stands:
		var px: float = float(st2[1])
		var pz: float = float(st2[2])
		await _place(island, px, pz, false)
		for turn: float in turns:
			_play()
			explorer.velocity = Vector3.ZERO
			var eye0: Vector3 = explorer.global_position + Vector3(0, 1.42, 0)
			var dir0: Vector3 = (geo["centre"] as Vector3) - eye0
			var aimd: Vector3 = dir0.rotated(Vector3.UP, deg_to_rad(turn))
			explorer.rotation.y = atan2(-aimd.x, -aimd.z)
			explorer.look_pitch = atan2(aimd.y, Vector2(aimd.x, aimd.z).length())
			explorer.camera.rotation.x = explorer.look_pitch
			explorer.camera.rotation.y = 0.0
			await _frames(14)
			_play()
			explorer.camera.make_current()
			await _frames(4)
			var cam3: Camera3D = explorer.camera
			var cpos3: Vector3 = cam3.global_position
			var fwd3: Vector3 = -cam3.global_basis.z
			var inside3: bool = _in_box(target, cpos3)
			var vr3 := _my_vis(cpos3, fwd3, geo, 0.0)
			var vp3 := _my_vis(cpos3, fwd3, geo, 0.05)
			var r3 := await _do_shot(island)
			var fired3: bool = r3["fired"]
			print("QA738 sweep state=%s stand=%s turn=%.0f eye_in_box=%s vis_raw=%s vis_pad=%s fired=%s cd=%.2f current=%s lines=[%s]" % [
				state, String(st2[0]), turn, str(inside3), _my_vis_what(cpos3, fwd3, geo, 0.0), _my_vis_what(cpos3, fwd3, geo, 0.05),
				str(fired3), float(r3["cooldown"]), String(r3["current"]), String(r3["lines"])])
			if inside3:
				sweep_in_box += 1
			if is_zero_approx(turn):
				aimed_total += 1
				if fired3:
					aimed_fired += 1
			else:
				away_total += 1
				if fired3:
					away_fired_list.append("%s/%.0f" % [String(st2[0]), turn])
					if vr3 >= 0.0:
						away_fired_raw += 1
					elif vp3 >= 0.0:
						away_fired_pad += 1
					else:
						away_fired_unexpl += 1
				elif vp3 >= 0.0:
					away_missed_vis.append("%s/%.0f@%s" % [String(st2[0]), turn, _my_vis_what(cpos3, fwd3, geo, 0.05)])
	print("QA738 sweep_summary state=%s stands=%d inside_box_shots=%d aimed_fired=%d/%d away_total=%d away_fired=%d (visible_hit=%d pad_only=%d unexplained=%d) away_fired_list=[%s] away_vis_hit_not_fired=[%s]" % [
		state, sweep_stands.size(), sweep_in_box, aimed_fired, aimed_total, away_total, away_fired_raw + away_fired_pad + away_fired_unexpl,
		away_fired_raw, away_fired_pad, away_fired_unexpl, " ".join(PackedStringArray(away_fired_list)), " ".join(PackedStringArray(away_missed_vis))])
	# 5. Another zap target under the reticle: nearer target keeps the shot,
	# farther box loses to a nearer visible moon/ring surface.
	var others: Array = []
	for n in island.find_children("*", "StaticBody3D", true, false):
		if n is ZapTarget and n != target:
			var tp3: Vector3 = (n as Node3D).global_position
			var dd2 := tp3.distance_to((target as Node3D).global_position)
			if dd2 <= 6.5:
				others.append({"node": n, "name": _chain(n), "pos": tp3, "d": dd2})
	var others_txt: Array = []
	for o2 in others:
		others_txt.append("%s@%.2f" % [String(o2["name"]), float(o2["d"])])
	print("QA738 others state=%s count=%d [%s]" % [state, others.size(), " ".join(PackedStringArray(others_txt))])
	var near_expected := 0
	var near_ok := 0
	var far_expected := 0
	var far_ok := 0
	var other_bad: Array = []
	var other_tested := 0
	for st3: Array in sweep_stands:
		if not INSIDE_STANDS.has(String(st3[0])):
			continue
		var px3: float = float(st3[1])
		var pz3: float = float(st3[2])
		await _place(island, px3, pz3, false)
		for o3: Dictionary in others:
			if other_tested >= 40:
				break
			_play()
			_aim_at(o3["pos"] as Vector3)
			await _frames(14)
			_play()
			explorer.camera.make_current()
			await _frames(4)
			var cam4: Camera3D = explorer.camera
			var cpos4: Vector3 = cam4.global_position
			var fwd4: Vector3 = -cam4.global_basis.z
			var vp4 := _my_vis(cpos4, fwd4, geo, 0.05)
			var ahit4: Node = null
			var adist4 := -1.0
			if explorer.aim.is_colliding():
				ahit4 = explorer.aim.get_collider() as Node
				adist4 = cpos4.distance_to(explorer.aim.get_collision_point())
			if not (ahit4 is ZapTarget) or adist4 < 0.0:
				continue
			other_tested += 1
			var r4 := await _do_shot(island)
			var fired4: bool = r4["fired"]
			var cls := "tie"
			if vp4 >= 0.0 and adist4 > 0.0:
				if vp4 < adist4 - 0.01:
					cls = "moon_nearer"
				elif adist4 < vp4 - 0.01:
					cls = "target_nearer"
			if cls == "moon_nearer":
				near_expected += 1
				if fired4:
					near_ok += 1
				else:
					other_bad.append("MOON_NOT_TAKEN %s vs %s (moon %.2f target %.2f)" % [String(st3[0]), String(o3["name"]), vp4, adist4])
			elif cls == "target_nearer":
				far_expected += 1
				if not fired4:
					far_ok += 1
				else:
					other_bad.append("MOON_STOLE %s vs %s (moon %.2f target %.2f)" % [String(st3[0]), String(o3["name"]), vp4, adist4])
			print("QA738 other_aim state=%s stand=%s target=%s aim_hit=%s@%.2f moon_vis_pad=%s class=%s fired_moon=%s fired_other=%s lines=[%s]" % [
				state, String(st3[0]), String(o3["name"]), _chain(ahit4), adist4, _my_vis_what(cpos4, fwd4, geo, 0.05), cls,
				str(fired4), str(not fired4 and String(r4["lines"]) != ""), String(r4["lines"])])
	print("QA738 other_summary state=%s tested=%d moon_nearer=%d moon_taken=%d target_nearer=%d target_kept=%d bad=[%s]" % [
		state, other_tested, near_expected, near_ok, far_expected, far_ok, " | ".join(PackedStringArray(other_bad))])
	_check(away_fired_unexpl == 0, "738 %s no away-facing shot fired without a visible moon/ring ray hit (%d)" % [state, away_fired_unexpl])
	_check(other_bad.is_empty(), "738 %s nearer visible moon wins over a farther box, nearer box keeps its shot (%d bad)" % [state, other_bad.size()])
	explorer.third_person = true
	explorer.look_pitch = 0.0
	explorer.rotation.y = 0.0


func _stone_meshes(island) -> Array:
	var out: Array = []
	var grp: Node = island.find_child(DRESS, true, false)
	if grp == null:
		return out
	for node in grp.find_children("Moon*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var nm := String(mi.name)
		if not nm.begins_with("Moon") or nm.begins_with("MoonFoot") or nm.begins_with("GlowMoon"):
			continue
		if mi.mesh is CylinderMesh:
			var cyl := mi.mesh as CylinderMesh
			var fr: float = cyl.top_radius + 0.14
			var fy0: float = mi.global_position.y + cyl.height * 0.5 - 0.06
			var fy1: float = fy0 + 0.24
			var fn := grp.find_child(nm.replace("Moon", "MoonFoot"), true, false) as MeshInstance3D
			if fn != null and fn.mesh is CylinderMesh:
				var fcyl := fn.mesh as CylinderMesh
				fr = fcyl.top_radius
				fy0 = fn.global_position.y - fcyl.height * 0.5
				fy1 = fn.global_position.y + fcyl.height * 0.5
			out.append({"name": nm, "x": mi.global_position.x, "z": mi.global_position.z,
				"y0": mi.global_position.y - cyl.height * 0.5, "y1": mi.global_position.y + cyl.height * 0.5,
				"r": cyl.top_radius, "fr": fr, "fy0": fy0, "fy1": fy1})
	out.sort_custom(func(a, b): return String(a["name"]) < String(b["name"]))
	return out


func _in_stone(stones: Array, p: Vector3) -> String:
	for s in stones:
		var dx: float = p.x - float(s.x)
		var dz: float = p.z - float(s.z)
		if dx * dx + dz * dz <= float(s.r) * float(s.r) and p.y >= float(s.y0) and p.y <= float(s.y1):
			return String(s.name)
	return ""


func _sphere_hits_stone(stones: Array, p: Vector3, sr: float) -> String:
	for s in stones:
		var dx: float = p.x - float(s.x)
		var dz: float = p.z - float(s.z)
		if dx * dx + dz * dz <= (float(s.r) + sr) * (float(s.r) + sr) and p.y >= float(s.y0) - sr and p.y <= float(s.y1) + sr:
			return String(s.name)
	return ""


func _clear_stone(stones: Array, p: Vector3) -> float:
	# Signed distance from a point to the nearest visible stone cylinder surface
	# (negative inside), using the axis distance inside the span and the corner
	# distance when outside the span.
	var best := 99.0
	for s in stones:
		var hd := Vector2(p.x - float(s.x), p.z - float(s.z)).length()
		var dy := 0.0
		if p.y < float(s.y0):
			dy = float(s.y0) - p.y
		elif p.y > float(s.y1):
			dy = p.y - float(s.y1)
		var c := 0.0
		if dy <= 0.0:
			c = hd - float(s.r)
		elif hd <= float(s.r):
			c = dy
		else:
			c = Vector2(hd - float(s.r), dy).length()
		best = minf(best, c)
	return best


func _segment_hits_stone_foot(stones: Array, a: Vector3, b: Vector3) -> String:
	# Same segment test as _segment_hits_stone, with the visible 0.24 m foot ring added.
	var base := _segment_hits_stone(stones, a, b)
	if base != "":
		return base
	for s in stones:
		var fs := {"name": String(s["name"]) + ".foot", "x": s["x"], "z": s["z"], "r": s["fr"], "y0": s["fy0"], "y1": s["fy1"]}
		if _segment_hits_stone([fs], a, b) != "":
			return String(fs["name"])
	return ""


func _segment_hits_stone(stones: Array, a: Vector3, b: Vector3) -> String:
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var len2 := ab.length_squared()
	if len2 < 1.0e-9:
		return ""
	for s in stones:
		var c := Vector2(float(s.x), float(s.z))
		var ac := Vector2(a.x, a.z) - c
		var r: float = float(s.r)
		var qa := ab.dot(ab)
		var qb := 2.0 * ac.dot(ab)
		var qc := ac.dot(ac) - r * r
		var disc := qb * qb - 4.0 * qa * qc
		if disc < 0.0:
			continue
		var sq := sqrt(disc)
		for t in [(-qb - sq) / (2.0 * qa), (-qb + sq) / (2.0 * qa)]:
			if t <= 0.0 or t >= 1.0:
				continue
			var y: float = a.y + (b.y - a.y) * float(t)
			if y >= float(s.y0) and y <= float(s.y1):
				return String(s.name)
	return ""


func _chase_pos(head: Vector3, yaw: float, pitch: float) -> Array:
	var offset := Vector3(0.85, 1.8, 4.0)
	offset = Basis(Vector3.RIGHT, clampf(pitch, -0.9, 0.9)) * offset
	var desired := head + Basis(Vector3.UP, yaw) * offset
	return [head, desired]


func _live_cam(island, stones: Array, px: float, pz: float, yaw: float, pitch: float, label: String) -> void:
	_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(px, _gy(island, px, pz) + 0.08, pz)
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._chase_started = false
	explorer.camera.global_position = explorer.global_position + Vector3(0, 1.45, 0)
	await _seconds(0.3)
	explorer.camera.make_current()
	await _frames(18)
	_play()
	var cp: Vector3 = explorer.camera.global_position
	var hp: Vector3 = explorer.global_position + Vector3(0, 1.45, 0)
	var between := _segment_hits_stone(stones, cp, hp)
	var inside := _in_stone(stones, cp)
	var sph := _sphere_hits_stone(stones, cp, explorer._cam_sphere.radius)
	var clear_c := _clear_stone(stones, cp)
	print("QA738 livecam state=%s label=%s stand=(%.2f,%.2f) yaw=%.0f pitch=%.2f child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) cam_to_head=%.2f cam_in_stone=%s stone_between=%s cam_sphere_touch=%s cam_clear=%.3f blocked=%s safe=%.3f" % [
		state, label, px, pz, rad_to_deg(yaw), pitch,
		explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
		cp.x, cp.y, cp.z, cp.distance_to(hp), inside, between, sph, clear_c, str(explorer.camera_blocked), float(explorer._cam_safe)])
	explorer.third_person = true
	explorer.look_pitch = 0.0
	explorer.rotation.y = 0.0


func _camscan738(island) -> void:
	_play()
	var stones := _stone_meshes(island)
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var sphere: SphereShape3D = explorer._cam_sphere
	var ex_new: Array = explorer._camera_exclude()
	var ex_old: Array = [explorer.get_rid()]
	var has_rule: bool = explorer.has_method("chase_camera_stone_fraction")
	var gcount: int = explorer.get_tree().get_nodes_in_group("camera_ignored_solids").size()
	print("QA738 camscan state=%s stones=%d has_stone_rule=%s exclude_new=%d exclude_old=%d group_count=%d sphere_r=%.2f" % [
		state, stones.size(), str(has_rule), ex_new.size(), ex_old.size(), gcount, sphere.radius])
	for s in stones:
		print("QA738 stone name=%s x=%.2f z=%.2f y0=%.2f y1=%.2f r=%.2f" % [String(s["name"]), float(s["x"]), float(s["z"]), float(s["y0"]), float(s["y1"]), float(s["r"])])
	_check(stones.size() == 6 and gcount == 6 and ex_new.size() == 7, "738 %s six moon stones in camera_ignored_solids and camera exclude" % state)
	var pitches := [0.0, 0.3, 0.5, -0.3, -0.5, 0.7, -0.7, 0.9, -0.9]
	var yaws := 24
	var total := 0
	var a_in := 0
	var a_beh := 0
	var a_reach := 0
	var a_low := 0
	var b_in := 0
	var b_beh := 0
	var b_reach := 0
	var b_low := 0
	var old_beh := 0
	var fpull := 0
	var fpull_foot := 0
	var fpull_open := 0
	var fpull_hist := {}
	var fpull_sum := 0.0
	var fpull_max := 0.0
	var sph_a := 0
	var sph_b := 0
	var a_close := 0
	var b_close := 0
	var a_min_clear := 99.0
	var b_min_clear := 99.0
	var a_clear_sum := 0.0
	var a_beh_pitch := {}
	var samples_fpull: Array = []
	var first_behind: Array = []
	var first_fpull: Array = []
	for st in stones:
		for ri in 7:
			var rad := 3.0 + 0.5 * float(ri)
			for ai in 12:
				var ang := deg_to_rad(30.0 * float(ai))
				var px: float = float(st["x"]) + cos(ang) * rad
				var pz: float = float(st["z"]) + sin(ang) * rad
				var py: float = float(island._ground_at(px, pz)) + 0.08
				var head := Vector3(px, py + 1.45, pz)
				for pitch: float in pitches:
					for yi in yaws:
						var yaw := TAU * float(yi) / float(yaws)
						var hd := _chase_pos(head, yaw, pitch)
						var desired: Vector3 = hd[1]
						var safe_before: float = Explorer.chase_camera_safe_fraction(space, head, desired, sphere, ex_new)
						var safe_after := safe_before
						if has_rule:
							safe_after = float(explorer.call("chase_camera_stone_fraction", space, head, desired, safe_before, sphere, [explorer.get_rid()]))
						var safe_old: float = Explorer.chase_camera_safe_fraction(space, head, desired, sphere, ex_old)
						var cam_a: Vector3 = head + (desired - head) * safe_after
						var cam_b: Vector3 = head + (desired - head) * safe_before
						var cam_o: Vector3 = head + (desired - head) * safe_old
						cam_a.y = maxf(cam_a.y, float(island._ground_at(cam_a.x, cam_a.z)) + 0.35)
						cam_b.y = maxf(cam_b.y, float(island._ground_at(cam_b.x, cam_b.z)) + 0.35)
						cam_o.y = maxf(cam_o.y, float(island._ground_at(cam_o.x, cam_o.z)) + 0.35)
						total += 1
						var in_a := _in_stone(stones, cam_a)
						var beh_a := _segment_hits_stone(stones, cam_a, head)
						var in_b := _in_stone(stones, cam_b)
						var beh_b := _segment_hits_stone(stones, cam_b, head)
						var beh_o := _segment_hits_stone(stones, cam_o, head)
						if not in_a.is_empty():
							a_in += 1
						if not beh_a.is_empty():
							a_beh += 1
							a_beh_pitch[pitch] = int(a_beh_pitch.get(pitch, 0)) + 1
						if _sphere_hits_stone(stones, cam_a, sphere.radius) != "":
							sph_a += 1
						if _sphere_hits_stone(stones, cam_b, sphere.radius) != "":
							sph_b += 1
						var cl_a := _clear_stone(stones, cam_a)
						var cl_b := _clear_stone(stones, cam_b)
						a_min_clear = minf(a_min_clear, cl_a)
						b_min_clear = minf(b_min_clear, cl_b)
						a_clear_sum += cl_a
						if cl_a >= 0.0 and cl_a < 0.05:
							a_close += 1
						if cl_b >= 0.0 and cl_b < 0.05:
							b_close += 1
						if not in_b.is_empty():
							b_in += 1
						if not beh_b.is_empty():
							b_beh += 1
							var reach := false
							var d_base := Vector2(px - OBS.x, pz - OBS.y).length()
							var clear_st := true
							for s2 in stones:
								if Vector2(px - float(s2["x"]), pz - float(s2["z"])).length() < float(s2["r"]) + 0.16 + 0.33:
									clear_st = false
							if d_base > 2.95 and d_base < 11.0 and clear_st:
								reach = true
								b_reach += 1
								if cam_b.y < float(island._ground_at(cam_b.x, cam_b.z)) + 1.0:
									b_low += 1
							if first_behind.size() < 8:
								first_behind.append({"px": px, "pz": pz, "py": py, "yaw": yaw, "pitch": pitch, "occ": beh_b, "reach": reach})
						if not beh_o.is_empty():
							old_beh += 1
						if has_rule and safe_after < safe_before - 0.005 and in_b.is_empty() and beh_b.is_empty():
							fpull += 1
							var cut := (safe_before - safe_after) * (desired - head).length()
							fpull_sum += cut
							fpull_max = maxf(fpull_max, cut)
							fpull_open += 1
							# The rule casts head -> raw_end (the boom before the ground clamp).
							# Classify the hit on that raw ray and whether the ground clamp
							# lifted the old (735 rule) camera clear of it.
							var raw_end := head + (desired - head) * safe_before
							var raw_beh := _segment_hits_stone_foot(stones, raw_end, head)
							var raw_in := _in_stone(stones, raw_end)
							var raw_foot := ""
							for s3 in stones:
								var hdf := Vector2(raw_end.x - float(s3["x"]), raw_end.z - float(s3["z"])).length()
								if hdf <= float(s3["fr"]) and raw_end.y >= float(s3["fy0"]) and raw_end.y <= float(s3["fy1"]):
									raw_foot = String(s3["name"])
							var lifted := cam_b.y > raw_end.y + 0.001
							var rq := PhysicsRayQueryParameters3D.create(head, raw_end, 1, [explorer.get_rid()])
							var rh := space.intersect_ray(rq)
							var why := "nohit"
							if rh.is_empty():
								if raw_foot != "":
									why = "raw_inside_foot"
								elif raw_in != "":
									why = "raw_inside_stone"
								elif raw_beh != "":
									why = "raw_behind_" + raw_beh
								else:
									why = "nohit_other"
							else:
								var hp: Vector3 = rh.position
								var col_obj: Object = rh.get("collider")
								why = "ray_body:" + (String((col_obj as Node).name) if col_obj is Node else "?")
								for s3b in stones:
									var hd4 := Vector2(hp.x - float(s3b["x"]), hp.z - float(s3b["z"])).length()
									if hd4 <= float(s3b["fr"]) + 0.02 and hd4 > float(s3b["r"]) - 0.02 and hp.y >= float(s3b["fy0"]) - 0.02 and hp.y <= float(s3b["fy1"]) + 0.02:
										why = "ray_foot_rim:" + String(s3b["name"])
							why = why + ("+lifted" if lifted else "+nolift")
							fpull_hist[why] = int(fpull_hist.get(why, 0)) + 1
							if first_fpull.size() < 4:
								first_fpull.append({"px": px, "pz": pz, "py": py, "yaw": yaw, "pitch": pitch})
							if samples_fpull.size() < 6:
								samples_fpull.append("stand=(%.2f,%.2f) pitch=%.2f yaw=%.1f occ_before=%s raw_behind=%s raw_foot_in=%s lifted=%s cut=%.3f safe_before=%.3f safe_after=%.3f" % [px, pz, pitch, rad_to_deg(yaw), _sphere_hits_stone(stones, cam_b, 0.0), raw_beh, raw_foot, str(lifted), cut, safe_before, safe_after])
	var hist_txt: Array = []
	for hk in fpull_hist:
		hist_txt.append("%s:%d" % [String(hk), int(fpull_hist[hk])])
	hist_txt.sort()
	print("QA738 camscan state=%s total=%d after: cam_inside=%d stone_between=%d reachable_between=%d reachable_low_between=%d cam_sphere_touch=%d cam_within_5cm_of_surface=%d cam_min_clear=%.3f cam_mean_clear=%.3f | before(735 rule): cam_inside=%d stone_between=%d reachable=%d reachable_low=%d cam_sphere_touch=%d cam_within_5cm_of_surface=%d cam_min_clear=%.3f | old_exclude_between=%d | pullin_where_old_cam_clear=%d (visible_foot_between=%d no_foot_between=%d hist=[%s]) cut_sum=%.2f cut_max=%.3f m" % [
		state, total, a_in, a_beh, a_reach, a_low, sph_a, a_close, a_min_clear, a_clear_sum / 108864.0, b_in, b_beh, b_reach, b_low, sph_b, b_close, b_min_clear, old_beh, fpull, fpull_foot, fpull_open, ";".join(PackedStringArray(hist_txt)), fpull_sum, fpull_max])
	var bk: Array = []
	for p3 in a_beh_pitch:
		bk.append("pitch=%.2f:%d" % [float(p3), int(a_beh_pitch[p3])])
	bk.sort()
	print("QA738 camscan after_behind_by_pitch %s" % " ".join(PackedStringArray(bk)))
	for line2: String in samples_fpull:
		print("QA738 camscan sample_pullin %s" % line2)
	_check(a_in == 0 and a_beh == 0, "738 %s after rule: no sampled stone inside or between camera and child (%d/%d)" % [state, a_in, a_beh])
	print("QA738 camscan sample_behind_count=%d pullin_sample_count=%d" % [first_behind.size(), first_fpull.size()])
	for sm in first_behind:
		await _live_cam(island, stones, float(sm["px"]), float(sm["pz"]), float(sm["yaw"]), float(sm["pitch"]), "behind_sweep")
	for sm2 in first_fpull:
		await _live_cam(island, stones, float(sm2["px"]), float(sm2["pz"]), float(sm2["yaw"]), float(sm2["pitch"]), "pullin_sweep")
	await _live_cam(island, stones, 11.63, 17.88, deg_to_rad(30.0), 0.0, "bad_stand")


func _camera738(island) -> void:
	var stones := _stone_meshes(island)
	var geo := _moon_geo(island)
	var target: Node = geo["target"]
	var tpos: Vector3 = (target as Node3D).global_position
	var stands := [
		["lane_north", 10.0, 26.4, "aim"],
		["arc150", 7.40, 24.50, "aim"],
		["south_of_Moon3", 14.59, 24.2, "north"],
		["south_of_Moon0", 8.63, 16.4, "north"],
	]
	for sp: Array in stands:
		var px: float = float(sp[1])
		var pz: float = float(sp[2])
		await _place(island, px, pz, true)
		if String(sp[3]) == "north":
			explorer.rotation.y = 0.0
			explorer.look_pitch = 0.0
			explorer._chase_started = false
		else:
			_aim_shot_at(tpos)
		await _seconds(0.4)
		explorer.camera.make_current()
		await _frames(18)
		_play()
		var cam: Camera3D = explorer.camera
		var hpos: Vector3 = explorer.global_position
		var head := hpos + Vector3(0, 1.45, 0)
		var cpos: Vector3 = cam.global_position
		var fwd: Vector3 = -cam.global_basis.z
		var deg := rad_to_deg(acos(clampf(fwd.normalized().dot((tpos - cpos).normalized()), -1.0, 1.0)))
		var chit := _ray_q(cpos, cpos + fwd * 30.0, 3)
		var chit_name := "none"
		var chit_dist := -1.0
		if not chit.is_empty():
			chit_name = _chain(chit.collider as Node)
			chit_dist = cpos.distance_to(chit.position as Vector3)
		var between := _segment_hits_stone(stones, cpos, head)
		var inside := _in_stone(stones, cpos)
		print("QA738 chase state=%s label=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) cam_to_head=%.2f cam_to_target=%.2f cam_angle=%.1f cam_safe=%.3f blocked=%s cam_in_stone=%s stone_between=%s centre_ray=%s@%.2f" % [
			state, String(sp[0]), hpos.x, hpos.y, hpos.z, cpos.x, cpos.y, cpos.z,
			cpos.distance_to(head), Vector2(cpos.x - tpos.x, cpos.z - tpos.z).length(), deg,
			float(explorer._cam_safe), str(explorer.camera_blocked), inside, between, chit_name, chit_dist])
		_check(inside.is_empty() and between.is_empty(), "738 %s chase %s: no stone inside or between camera and child" % [state, String(sp[0])])
		if String(sp[0]) == "lane_north" or String(sp[0]) == "arc150":
			_check(cpos.distance_to(head) >= 4.0 and float(explorer._cam_safe) >= 0.99 and not explorer.camera_blocked,
				"738 %s chase %s keeps the full open boom (%.2f m, safe %.3f)" % [state, String(sp[0]), cpos.distance_to(head), float(explorer._cam_safe)])
	# lane_north third-person aim at the moon top: read the aim ray.
	await _place(island, 10.0, 26.4, true)
	_aim_shot_at(_moon_pt(geo, Vector3(0, 1.26, 0)))
	await _frames(16)
	_play()
	explorer.camera.make_current()
	await _frames(4)
	var cam5: Camera3D = explorer.camera
	var ahit5 := "none"
	var adist5 := -1.0
	if explorer.aim.is_colliding():
		ahit5 = _chain(explorer.aim.get_collider() as Node)
		adist5 = cam5.global_position.distance_to(explorer.aim.get_collision_point())
	print("QA738 north_top_centre_ray state=%s cam=(%.2f,%.2f,%.2f) aim_hit=%s@%.2f current=%s" % [
		state, cam5.global_position.x, cam5.global_position.y, cam5.global_position.z, ahit5, adist5
		, "none" if explorer.current_target == null else _chain(explorer.current_target as Node)])
	await _live_cam(island, stones, 11.63, 17.88, deg_to_rad(30.0), 0.0, "bad_stand")
	# Eye camera rule: direct resolve at 0.30 m from the Moon0 axis (inside the
	# stone shape r=0.40 and the foot shape r=0.54), then a live walk into it.
	var moon0 := Vector2(8.63, 17.88)
	var ex := moon0.x
	var ez := moon0.y - 0.30
	_play()
	explorer.third_person = false
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(ex, _gy(island, ex, ez) + 0.08, ez)
	explorer.camera.position = Vector3(0, 1.42, 0)
	await _frames(1)
	for k in 4:
		explorer._resolve_camera_collision(0.016, 1.42)
	var push_direct: Vector3 = explorer.camera.global_position - (explorer.global_position + Vector3(0, 1.42, 0))
	print("QA738 eye_direct state=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) push_len=%.3f dist_to_axis=%.2f (stone r %.2f foot r %.2f)" % [
		state, explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
		explorer.camera.global_position.x, explorer.camera.global_position.y, explorer.camera.global_position.z,
		push_direct.length(), Vector2(explorer.camera.global_position.x - moon0.x, explorer.camera.global_position.z - moon0.y).length(),
		0.40, 0.54])
	await _seconds(0.3)
	# Live first-person walk into Moon0.
	_play()
	explorer.velocity = Vector3.ZERO
	var sx0 := moon0.x
	var sz0 := moon0.y - 1.35
	explorer.global_position = Vector3(sx0, _gy(island, sx0, sz0) + 0.08, sz0)
	explorer.rotation.y = atan2(-(moon0.x - sx0), -(moon0.y - sz0))
	explorer.look_pitch = 0.0
	explorer.camera.rotation.x = 0.0
	await _seconds(0.25)
	_play()
	_key(KEY_W, true)
	var max_push := 0.0
	var min_eye_axis := 99.0
	var min_child_axis := 99.0
	for f in 110:
		await physics_frame
		if not explorer.active:
			_play()
		var chp: Vector3 = explorer.global_position
		min_child_axis = minf(min_child_axis, Vector2(chp.x - moon0.x, chp.z - moon0.y).length())
		min_eye_axis = minf(min_eye_axis, Vector2(explorer.camera.global_position.x - moon0.x, explorer.camera.global_position.z - moon0.y).length())
		max_push = maxf(max_push, explorer.camera_push.length())
	_key(KEY_W, false)
	await _seconds(0.15)
	_play()
	print("QA738 eye_live state=%s stone=Moon0 child_axis_min=%.3f eye_axis_min=%.3f max_camera_push=%.3f cam=(%.2f,%.2f,%.2f) child=(%.2f,%.2f,%.2f)" % [
		state, min_child_axis, min_eye_axis, max_push,
		explorer.camera.global_position.x, explorer.camera.global_position.y, explorer.camera.global_position.z,
		explorer.global_position.x, explorer.global_position.y, explorer.global_position.z])
	explorer.third_person = true
	explorer.camera.position = Vector3.ZERO
	explorer.camera_push = Vector3.ZERO
	explorer.look_pitch = 0.0
	explorer.rotation.y = 0.0


func _stones738(island) -> void:
	_play()
	var bodies: Array = explorer.get_tree().get_nodes_in_group("camera_ignored_solids")
	print("QA738 stones state=%s group_bodies=%d" % [state, bodies.size()])
	var stone_c: Array = []
	var stone_top: Array = []
	var stone_r: Array = []
	var stone_axis: Array = []
	for i in 6:
		var body := island.find_child("MoonSolid%d" % i, true, false) as StaticBody3D
		var mi := island.find_child("Moon%d" % i, true, false) as MeshInstance3D
		var fi := island.find_child("MoonFoot%d" % i, true, false) as MeshInstance3D
		var mesh_cyl := mi.mesh as CylinderMesh
		var foot_cyl := fi.mesh as CylinderMesh
		var mesh_y0: float = mi.global_position.y - mesh_cyl.height * 0.5
		var mesh_y1: float = mi.global_position.y + mesh_cyl.height * 0.5
		var foot_y0: float = fi.global_position.y - foot_cyl.height * 0.5
		var foot_y1: float = fi.global_position.y + foot_cyl.height * 0.5
		var shp_txt: Array = []
		var st_ok := true
		var ft_ok := false
		var shp_n := 0
		if body == null:
			_check(false, "738 stone MoonSolid%d exists" % i)
			continue
		for ch in body.get_children():
			var cs := ch as CollisionShape3D
			if cs == null or not (cs.shape is CylinderShape3D):
				continue
			shp_n += 1
			var cyl := cs.shape as CylinderShape3D
			var cy: float = cs.global_position.y
			var y0: float = cy - cyl.height * 0.5
			var y1: float = cy + cyl.height * 0.5
			shp_txt.append("%s r=%.3f h=%.3f span=%+.3f..%+.3f" % [String(cs.name), cyl.radius, cyl.height, y0 - mesh_y0, y1 - mesh_y0])
			if String(cs.name) == "StoneShape":
				st_ok = absf(cyl.radius - mesh_cyl.top_radius) <= 0.001 and absf(y0 - mesh_y0) <= 0.002 and absf(y1 - mesh_y1) <= 0.002
			if String(cs.name) == "FootShape":
				ft_ok = absf(cyl.radius - (mesh_cyl.top_radius + 0.14)) <= 0.001 and absf(y0 - foot_y0) <= 0.002 and absf(y1 - foot_y1) <= 0.002 and absf(cyl.height - 0.24) <= 0.001
		print("QA738 stone i=%d body=%s layer=%d mask=%d in_group=%s shapes=%d mesh_Moon%d r=%.3f span=(%.3f,%.3f) foot r=%.3f span=(%.3f,%.3f) collider=[%s] stone_matches=%s foot_matches=%s" % [
			i, String(body.name), body.collision_layer, body.collision_mask, str(body.is_in_group("camera_ignored_solids")), shp_n,
			i, mesh_cyl.top_radius, mesh_y0, mesh_y1, foot_cyl.top_radius, foot_y0, foot_y1, " ".join(PackedStringArray(shp_txt)), str(st_ok), str(ft_ok)])
		_check(shp_n == 2 and st_ok and ft_ok, "738 MoonSolid%d: StoneShape matches visible moon mesh and FootShape matches the 0.24 m foot" % i)
		stone_c.append({"x": mi.global_position.x, "z": mi.global_position.z, "r": mesh_cyl.top_radius, "y0": mesh_y0, "y1": mesh_y1})
		stone_top.append(mesh_y1)
		stone_r.append(mesh_cyl.top_radius)
		stone_axis.append(Vector2(mi.global_position.x, mi.global_position.z))
	# Feet on the stone tops: calibrate rest height on flat ground near the lane.
	_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(10.0, _gy(island, 10.0, 26.4) + 0.08, 26.4)
	await _seconds(1.0)
	_play()
	var y_flat: float = explorer.global_position.y
	var g_flat: float = _gy(island, explorer.global_position.x, explorer.global_position.z)
	var bottom_off := -0.02
	for chp in explorer.get_children():
		var csb := chp as CollisionShape3D
		if csb != null and csb.shape is CapsuleShape3D:
			bottom_off = csb.position.y - (csb.shape as CapsuleShape3D).height * 0.5
			break
	var k_off: float = bottom_off
	print("QA738 flat_rest state=%s child_y=%.3f terrain=%.3f capsule_bottom_off=%.3f feet_minus_terrain=%.3f" % [state, y_flat, g_flat, bottom_off, y_flat + bottom_off - g_flat])
	for i in 6:
		var top: float = float(stone_top[i])
		var ax: float = float((stone_axis[i] as Vector2).x)
		var az: float = float((stone_axis[i] as Vector2).y)
		_play()
		explorer.third_person = true
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(ax, top + 0.75, az)
		await _seconds(1.5)
		var ys: Array = []
		for f in 40:
			await physics_frame
			ys.append(explorer.global_position.y)
		_play()
		var ymin: float = 99.0
		var ymax := -99.0
		var ysum := 0.0
		for yv in ys:
			ymin = minf(ymin, float(yv))
			ymax = maxf(ymax, float(yv))
			ysum += float(yv)
		var yavg: float = ysum / float(ys.size())
		var feet: float = yavg + k_off
		var delta: float = feet - top
		var drift: float = Vector2(explorer.global_position.x - ax, explorer.global_position.z - az).length()
		print("QA738 top state=%s stone=Moon%d mesh_top=%.3f child_y=%.3f..%.3f avg=%.3f feet_y=%.3f delta_vs_top=%+.3f drift=%.3f" % [
			state, i, top, ymin, ymax, yavg, feet, delta, drift])
		_check(absf(delta) <= 0.02 and drift <= 0.30, "738 %s child stands on Moon%d top: feet %+.3f m vs mesh top, drift %.2f m" % [state, i, delta, drift])
	# Push into each stone from 6 angles, first person, camera push tracked.
	var push_bad := 0
	for i in 6:
		var ax2: float = float((stone_axis[i] as Vector2).x)
		var az2: float = float((stone_axis[i] as Vector2).y)
		var rr: float = float(stone_r[i])
		for ai in 6:
			var ang := TAU * float(ai) / 6.0 + 0.25
			var start_r: float = rr + 0.14 + 0.9
			var sx: float = ax2 + cos(ang) * start_r
			var sz: float = az2 + sin(ang) * start_r
			_play()
			explorer.third_person = false
			explorer.velocity = Vector3.ZERO
			explorer.global_position = Vector3(sx, _gy(island, sx, sz) + 0.08, sz)
			explorer.rotation.y = atan2(-(ax2 - sx), -(az2 - sz))
			explorer.look_pitch = 0.0
			explorer.camera.rotation.x = 0.0
			await _seconds(0.25)
			_play()
			_key(KEY_W, true)
			var min_axis := 99.0
			var max_push := 0.0
			var min_cam_axis := 99.0
			var start_dot := 0.0
			for f in 100:
				await physics_frame
				if not explorer.active:
					_play()
				var p: Vector3 = explorer.global_position
				var dax := Vector2(p.x - ax2, p.z - az2).length()
				min_axis = minf(min_axis, dax)
				var cp: Vector3 = explorer.camera.global_position
				min_cam_axis = minf(min_cam_axis, Vector2(cp.x - ax2, cp.z - az2).length())
				max_push = maxf(max_push, explorer.camera_push.length())
			_key(KEY_W, false)
			await _seconds(0.15)
			_play()
			var endp: Vector3 = explorer.global_position
			var end_r := Vector2(endp.x - ax2, endp.z - az2).length()
			var toward := Vector2(ax2 - sx, az2 - sz).normalized()
			var proceeded := Vector2(endp.x - sx, endp.z - sz).dot(toward)
			var clear_foot := min_axis - (rr + 0.14)
			# Capsule (r 0.33) contact at the 0.24 m foot top is foot r + 0.3175 = r + 0.4575; allow 3.8 cm of solver tolerance.
			var ok_push := min_axis >= rr + 0.42 and end_r > rr + 0.40 and max_push <= 0.001
			if not ok_push:
				push_bad += 1
			print("QA738 push state=%s stone=Moon%d ang=%.0f min_axis=%.3f clear_foot=%+.3f end_r=%.3f toward_walk=%.2f max_cam_push=%.3f min_cam_axis=%.3f ok=%s" % [
				state, i, rad_to_deg(ang), min_axis, clear_foot, end_r, proceeded, max_push, min_cam_axis, str(ok_push)])
	print("QA738 push_summary state=%s walks=%d bad=%d" % [state, 36, push_bad])
	# Through walks along the radial line through each stone, toward the court.
	for i in 6:
		var ax3: float = float((stone_axis[i] as Vector2).x)
		var az3: float = float((stone_axis[i] as Vector2).y)
		var rr3: float = float(stone_r[i])
		var out_dir := Vector2(ax3 - OBS.x, az3 - OBS.y).normalized()
		var start := Vector2(ax3, az3) + out_dir * (rr3 + 1.5)
		var goal := Vector2(ax3, az3) - out_dir * 1.5
		_play()
		explorer.third_person = true
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(start.x, _gy(island, start.x, start.y) + 0.08, start.y)
		explorer.rotation.y = atan2(-(goal.x - start.x), -(goal.y - start.y))
		explorer.look_pitch = 0.0
		await _seconds(0.25)
		_play()
		_key(KEY_W, true)
		var min_axis3 := 99.0
		var reached := false
		for f in 220:
			await physics_frame
			if not explorer.active:
				_play()
			var p3: Vector3 = explorer.global_position
			min_axis3 = minf(min_axis3, Vector2(p3.x - ax3, p3.z - az3).length())
			if Vector2(p3.x - goal.x, p3.z - goal.y).length() <= 0.35:
				reached = true
				break
		_key(KEY_W, false)
		await _seconds(0.15)
		_play()
		var end3: Vector3 = explorer.global_position
		var end_r3 := Vector2(end3.x - ax3, end3.z - az3).length()
		print("QA738 through state=%s stone=Moon%d min_axis=%.3f end_r=%.3f reached=%s" % [state, i, min_axis3, end_r3, str(reached)])
		_check(not reached and min_axis3 >= rr3 + 0.42, "738 %s through walk is stopped by Moon%d (min axis %.3f, r %.2f)" % [state, i, min_axis3, rr3])
	explorer.third_person = true
	explorer.look_pitch = 0.0
	explorer.rotation.y = 0.0


func _geom738(island) -> void:
	var geo := _moon_geo(island)
	var lm: Node3D = geo["lm"] as Node3D
	var orbits := lm.find_child("MoonOrbits", true, false) as Node3D
	var meta_txt := "none"
	if lm.has_meta("wonder_face_centre") and lm.has_meta("wonder_face_radius"):
		var mc: Vector3 = (geo["xf"] as Transform3D) * (lm.get_meta("wonder_face_centre") as Vector3)
		meta_txt = "centre=(%.3f,%.3f,%.3f) r=%.3f orbs=%d" % [mc.x, mc.y, mc.z, float(lm.get_meta("wonder_face_radius")) * float(geo["scale"]),
			(lm.get_meta("wonder_face_orbs") as Array).size() if lm.has_meta("wonder_face_orbs") else -1]
	print("QA738 geom state=%s merge=%s orbits_found=%s meta=[%s] expected_centre=(%.3f,%.3f,%.3f) r=%.3f" % [
		state, "off" if OS.get_environment("STARLIGHT_QA_NO_MERGE") == "1" else "on", str(orbits != null), meta_txt,
		float((geo["centre"] as Vector3).x), float((geo["centre"] as Vector3).y), float((geo["centre"] as Vector3).z), float(geo["r"])])
	if orbits != null:
		for ch in orbits.get_children():
			var mi := ch as MeshInstance3D
			if mi != null and mi.mesh is SphereMesh:
				var sm := mi.mesh as SphereMesh
				print("QA738 geom orb name=%s pos=(%.3f,%.3f,%.3f) r=%.3f visible=%s" % [
					String(mi.name), mi.global_position.x, mi.global_position.y, mi.global_position.z,
					sm.radius * mi.global_transform.basis.get_scale().x, str(mi.is_visible_in_tree())])
	var meta_orbs: Array = []
	if lm.has_meta("wonder_face_orbs"):
		meta_orbs = lm.get_meta("wonder_face_orbs") as Array
	var worst := 0.0
	var orbs: Array = geo["orbs"]
	for i in mini(meta_orbs.size(), orbs.size()):
		var mp: Vector3 = (geo["xf"] as Transform3D) * ((meta_orbs[i] as Dictionary).get("at", Vector3.ZERO) as Vector3)
		worst = maxf(worst, mp.distance_to((orbs[i] as Dictionary)["pos"]))
	print("QA738 geom meta_vs_expected_orbs=%d/%d worst_pos_diff=%.4f" % [meta_orbs.size(), orbs.size(), worst])


func _batches738(island) -> void:
	var grp: Node = island.find_child(DRESS, true, false)
	if grp == null:
		return
	var total := 0
	for ch in grp.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var tris: int = mi.mesh.get_faces().size() / 3
		total += tris
		var mats: Array[String] = []
		for s in mi.mesh.get_surface_count():
			var m: Material = mi.get_active_material(s)
			mats.append(_mat_hex(mi) if m is StandardMaterial3D else (m.get_class() if m != null else "none"))
		print("QA738 batch name=%s visible=%s tris=%d surfaces=%d mats=[%s] cast_shadow=%d" % [
			String(mi.name), str(mi.is_visible_in_tree()), tris, mi.mesh.get_surface_count(), " ".join(mats), mi.cast_shadow])
	print("QA738 batches children=%d batch_tris_total=%d display=%s" % [grp.get_child_count(), total, DisplayServer.get_name()])


func _place_fp(island, sx: float, sz: float, look: Vector3) -> void:
	_play()
	if explorer.third_person:
		explorer.toggle_view()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, _gy(island, sx, sz) + 0.10, sz)
	await _frames(3)
	_aim_at(look)
	await _seconds(0.6)
	explorer.camera.rotation.x = explorer.look_pitch
	explorer.camera.make_current()
	await _frames(12)
	game.hud.visible = false


func _place_third(island, sx: float, sz: float, look: Vector3, yaw_deg: float, pitch: float, scripted: bool) -> void:
	_play()
	if not explorer.third_person:
		explorer.toggle_view()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, _gy(island, sx, sz) + 0.10, sz)
	await _seconds(0.2)
	if scripted:
		explorer.rotation.y = deg_to_rad(yaw_deg)
		explorer.look_pitch = pitch
		explorer._chase_started = false
	else:
		_aim_shot_at(look)
	await _seconds(0.7)
	explorer.camera.make_current()
	await _frames(18)
	game.hud.visible = false


func _capture_still(vtag: String) -> void:
	if still_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	game.hud.visible = false
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var name_text := "738-%s-%s-day.png" % [state, vtag]
	img.save_png(still_dir.path_join(name_text))
	print("QA738 still saved %s" % name_text)


func _stills738(island) -> void:
	var geo := _moon_geo(island)
	var specs := [
		{"tag": "bad-camera-stand", "view": "third", "sx": 11.63, "sz": 17.88, "yaw_deg": 30.0, "pitch": 0.0},
		{"tag": "lane-north-moon-shot", "view": "third", "sx": 10.0, "sz": 26.4, "point": "moon_top"},
		{"tag": "moon-aim-inside", "view": "first", "sx": 10.0, "sz": 26.4, "point": "moon_bottom"},
	]
	for spec: Dictionary in specs:
		var vtag: String = str(spec["tag"])
		var sx: float = float(spec["sx"])
		var sz: float = float(spec["sz"])
		var look := Vector3.ZERO
		if spec.has("point"):
			if String(spec["point"]) == "moon_top":
				look = _moon_pt(geo, Vector3(0, 1.26, 0))
			else:
				look = _moon_pt(geo, Vector3(0, -1.26, 0))
		game.island.hour.apply_hour("low-tide", false)
		if String(spec["view"]) == "first":
			await _place_fp(island, sx, sz, look)
		else:
			await _place_third(island, sx, sz, look, float(spec.get("yaw_deg", 0.0)), float(spec.get("pitch", 0.0)), spec.has("yaw_deg"))
		await _capture_still(vtag)
	game.island.hour.apply_hour("low-tide", false)
