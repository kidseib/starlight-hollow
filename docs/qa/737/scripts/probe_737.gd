extends "res://tools/qa/qa_base.gd"

## Piece 737 probe: fix the two 736-audit must-fixes in 735.
## Mode aim: inside-box moon aim at every visible moon face point, the lower
##   rim and every ring orb, first and third person; away cases stay silent;
##   aimed controls fire.
## Mode camscan: chase camera sweep around the six moon stones (108,864 sampled
##   stand/yaw/pitch directions): camera inside a stone, stone between camera
##   and child, reachable open ground counts, live checks.
## Mode camera: chase camera at lane_north, arc150, south_of_Moon3, south_of_Moon0
##   and the audited bad stand (11.63,17.88 yaw 30 deg pitch 0), plus eye push.
## Mode stills: before/after stills (moon aim inside box, bad camera stand,
##   lane_north moon shot) at day and noon.
## Env: STARLIGHT_QA_737_MODE = aim | camscan | camera | stills | all
##      STARLIGHT_QA_737_STATE = before | after
## Args: <still_dir>.

const DRESS := "HollowDress727"
const OBS := Vector2(10.0, 23.0)
const HOURS_SHOW := ["low-tide", "green-noon"]
const LABEL_HOUR := {"low-tide": "day", "green-noon": "noon"}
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
const AWAY_STANDS := [
	["arc170", 7.05, 23.52],
	["arc190", 7.05, 22.48],
	["lane_north", 10.0, 26.4],
]
const STILLS := [
	{"tag": "moon-aim-inside", "view": "first", "sx": 10.0, "sz": 26.4, "point": "moon_bottom"},
	{"tag": "bad-camera-stand", "view": "third", "sx": 11.63, "sz": 17.88, "yaw_deg": 30.0, "pitch": 0.0},
	{"tag": "lane-north-moon-shot", "view": "third", "sx": 10.0, "sz": 26.4, "point": "moon_top"},
]

var still_dir := ""
var tag := "run"
var state := "before"
var mode := "all"
var island_root: Node = null
var all_lines: Array = []


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_737_TAG")
	if tag.is_empty():
		tag = "run"
	state = OS.get_environment("STARLIGHT_QA_737_STATE")
	if state.is_empty():
		state = "before"
	mode = OS.get_environment("STARLIGHT_QA_737_MODE")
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
	_check(island != null and island.id == "hollow", "737 loaded Lantern Hollow (%s)" % str(island.id if island != null else "none"))
	print("QA737 window tag=%s state=%s mode=%s image=%dx%d display=%s version=%s merge=%s" % [
		tag, state, mode, root.get_texture().get_width(), root.get_texture().get_height(),
		DisplayServer.get_name(), str(ProjectSettings.get_setting("application/config/version", "?")),
		"off" if OS.get_environment("STARLIGHT_QA_NO_MERGE") == "1" else "on"])
	island_root = island
	all_lines = []
	if island.has_signal("narrated") and not island.narrated.is_connected(_on_narrated):
		island.narrated.connect(_on_narrated)
	if mode == "aim" or mode == "all":
		await _aim737(island)
	if mode == "camscan" or mode == "all":
		await _camscan737(island)
	if mode == "camera" or mode == "all":
		await _camera737(island)
	if mode == "stills" or mode == "all":
		await _stills737(island)
	if mode == "geom":
		await _geom737(island)
	_check(true, "737 probe mode %s finished" % mode)
	_complete()


func _on_narrated(lines: Array) -> void:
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


func _ray(eye: Vector3, at: Vector3, mask: int) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(eye, at)
	q.collide_with_areas = true
	q.collision_mask = mask
	return (game.get_world_3d() as World3D).direct_space_state.intersect_ray(q)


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


func _in_box(target: ZapTarget, point: Vector3) -> bool:
	for ch in target.get_children():
		var cs := ch as CollisionShape3D
		if cs == null or cs.shape is not BoxShape3D:
			continue
		var half: Vector3 = (cs.shape as BoxShape3D).size * 0.5
		var local: Vector3 = cs.global_transform.affine_inverse() * point
		return absf(local.x) <= half.x and absf(local.y) <= half.y and absf(local.z) <= half.z
	return false


func _moon_geo(island) -> Dictionary:
	var lm: Node3D = island.get("landmark")
	var target: Node = island.get("landmark_target")
	var xf: Transform3D = lm.global_transform
	var sc: float = xf.basis.get_scale().x
	var centre_local := Vector3(0, 2.30, 0)
	var face_local := 1.26
	if lm.has_meta("wonder_face_centre"):
		centre_local = lm.get_meta("wonder_face_centre") as Vector3
	if lm.has_meta("wonder_face_radius"):
		face_local = float(lm.get_meta("wonder_face_radius"))
	var orbs: Array = []
	if lm.has_meta("wonder_face_orbs"):
		for entry in (lm.get_meta("wonder_face_orbs") as Array):
			var d: Dictionary = entry
			orbs.append({"pos": xf * (d.get("at", Vector3.ZERO) as Vector3), "r": float(d.get("radius", 0.0)) * sc})
	else:
		var ring := lm.find_child("MoonOrbits", true, false) as Node3D
		if ring != null:
			for ch in ring.get_children():
				var mi := ch as MeshInstance3D
				if mi != null and mi.mesh is SphereMesh:
					orbs.append({"pos": mi.global_position, "r": (mi.mesh as SphereMesh).radius * mi.global_transform.basis.get_scale().x})
	return {
		"lm": lm, "target": target, "xf": xf, "scale": sc,
		"centre_local": centre_local, "face_local": face_local,
		"centre": xf * centre_local, "radius": face_local * sc,
		"orbs": orbs, "has_meta": lm.has_meta("wonder_face_centre"),
	}


func _moon_local(geo: Dictionary, offset: Vector3) -> Vector3:
	return (geo["xf"] as Transform3D) * ((geo["centre_local"] as Vector3) + offset)


func _aim_points(geo: Dictionary) -> Array:
	var r: float = float(geo["face_local"])
	var pts: Array = [
		["target_centre", (geo["target"] as Node3D).global_position],
		["moon_centre", geo["centre"]],
		["moon_top", _moon_local(geo, Vector3(0, r, 0))],
		["moon_bottom", _moon_local(geo, Vector3(0, -r, 0))],
		["moon_east", _moon_local(geo, Vector3(r, 0, 0))],
		["moon_west", _moon_local(geo, Vector3(-r, 0, 0))],
		["moon_lane", _moon_local(geo, Vector3(0, 0, r))],
		["moon_south", _moon_local(geo, Vector3(0, 0, -r))],
		["moon_ne", _moon_local(geo, Vector3(r * 0.7071, r * 0.7071, 0))],
		["moon_nw", _moon_local(geo, Vector3(-r * 0.7071, r * 0.7071, 0))],
		["moon_se", _moon_local(geo, Vector3(r * 0.7071, -r * 0.7071, 0))],
		["moon_sw", _moon_local(geo, Vector3(-r * 0.7071, -r * 0.7071, 0))],
		["moon_lane_top", _moon_local(geo, Vector3(0, r * 0.7071, r * 0.7071))],
		["moon_lane_bottom", _moon_local(geo, Vector3(0, -r * 0.7071, r * 0.7071))],
		["moon_bottom_rim_e", _moon_local(geo, Vector3(r * 0.5, -r * 0.8660, 0))],
		["moon_bottom_rim_w", _moon_local(geo, Vector3(-r * 0.5, -r * 0.8660, 0))],
	]
	var orbs: Array = geo["orbs"]
	for i in orbs.size():
		pts.append(["ring_orb%d" % i, (orbs[i] as Dictionary)["pos"]])
	return pts


func _moon_cooldown(island) -> float:
	if island.get("wonder_cooldown") == null:
		return 0.0
	return float(island.get("wonder_cooldown"))


func _shot_fired(island, wl: Array) -> Dictionary:
	var cd := _moon_cooldown(island)
	var moon_line := wl.size() > 0 and all_lines.has(str(wl[0]))
	return {"fired": cd > 0.0, "line": moon_line, "lines": all_lines.duplicate(), "cooldown": cd}


func _aim_probe(island, geo: Dictionary, aimp: Vector3, label: String, ptname: String) -> Dictionary:
	_play()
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
	var hpos: Vector3 = explorer.global_position
	var head := hpos + Vector3(0, 1.45, 0)
	var eye := cpos if not explorer.third_person else head
	var target: ZapTarget = geo["target"] as ZapTarget
	var inside := _in_box(target, eye) if target != null else false
	var fwd: Vector3 = -cam.global_basis.z
	var tpos := (geo["target"] as Node3D).global_position
	var deg_box := rad_to_deg(acos(clampf(fwd.normalized().dot((tpos - cpos).normalized()), -1.0, 1.0)))
	if island.get("wonder_cooldown") != null:
		island.set("wonder_cooldown", 0.0)
	all_lines = []
	explorer.pending_zap = true
	await _frames(5)
	var wl: Array = island.get("wonder_line")
	var res := _shot_fired(island, wl)
	explorer.pending_zap = false
	var cur_name := "none"
	if explorer.current_target != null:
		cur_name = _chain(explorer.current_target as Node)
	print("QA737 aim state=%s view=%s stand=%s point=%s eye_in_box=%s cam=(%.2f,%.2f,%.2f) eye=(%.2f,%.2f,%.2f) cam_angle_box=%.1f fired=%s moon_line=%s cooldown=%.2f current=%s lines=[%s]" % [
		state, "third" if explorer.third_person else "first", label, ptname,
		str(inside), cpos.x, cpos.y, cpos.z, eye.x, eye.y, eye.z, deg_box,
		str(res["fired"]), str(res["line"]), float(res["cooldown"]), cur_name,
		"|".join(PackedStringArray(res["lines"]))])
	return res


func _aim_away(island, geo: Dictionary, label: String, turn: float, expect_fire: bool, force_first := false) -> void:
	_play()
	if force_first and explorer.third_person:
		explorer.third_person = false
	var cam: Camera3D = explorer.camera
	var hpos: Vector3 = explorer.global_position
	var tpos: Vector3 = (geo["target"] as Node3D).global_position
	var to := tpos - (hpos + Vector3(0, 1.45, 0))
	if is_zero_approx(turn) and explorer.third_person:
		_aim_shot_at(tpos)
	else:
		explorer.rotation.y = atan2(-to.x, -to.z) + turn
		if is_zero_approx(turn):
			explorer.look_pitch = atan2(to.y, Vector2(to.x, to.z).length())
		else:
			explorer.look_pitch = 0.0
		cam.rotation.x = explorer.look_pitch
		cam.rotation.y = 0.0
		explorer._chase_started = false
	await _frames(22)
	_play()
	if explorer.third_person:
		explorer.camera.make_current()
		await _frames(4)
	var cpos: Vector3 = cam.global_position
	var head := hpos + Vector3(0, 1.45, 0)
	var eye := cpos if not explorer.third_person else head
	var target: ZapTarget = geo["target"] as ZapTarget
	var inside := _in_box(target, eye) if target != null else false
	if island.get("wonder_cooldown") != null:
		island.set("wonder_cooldown", 0.0)
	all_lines = []
	explorer.pending_zap = true
	await _frames(5)
	var wl: Array = island.get("wonder_line")
	var res := _shot_fired(island, wl)
	explorer.pending_zap = false
	var cur_name := "none"
	if explorer.current_target != null:
		cur_name = _chain(explorer.current_target as Node)
	print("QA737 away state=%s view=%s stand=%s turn=%.0f eye_in_box=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) fired=%s cooldown=%.2f current=%s lines=[%s]" % [
		state, "third" if explorer.third_person else "first", label, rad_to_deg(turn), str(inside),
		hpos.x, hpos.y, hpos.z, cpos.x, cpos.y, cpos.z, str(res["fired"]),
		float(res["cooldown"]), cur_name, "|".join(PackedStringArray(res["lines"]))])
	if expect_fire:
		_check(res["fired"], "737 aimed control %s %s %s fires" % [state, label, "third" if explorer.third_person else "first"])
	else:
		_check(not res["fired"], "737 away %s %s %s turn %.0f does not fire moon" % [state, label, "third" if explorer.third_person else "first", rad_to_deg(turn)])


## Diagnostic: the Hourglass zap box and the ray from lane_north first person to
## the ring orb at local angle 205.7 deg (ring_orb4), plus the same ray as the
## moon sphere/ring orbs see it.
func _geom737(island) -> void:
	var geo := _moon_geo(island)
	var eh: Node = island.find_child("Hourglass", true, false)
	print("QA737 geom hourglass=%s" % str(eh != null))
	var htarget: ZapTarget = null
	var hpos := Vector3.ZERO
	var hsize := Vector3.ZERO
	if eh != null:
		for ch in eh.find_children("*", "ZapTarget", true, false):
			htarget = ch as ZapTarget
			break
		if htarget == null:
			for ch2 in eh.get_children():
				if ch2 is ZapTarget:
					htarget = ch2 as ZapTarget
					break
		if htarget != null:
			hpos = htarget.global_position
			for cs in htarget.get_children():
				var shape := cs as CollisionShape3D
				if shape != null and shape.shape is BoxShape3D:
					hsize = (shape.shape as BoxShape3D).size
	print("QA737 geom hourglass_target=%s pos=(%.2f,%.2f,%.2f) size=(%.2f,%.2f,%.2f)" % [
		"none" if htarget == null else _chain(htarget), hpos.x, hpos.y, hpos.z, hsize.x, hsize.y, hsize.z])
	var px := 10.0
	var pz := 26.4
	var eye := Vector3(px, _gy(island, px, pz) + 0.08 + 1.42, pz)
	var orbs: Array = geo["orbs"]
	if orbs.size() > 4:
		var orb4: Vector3 = (orbs[4] as Dictionary)["pos"]
		var orb_r: float = float((orbs[4] as Dictionary)["r"])
		var dir := (orb4 - eye).normalized()
		print("QA737 geom eye=(%.2f,%.2f,%.2f) orb4=(%.2f,%.2f,%.2f) orb_r=%.3f dist_orb_centre=%.2f dist_orb_surface=%.2f" % [
			eye.x, eye.y, eye.z, orb4.x, orb4.y, orb4.z, orb_r, eye.distance_to(orb4), eye.distance_to(orb4) - orb_r])
		if htarget != null:
			var hlocal := htarget.global_transform.affine_inverse() * eye
			var hdir := (htarget.global_transform.basis.inverse() * dir).normalized()
			var half := hsize * 0.5
			var tmin := -1.0e9
			var tmax := 1.0e9
			for ax in 3:
				var o: float = hlocal[ax]
				var d: float = hdir[ax]
				if absf(d) < 1.0e-7:
					if absf(o) > half[ax]:
						tmin = 1.0e9
				else:
					var t1: float = (-half[ax] - o) / d
					var t2: float = (half[ax] - o) / d
					tmin = maxf(tmin, minf(t1, t2))
					tmax = minf(tmax, maxf(t1, t2))
			print("QA737 geom hourglass_ray tmin=%.3f tmax=%.3f hit=%s" % [tmin, tmax, str(tmin <= tmax and tmax > 0.0)])
	# Same shot through the real game: first person at lane_north aiming at orb4.
	_play()
	explorer.third_person = false
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(px, _gy(island, px, pz) + 0.08, pz)
	await _seconds(0.3)
	_play()
	if orbs.size() > 4:
		_aim_at((orbs[4] as Dictionary)["pos"])
		await _frames(14)
		_play()
		explorer.camera.make_current()
		await _frames(4)
		var aim: RayCast3D = explorer.aim
		var col_txt := "none"
		var hit_dist := -1.0
		if aim.is_colliding():
			col_txt = _chain(aim.get_collider() as Node)
			hit_dist = explorer.camera.global_position.distance_to(aim.get_collision_point())
		var faces: bool = explorer._faces_inside_target(geo["target"] as ZapTarget)
		print("QA737 geom real_shot current=%s aim_hit=%s aim_hit_dist=%.2f inside_target=%s faces_inside=%s" % [
			"none" if explorer.current_target == null else _chain(explorer.current_target as Node), col_txt, hit_dist,
			"none" if explorer._inside_zap_target() == null else _chain(explorer._inside_zap_target() as Node), str(faces)])
	explorer.third_person = true


func _aim737(island) -> void:
	var geo := _moon_geo(island)
	var pts := _aim_points(geo)
	var orbs: Array = geo["orbs"]
	print("QA737 aim_begin state=%s target=(%.2f,%.2f,%.2f) moon_centre=(%.2f,%.2f,%.2f) moon_r=%.3f ring_orbs=%d ring_r=%.3f face_meta=%s points=%d" % [
		state, (geo["target"] as Node3D).global_position.x, (geo["target"] as Node3D).global_position.y, (geo["target"] as Node3D).global_position.z,
		(geo["centre"] as Vector3).x, (geo["centre"] as Vector3).y, (geo["centre"] as Vector3).z,
		float(geo["radius"]), orbs.size(), float((geo["face_local"] as float)) * float(geo["scale"]), str(geo["has_meta"]), pts.size()])
	var fp_inside_fired := 0
	var fp_inside_total := 0
	var fp_inside_fail: Array = []
	var fp_out_fired := 0
	var fp_out_total := 0
	var tp_fired := 0
	var tp_total := 0
	var tp_fail: Array = []
	var lane_top_fired := false
	for view in ["first", "third"]:
		for st: Array in STANDS:
			var px: float = float(st[1])
			var pz: float = float(st[2])
			for pt: Array in pts:
				_play()
				explorer.third_person = view == "third"
				explorer.velocity = Vector3.ZERO
				explorer.global_position = Vector3(px, _gy(island, px, pz) + 0.08, pz)
				await _seconds(0.25)
				_play()
				var res := await _aim_probe(island, geo, pt[1], str(st[0]), str(pt[0]))
				if view == "first":
					if INSIDE_STANDS.has(String(st[0])):
						fp_inside_total += 1
						if res["fired"]:
							fp_inside_fired += 1
						else:
							fp_inside_fail.append("%s/%s" % [String(st[0]), String(pt[0])])
					else:
						fp_out_total += 1
						if res["fired"]:
							fp_out_fired += 1
				else:
					tp_total += 1
					if res["fired"]:
						tp_fired += 1
					else:
						tp_fail.append("%s/%s" % [String(st[0]), String(pt[0])])
					if String(st[0]) == "lane_north" and String(pt[0]) == "moon_top":
						lane_top_fired = res["fired"]
	print("QA737 aim_summary state=%s points=%d first_inside_fired=%d/%d first_outside_fired=%d/%d third_fired=%d/%d lane_north_moon_top=%s" % [
		state, pts.size(), fp_inside_fired, fp_inside_total, fp_out_fired, fp_out_total, tp_fired, tp_total, str(lane_top_fired)])
	print("QA737 aim_fail_first_inside state=%s [%s]" % [state, " ".join(PackedStringArray(fp_inside_fail))])
	print("QA737 aim_fail_third state=%s [%s]" % [state, " ".join(PackedStringArray(tp_fail))])
	_check(fp_inside_total > 0 and fp_inside_fired == fp_inside_total,
		"737 %s every inside-box first-person shot at the visible moon face, rim and ring fires (%d/%d)" % [state, fp_inside_fired, fp_inside_total])
	_check(lane_top_fired, "737 %s lane_north third-person moon-top shot fires" % state)
	# Away cases: the 735 away list (third 180; first 180 and 90), plus first
	# person 180 and +-90 at the other two inside-box stands. A genuinely
	# away-facing camera must not start the moon wonder.
	for case: Array in AWAY_STANDS:
		var px2: float = float(case[1])
		var pz2: float = float(case[2])
		for view in ["third", "first"]:
			_play()
			explorer.third_person = view == "third"
			explorer.velocity = Vector3.ZERO
			explorer.global_position = Vector3(px2, _gy(island, px2, pz2) + 0.08, pz2)
			await _seconds(0.3)
			_play()
			await _aim_away(island, geo, str(case[0]), PI, false)
			if view == "first":
				await _aim_away(island, geo, str(case[0]), PI * 0.5, false)
			await _aim_away(island, geo, str(case[0]), 0.0, true)
	for case2: Array in [["arc150", 7.40, 24.50], ["arc210", 7.40, 21.50]]:
		var px3: float = float(case2[1])
		var pz3: float = float(case2[2])
		_play()
		explorer.third_person = false
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(px3, _gy(island, px3, pz3) + 0.08, pz3)
		await _seconds(0.3)
		_play()
		for turn2: float in [PI, PI * 0.5, -PI * 0.5]:
			await _aim_away(island, geo, str(case2[0]), turn2, false, true)
		_play()
		explorer.third_person = true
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
		if mi.mesh == null:
			continue
		if mi.mesh is CylinderMesh:
			var cyl := mi.mesh as CylinderMesh
			out.append({"name": nm, "x": mi.global_position.x, "z": mi.global_position.z,
				"y0": mi.global_position.y - cyl.height * 0.5, "y1": mi.global_position.y + cyl.height * 0.5,
				"r": cyl.top_radius})
	return out


func _in_stone(stones: Array, p: Vector3) -> String:
	for s in stones:
		var dx: float = p.x - float(s.x)
		var dz: float = p.z - float(s.z)
		if dx * dx + dz * dz <= float(s.r) * float(s.r) and p.y >= float(s.y0) and p.y <= float(s.y1):
			return String(s.name)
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


func _chase_rule(explorer, space, head: Vector3, desired: Vector3, sphere: SphereShape3D, ex_new: Array, ex_old: Array, use_rule: bool) -> float:
	var safe: float = Explorer.chase_camera_safe_fraction(space, head, desired, sphere, ex_new)
	if use_rule:
		# 737 product static rule; called through Object.call so the same probe
		# still parses on the before tree where the function does not exist.
		safe = float(explorer.call("chase_camera_stone_fraction", space, head, desired, safe, sphere, ex_old))
	return safe


func _camscan737(island) -> void:
	_play()
	var stones := _stone_meshes(island)
	print("QA737 camscan state=%s stones=%d" % [state, stones.size()])
	for s in stones:
		print("QA737 stone name=%s x=%.2f z=%.2f y0=%.2f y1=%.2f r=%.2f" % [String(s.name), float(s.x), float(s.z), float(s.y0), float(s.y1), float(s.r)])
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var sphere: SphereShape3D = explorer._cam_sphere
	var ex_new: Array = explorer._camera_exclude()
	var ex_old: Array = [explorer.get_rid()]
	var gcount: int = explorer.get_tree().get_nodes_in_group("camera_ignored_solids").size()
	var use_rule: bool = state == "after"
	var shapes_txt: Array = []
	for nn: Node in explorer.get_tree().get_nodes_in_group("camera_ignored_solids"):
		var body := nn as StaticBody3D
		shapes_txt.append("%s:%d" % [String(body.name), body.get_child_count()])
	print("QA737 camscan state=%s exclude_new=%d exclude_old=%d group_count=%d sphere_r=%.2f rule=%s bodies=[%s]" % [
		state, ex_new.size(), ex_old.size(), gcount, sphere.radius, str(use_rule), " ".join(PackedStringArray(shapes_txt))])
	_check(gcount == 6 and ex_new.size() == 7, "737 %s group camera_ignored_solids holds the six MoonSolid bodies" % state)
	var pitches := [0.0, 0.3, 0.5, -0.3, -0.5, 0.7, -0.7, 0.9, -0.9]
	var yaws := 24
	var total := 0
	var in_new := 0
	var behind_new := 0
	var behind_reach := 0
	var behind_reach_low := 0
	var behind_old := 0
	var behind_by_pitch := {}
	var samples_behind: Array = []
	var first_behind: Array = []
	for st in stones:
		for ri in 7:
			var rad := 3.0 + 0.5 * float(ri)
			for ai in 12:
				var ang := deg_to_rad(30.0 * float(ai))
				var px: float = float(st.x) + cos(ang) * rad
				var pz: float = float(st.z) + sin(ang) * rad
				var py: float = float(island._ground_at(px, pz)) + 0.08
				var head := Vector3(px, py + 1.45, pz)
				for pitch: float in pitches:
					for yi in yaws:
						var yaw := TAU * float(yi) / float(yaws)
						var hd := _chase_pos(head, yaw, pitch)
						var desired: Vector3 = hd[1]
						var safe_new: float = _chase_rule(explorer, space, head, desired, sphere, ex_new, ex_old, use_rule)
						var safe_old: float = Explorer.chase_camera_safe_fraction(space, head, desired, sphere, ex_old)
						var cam_new: Vector3 = head + (desired - head) * safe_new
						var cam_old: Vector3 = head + (desired - head) * safe_old
						cam_new.y = maxf(cam_new.y, float(island._ground_at(cam_new.x, cam_new.z)) + 0.35)
						cam_old.y = maxf(cam_old.y, float(island._ground_at(cam_old.x, cam_old.z)) + 0.35)
						total += 1
						var hit_in := _in_stone(stones, cam_new)
						var hit_beh := _segment_hits_stone(stones, cam_new, head)
						var hit_beh_old := _segment_hits_stone(stones, cam_old, head)
						if not hit_in.is_empty():
							in_new += 1
						if not hit_beh.is_empty():
							behind_new += 1
							behind_by_pitch[pitch] = int(behind_by_pitch.get(pitch, 0)) + 1
							var d_base := Vector2(px - OBS.x, pz - OBS.y).length()
							var clear_st := true
							for s2 in stones:
								if Vector2(px - float(s2.x), pz - float(s2.z)).length() < float(s2.r) + 0.16 + 0.33:
									clear_st = false
							if d_base > 2.95 and d_base < 11.0 and clear_st:
								behind_reach += 1
								if cam_new.y < float(island._ground_at(cam_new.x, cam_new.z)) + 1.0:
									behind_reach_low += 1
							if first_behind.size() < 4:
								first_behind.append({"px": px, "pz": pz, "py": py, "pitch": pitch, "yaw": yaw, "occ": hit_beh})
							if samples_behind.size() < 10:
								samples_behind.append("stand=(%.2f,%.2f) d_base=%.2f pitch=%.2f yaw=%.1f occ=%s cam=(%.2f,%.2f,%.2f) cam_above_ground=%.2f safe_new=%.3f safe_old=%.3f" % [
									px, pz, d_base, pitch, rad_to_deg(yaw), hit_beh, cam_new.x, cam_new.y, cam_new.z,
									cam_new.y - float(island._ground_at(cam_new.x, cam_new.z)), safe_new, safe_old])
						if not hit_beh_old.is_empty():
							behind_old += 1
	print("QA737 camscan state=%s total=%d cam_inside_stone=%d stone_between_cam_head=%d behind_reachable=%d behind_reachable_low_camera=%d old_rule_stone_between=%d" % [
		state, total, in_new, behind_new, behind_reach, behind_reach_low, behind_old])
	var bk: Array = []
	for p3 in behind_by_pitch:
		bk.append("pitch=%.2f:%d" % [float(p3), int(behind_by_pitch[p3])])
	bk.sort()
	print("QA737 camscan behind_by_pitch %s" % " ".join(PackedStringArray(bk)))
	for line2: String in samples_behind:
		print("QA737 camscan sample_behind %s" % line2)
	_check(in_new == 0, "737 %s camera centre never sits inside a moon stone (%d/%d)" % [state, in_new, total])
	_check(behind_new == 0, "737 %s no sampled direction puts a moon stone between camera and child (%d/%d)" % [state, behind_new, total])
	# Live confirmation through the real camera update for the first behind samples
	# (and in the after tree, for the audited bad stand).
	for sm2: Dictionary in first_behind:
		await _live_behind(island, stones, float(sm2.px), float(sm2.pz), float(sm2.yaw), float(sm2.pitch), "sweep")
	await _live_behind(island, stones, 11.63, 17.88, deg_to_rad(30.0), 0.0, "bad_stand")


func _live_behind(island, stones: Array, px: float, pz: float, yaw: float, pitch: float, label: String) -> void:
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
	print("QA737 livecam state=%s label=%s stand=(%.2f,%.2f) yaw=%.0f pitch=%.2f child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) cam_to_head=%.2f cam_in_stone=%s stone_between=%s blocked=%s safe=%.3f" % [
		state, label, px, pz, rad_to_deg(yaw), pitch,
		explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
		cp.x, cp.y, cp.z, cp.distance_to(hp), inside, between, str(explorer.camera_blocked), float(explorer._cam_safe)])
	_check(inside.is_empty() and between.is_empty(), "737 %s live camera %s has no stone inside or between camera and child" % [state, label])
	explorer.third_person = true
	explorer.look_pitch = 0.0
	explorer.rotation.y = 0.0


func _camera737(island) -> void:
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
		_play()
		explorer.third_person = true
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(px, _gy(island, px, pz) + 0.08, pz)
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
		var chit := _ray(cpos, cpos + fwd * 30.0, 3)
		var chit_name := "none"
		var chit_dist := -1.0
		if not chit.is_empty():
			chit_name = _chain(chit.collider as Node)
			chit_dist = cpos.distance_to(chit.position as Vector3)
		var between := _segment_hits_stone(stones, cpos, head)
		var inside := _in_stone(stones, cpos)
		print("QA737 chase state=%s label=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) cam_to_head=%.2f cam_to_target=%.2f cam_angle=%.1f cam_safe=%.3f blocked=%s cam_in_stone=%s stone_between=%s centre_ray=%s@%.2f" % [
			state, String(sp[0]), hpos.x, hpos.y, hpos.z, cpos.x, cpos.y, cpos.z,
			cpos.distance_to(head), Vector2(cpos.x - tpos.x, cpos.z - tpos.z).length(), deg,
			float(explorer._cam_safe), str(explorer.camera_blocked), inside, between, chit_name, chit_dist])
		_check(inside.is_empty() and between.is_empty(), "737 %s chase %s has no stone inside or between camera and child" % [state, String(sp[0])])
		if String(sp[0]) == "lane_north" or String(sp[0]) == "arc150":
			_check(cpos.distance_to(head) >= 4.0 and float(explorer._cam_safe) >= 0.99 and not explorer.camera_blocked,
				"737 %s chase %s keeps the full open boom (%.2f m, safe %.3f)" % [state, String(sp[0]), cpos.distance_to(head), float(explorer._cam_safe)])
	# Eye camera: the first-person eye sphere against Moon0 (centre 8.63, 17.88,
	# body stone radius 0.40). Direct resolve at 0.68 m from the axis; live eye.
	var moon0 := Vector2(8.63, 17.88)
	var ex := moon0.x
	var ez := moon0.y - 0.68
	_play()
	explorer.third_person = false
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(ex, _gy(island, ex, ez) + 0.08, ez)
	explorer.camera.position = Vector3(0, 1.42, 0)
	await _frames(1)
	for k in 4:
		explorer._resolve_camera_collision(0.016, 1.42)
	var push_direct: Vector3 = explorer.camera.global_position - (explorer.global_position + Vector3(0, 1.42, 0))
	print("QA737 eye_direct state=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) push_len=%.3f dist_to_stone_axis=%.2f" % [
		state, explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
		explorer.camera.global_position.x, explorer.camera.global_position.y, explorer.camera.global_position.z,
		push_direct.length(), Vector2(explorer.camera.global_position.x - moon0.x, explorer.camera.global_position.z - moon0.y).length()])
	await _seconds(0.4)
	explorer.global_position = Vector3(ex, _gy(island, ex, ez) + 0.08, ez)
	explorer.velocity = Vector3.ZERO
	explorer.camera.position = Vector3(0, 1.42, 0)
	await _frames(2)
	var hpos2: Vector3 = explorer.global_position
	var eye_base := hpos2 + Vector3(0, 1.42, 0)
	var cam2: Camera3D = explorer.camera
	var push_live: Vector3 = cam2.global_position - eye_base
	print("QA737 eye_live state=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) push_len=%.3f dist_to_stone_axis=%.2f" % [
		state, hpos2.x, hpos2.y, hpos2.z, cam2.global_position.x, cam2.global_position.y, cam2.global_position.z,
		push_live.length(), Vector2(cam2.global_position.x - moon0.x, cam2.global_position.z - moon0.y).length()])
	explorer.third_person = true
	explorer.camera.position = Vector3.ZERO
	explorer.camera_push = Vector3.ZERO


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


func _capture_still(vtag: String, hour: String) -> void:
	if still_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	game.hud.visible = false
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var name_text := "737-%s-%s-%s.png" % [state, vtag, str(LABEL_HOUR.get(hour, hour))]
	img.save_png(still_dir.path_join(name_text))
	print("QA737 still saved %s" % name_text)


func _stills737(island) -> void:
	var geo := _moon_geo(island)
	for spec: Dictionary in STILLS:
		var vtag: String = str(spec.tag)
		var sx: float = float(spec.sx)
		var sz: float = float(spec.sz)
		var look := Vector3.ZERO
		var scripted: bool = spec.has("yaw_deg")
		if spec.has("point"):
			match String(spec.point):
				"moon_bottom": look = _moon_local(geo, Vector3(0, -float(geo["face_local"]), 0))
				"moon_top": look = _moon_local(geo, Vector3(0, float(geo["face_local"]), 0))
				_: look = (geo["centre"] as Vector3)
		for hour: String in HOURS_SHOW:
			game.island.hour.apply_hour(hour, false)
			if String(spec.view) == "first":
				await _place_fp(island, sx, sz, look)
			else:
				await _place_third(island, sx, sz, look, float(spec.get("yaw_deg", 0.0)), float(spec.get("pitch", 0.0)), scripted)
			await _capture_still(vtag, hour)
	game.island.hour.apply_hour("low-tide", false)
