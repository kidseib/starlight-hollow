extends "res://tools/qa/qa_base.gd"

## Piece 735 probe: Lantern Hollow read fixes.
## 1: court orb lift (GlowSeat/GlowStem under each Glow0..5) geometry and cost.
## 2: inside-box moon aim facing test (16 approaches still fire, away/side do not).
## 3: chase and eye camera near the six MoonSolid stones.
## 4: first-person _inside_zap_target() cost per call in Hollow and Meadow.
## stills: day and noon court path, player-height approach, moon-stone camera approach.
## Env: STARLIGHT_QA_735_MODE = fixes | aim | camera | query | stills | all
##      STARLIGHT_QA_735_STATE = before | after
## Args: <still_dir>.

const DRESS := "HollowDress727"
const OBS := Vector2(10.0, 23.0)
const HOURS_SHOW := ["low-tide", "green-noon"]
const LABEL_HOUR := {"low-tide": "day", "green-noon": "noon"}
const STILLS := [
	{"tag": "court-path", "sx": 0.8, "sz": 14.6, "lx": 5.59, "lz": 13.39, "ly": 0.80, "view": "first"},
	{"tag": "court-approach", "sx": 4.1, "sz": 15.5, "lx": 5.59, "lz": 13.39, "ly": 0.80, "view": "first"},
	{"tag": "moonstone-approach", "sx": 10.0, "sz": 26.4, "lx": 10.0, "lz": 24.08, "abs_y": 1.65, "view": "third"},
]
const AIM_SPOTS := [
	["arc150", 10.0 + cos(deg_to_rad(150.0)) * 3.0, 23.0 + sin(deg_to_rad(150.0)) * 3.0],
	["arc170", 10.0 + cos(deg_to_rad(170.0)) * 3.0, 23.0 + sin(deg_to_rad(170.0)) * 3.0],
	["arc190", 10.0 + cos(deg_to_rad(190.0)) * 3.0, 23.0 + sin(deg_to_rad(190.0)) * 3.0],
	["arc210", 10.0 + cos(deg_to_rad(210.0)) * 3.0, 23.0 + sin(deg_to_rad(210.0)) * 3.0],
	["arc230", 10.0 + cos(deg_to_rad(230.0)) * 3.0, 23.0 + sin(deg_to_rad(230.0)) * 3.0],
	["lane_north", 10.0, 26.4],
	["far_outside", 2.0, 25.5],
]

var still_dir := ""
var tag := "run"
var state := "before"
var mode := "all"
var island_root: Node = null
var last_narrated: Array = []
var _hw_walked := false


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_735_TAG")
	if tag.is_empty():
		tag = "run"
	state = OS.get_environment("STARLIGHT_QA_735_STATE")
	if state.is_empty():
		state = "before"
	mode = OS.get_environment("STARLIGHT_QA_735_MODE")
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
	_check(island != null and island.id == "hollow", "735 loaded Lantern Hollow (%s)" % str(island.id if island != null else "none"))
	print("QA735 window tag=%s state=%s mode=%s image=%dx%d display=%s version=%s merge=%s" % [
		tag, state, mode, root.get_texture().get_width(), root.get_texture().get_height(),
		DisplayServer.get_name(), str(ProjectSettings.get_setting("application/config/version", "?")),
		"off" if OS.get_environment("STARLIGHT_QA_NO_MERGE") == "1" else "on"])
	island_root = island
	last_narrated = []
	if island.has_signal("narrated") and not island.narrated.is_connected(_on_narrated):
		island.narrated.connect(_on_narrated)
	if mode == "fixes" or mode == "all":
		_fixes735(island)
	if mode == "aim" or mode == "all":
		await _aim735(island)
	if mode == "camera" or mode == "all":
		await _camera735(island)
	if mode == "query" or mode == "all":
		await _query735(island)
	if mode == "stills" or mode == "all":
		await _stills735(island)
	_check(true, "735 probe mode %s finished" % mode)
	_complete()


func _on_narrated(lines: Array) -> void:
	last_narrated = lines.duplicate()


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
	var s := String(n.name)
	var up := n.get_parent()
	var hops := 0
	while up != null and hops < 4 and up != island_root:
		s += "<" + String(up.name)
		up = up.get_parent()
		hops += 1
	return s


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


func _fixes735(island) -> void:
	var grp: Node = island.find_child(DRESS, true, false)
	var pieces := {}
	for node in grp.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		pieces[String(mi.name)] = mi
	var bodies_in_dress: int = grp.find_children("*", "StaticBody3D", true, false).size()
	var lights_in_dress: int = grp.find_children("*", "Light3D", true, false).size()
	var shadow_on := 0
	var mats := {}
	for n2 in pieces.values():
		var m2 := n2 as MeshInstance3D
		if m2.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			shadow_on += 1
		for s in m2.mesh.get_surface_count():
			var mm: Material = m2.get_active_material(s)
			if mm != null:
				mats[mm.get_instance_id()] = true
	print("QA735 fixes_begin state=%s pieces=%d dress_bodies=%d dress_lights=%d dress_shadow_on=%d dress_material_instances=%d" % [
		state, pieces.size(), bodies_in_dress, lights_in_dress, shadow_on, mats.size()])
	_check(bodies_in_dress == 0 and lights_in_dress == 0 and shadow_on == 0,
		"735 the Hollow dress stays meshes only: 0 bodies, 0 lights, 0 shadow casters")
	var seat_count := 0
	var stem_count := 0
	for i in 6:
		var on := "Glow%d" % i
		var sn := "GlowSeat%d" % i
		var tn := "GlowStem%d" % i
		var has_orb := pieces.has(on)
		var has_seat := pieces.has(sn)
		var has_stem := pieces.has(tn)
		if has_seat:
			seat_count += 1
		if has_stem:
			stem_count += 1
		if not has_orb:
			_check(false, "735 court orb %s exists" % on)
			continue
		var orb := pieces[on] as MeshInstance3D
		var ob := _box_of(orb)
		var olo: Vector3 = ob[0]
		var ohi: Vector3 = ob[1]
		var oc := Vector2((olo.x + ohi.x) * 0.5, (olo.z + ohi.z) * 0.5)
		var gy := _gy(island, oc.x, oc.y)
		var line := "QA735 court state=%s orb=%s centre=(%.2f,%.2f) orb_bottom=%+.3f orb_top=%+.3f mat=%s" % [
			state, on, oc.x, oc.y, olo.y - gy, ohi.y - gy, _mat_hex(orb)]
		if has_seat:
			var seat := pieces[sn] as MeshInstance3D
			var sb := _box_of(seat)
			var slo: Vector3 = sb[0]
			var shi: Vector3 = sb[1]
			line += " seat_bottom=%+.3f seat_top=%+.3f seat_shadow=%d seat_mat=%s" % [
				slo.y - gy, shi.y - gy,
				0 if seat.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF else 1, _mat_hex(seat)]
			_check(absf((slo.y - gy) - 0.140) <= 0.004, "735 %s seat sits on the kerb top (%.3f)" % [sn, slo.y - gy])
		else:
			line += " seat=absent"
		if has_stem:
			var stem := pieces[tn] as MeshInstance3D
			var tb := _box_of(stem)
			var tlo: Vector3 = tb[0]
			var thi: Vector3 = tb[1]
			line += " stem_bottom=%+.3f stem_top=%+.3f stem_shadow=%d stem_mat=%s" % [
				tlo.y - gy, thi.y - gy,
				0 if stem.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF else 1, _mat_hex(stem)]
			_check(absf((thi.y - gy) - (olo.y - gy)) <= 0.03 and thi.y >= olo.y - 0.001,
				"735 %s meets the orb bottom with no gap (stem top %.3f, orb bottom %.3f)" % [tn, thi.y - gy, olo.y - gy])
			_check(tlo.y - gy > 0.10, "735 %s starts above foot level (%.3f above ground)" % [tn, tlo.y - gy])
		else:
			line += " stem=absent"
		print(line)
		_check(absf((olo.y - gy) - 0.680) <= 0.004, "735 %s still sits at the 731 lift (bottom %.3f above ground)" % [on, olo.y - gy])
	_check(seat_count == 6 and stem_count == 6, "735 all six court orbs have a seat and a stem (seats=%d stems=%d state=%s)" % [seat_count, stem_count, state])


func _in_box(target: ZapTarget, point: Vector3) -> bool:
	for ch in target.get_children():
		var cs := ch as CollisionShape3D
		if cs == null or cs.shape is not BoxShape3D:
			continue
		var half: Vector3 = (cs.shape as BoxShape3D).size * 0.5
		var local: Vector3 = cs.global_transform.affine_inverse() * point
		return absf(local.x) <= half.x and absf(local.y) <= half.y and absf(local.z) <= half.z
	return false


func _walk_segment(island, sx: float, sz: float, tx: float, tz: float, stop_radius: float, max_frames: int) -> Vector3:
	_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, _gy(island, sx, sz) + 0.08, sz)
	_aim_at(Vector3(tx, _gy(island, tx, tz) + 1.1, tz))
	await _seconds(0.35)
	_play()
	var frames := 0
	_key(KEY_W, true)
	while frames < max_frames:
		await physics_frame
		frames += 1
		if not explorer.active:
			_play()
		var p: Vector3 = explorer.global_position
		if Vector2(p.x - tx, p.z - tz).length() <= stop_radius:
			break
	_key(KEY_W, false)
	await _seconds(0.2)
	_play()
	print("QA735 aimwalk state=%s frames=%d end=(%.2f,%.2f,%.2f)" % [state, frames, explorer.global_position.x, explorer.global_position.y, explorer.global_position.z])
	return explorer.global_position


func _moon_line(island) -> bool:
	var wl: Array = island.get("wonder_line")
	return not wl.is_empty() and last_narrated.size() > 0 and str(last_narrated[0]) == str(wl[0])


func _aim_probe(island, tpos: Vector3, label: String) -> void:
	_play()
	_aim_shot_at(tpos)
	await _frames(12)
	explorer.camera.make_current()
	await _frames(15)
	_play()
	var cam: Camera3D = explorer.camera
	var aim: RayCast3D = explorer.aim
	var cpos: Vector3 = cam.global_position
	var hpos: Vector3 = explorer.global_position
	var target: Node = island.get("landmark_target")
	var head := hpos + Vector3(0, 1.45, 0)
	var eye := cpos if not explorer.third_person else head
	var inside := false
	if target is ZapTarget:
		inside = _in_box(target as ZapTarget, eye)
	var hit_name := "none"
	if aim.is_colliding():
		hit_name = _chain(aim.get_collider() as Node)
	var cur_name := "none"
	if explorer.current_target != null:
		cur_name = _chain(explorer.current_target as Node)
	var reach_name := "none"
	var rt: ZapTarget = explorer._zap_target_in_reach()
	if rt != null:
		reach_name = _chain(rt as Node)
	var fwd: Vector3 = -cam.global_basis.z
	var cam_hit := _ray(cpos, cpos + fwd * 30.0, 3)
	var cam_hit_name := "none"
	var cam_hit_dist := -1.0
	if not cam_hit.is_empty():
		cam_hit_name = _chain(cam_hit.collider as Node)
		cam_hit_dist = cpos.distance_to(cam_hit.position as Vector3)
	var deg := rad_to_deg(acos(clampf(fwd.normalized().dot((tpos - cpos).normalized()), -1.0, 1.0)))
	if island.get("wonder_cooldown") != null:
		island.set("wonder_cooldown", 0.0)
	last_narrated = []
	explorer.pending_zap = true
	await _frames(5)
	var cooldown: bool = float(island.get("wonder_cooldown")) > 0.0
	explorer.pending_zap = false
	var line_txt := "none"
	if last_narrated.size() > 0:
		line_txt = str(last_narrated[0]).substr(0, 24).replace(" ", "_")
	var moon_fired := cooldown and _moon_line(island)
	print("QA735 aim label=%s view=%s state=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) eye_inside_box=%s dist_flat=%.2f cam_angle=%.1f cam_centre=%s cam_dist=%.2f aim_hit=%s current=%s reach=%s fired=%s line=%s blocked=%s" % [
		label, "third" if explorer.third_person else "first", state, hpos.x, hpos.y, hpos.z,
		cpos.x, cpos.y, cpos.z, str(inside), Vector2(hpos.x - tpos.x, hpos.z - tpos.z).length(), deg,
		cam_hit_name, cam_hit_dist, hit_name, cur_name, reach_name, str(moon_fired), line_txt, str(explorer.aim_blocked)])
	_check(moon_fired, "735 aim %s %s %s fires" % [state, label, "third" if explorer.third_person else "first"])


func _aim_away(island, tpos: Vector3, label: String, turn: float, expect_fire: bool) -> void:
	_play()
	var cam: Camera3D = explorer.camera
	var hpos: Vector3 = explorer.global_position
	var to := tpos - (hpos + Vector3(0, 1.45, 0))
	if is_zero_approx(turn) and explorer.third_person:
		# Aimed control, third person: use the game's own shot solve.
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
	var cpos: Vector3 = cam.global_position
	var head := hpos + Vector3(0, 1.45, 0)
	var eye := cpos if not explorer.third_person else head
	var target: Node = island.get("landmark_target")
	var inside := false
	if target is ZapTarget:
		inside = _in_box(target as ZapTarget, eye)
	var fwd: Vector3 = -cam.global_basis.z
	var cam_hit := _ray(cpos, cpos + fwd * 30.0, 3)
	var cam_hit_name := "none"
	if not cam_hit.is_empty():
		cam_hit_name = _chain(cam_hit.collider as Node)
	var deg := rad_to_deg(acos(clampf(fwd.normalized().dot((tpos - cpos).normalized()), -1.0, 1.0)))
	if island.get("wonder_cooldown") != null:
		island.set("wonder_cooldown", 0.0)
	last_narrated = []
	explorer.pending_zap = true
	await _frames(5)
	var cooldown: bool = float(island.get("wonder_cooldown")) > 0.0
	explorer.pending_zap = false
	var cur_name := "none"
	if explorer.current_target != null:
		cur_name = _chain(explorer.current_target as Node)
	var line_txt := "none"
	if last_narrated.size() > 0:
		line_txt = str(last_narrated[0]).substr(0, 24).replace(" ", "_")
	var moon_fired := cooldown and _moon_line(island)
	print("QA735 away label=%s view=%s state=%s turn=%.0f child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) eye_inside_box=%s cam_angle=%.1f cam_centre=%s current=%s fired=%s line=%s" % [
		label, "third" if explorer.third_person else "first", state, rad_to_deg(turn), hpos.x, hpos.y, hpos.z,
		cpos.x, cpos.y, cpos.z, str(inside), deg, cam_hit_name, cur_name, str(moon_fired), line_txt])
	if expect_fire:
		_check(moon_fired, "735 aim %s %s %s fires (control)" % [state, label, "third" if explorer.third_person else "first"])
	else:
		_check(not moon_fired, "735 aim %s %s %s does not fire moon (facing test)" % [state, label, "third" if explorer.third_person else "first"])


func _aim735(island) -> void:
	var target: Node = island.get("landmark_target")
	var tpos := Vector3(10.0, 1.65, 24.08)
	last_narrated = []
	if target is ZapTarget:
		tpos = (target as ZapTarget).global_position
	var opt_in := []
	for z: Node in island.find_children("*", "ZapTarget", true, false):
		if z.get("inside_reachable") == true:
			opt_in.append(String(z.name))
	print("QA735 aim_begin state=%s target=(%.2f,%.2f,%.2f) inside_reachable_opt_in=%d" % [
		state, tpos.x, tpos.y, tpos.z, opt_in.size()])
	if not _hw_walked:
		_hw_walked = true
		var stand := await _walk_segment(island, 2.0, 25.5, 7.03, 22.79, 0.42, 480)
		explorer.third_person = true
		await _aim_probe(island, tpos, "walked_stand")
		explorer.third_person = false
		explorer.global_position = stand
		await _seconds(0.3)
		_play()
		await _aim_probe(island, tpos, "walked_stand_fp")
		explorer.third_person = true
	# The 16 approaches of the 731 aim list, third and first person.
	for sp: Array in AIM_SPOTS:
		var px: float = float(sp[1])
		var pz: float = float(sp[2])
		explorer.third_person = true
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(px, _gy(island, px, pz) + 0.08, pz)
		await _seconds(0.3)
		_play()
		await _aim_probe(island, tpos, str(sp[0]))
		explorer.third_person = false
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(px, _gy(island, px, pz) + 0.08, pz)
		await _seconds(0.3)
		_play()
		await _aim_probe(island, tpos, str(sp[0]) + "_fp")
		explorer.third_person = true
	# New 735 cases: inside the box, camera turned away (180 deg) or sideways
	# (90 deg) must not fire; the aimed control at the same stand must fire.
	for case: Array in [["arc170", 7.05, 23.52], ["arc190", 7.05, 22.48], ["lane_north", 10.0, 26.4]]:
		var px2: float = float(case[1])
		var pz2: float = float(case[2])
		for view in ["third", "first"]:
			explorer.third_person = view == "third"
			explorer.velocity = Vector3.ZERO
			explorer.global_position = Vector3(px2, _gy(island, px2, pz2) + 0.08, pz2)
			await _seconds(0.3)
			_play()
			await _aim_away(island, tpos, str(case[0]), PI, false)
			if view == "first":
				# First person: the eye ray starts inside the box, so 90 deg is
				# also an empty-ray away case. Third person 90 deg can put the
				# reticle ray on the target box (the normal aimed path), so it
				# is not an away case there.
				await _aim_away(island, tpos, str(case[0]), PI * 0.5, false)
			await _aim_away(island, tpos, str(case[0]), 0.0, true)
		explorer.third_person = true


func _place_shot(island, sx: float, sz: float, look: Vector3) -> void:
	_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, float(island._ground_at(sx, sz)) + 0.10, sz)
	explorer.third_person = true
	_aim_shot_at(look)
	await _seconds(0.6)
	explorer.camera.make_current()
	await _frames(10)
	game.hud.visible = false


func _place_shot_fp(island, sx: float, sz: float, look: Vector3) -> void:
	_play()
	if explorer.third_person:
		explorer.toggle_view()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, float(island._ground_at(sx, sz)) + 0.10, sz)
	await _frames(3)
	_aim_at(look)
	await _seconds(0.6)
	explorer.camera.rotation.x = explorer.look_pitch
	explorer.camera.make_current()
	await _frames(10)
	game.hud.visible = false


func _camera735(island) -> void:
	var target: Node = island.get("landmark_target")
	var tpos := Vector3(10.0, 1.65, 24.08)
	if target is ZapTarget:
		tpos = (target as ZapTarget).global_position
	var stands := [
		["lane_north", 10.0, 26.4],
		["arc150", 7.40, 24.50],
		["south_of_Moon3", 14.59, 24.2],
		["south_of_Moon0", 8.63, 16.4],
	]
	for sp: Array in stands:
		var px: float = float(sp[1])
		var pz: float = float(sp[2])
		_play()
		explorer.third_person = true
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(px, _gy(island, px, pz) + 0.08, pz)
		# Face away from the stone the boom would cross at the two stone spots.
		if String(sp[0]) == "south_of_Moon3" or String(sp[0]) == "south_of_Moon0":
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
		print("QA735 chase state=%s label=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) cam_to_head=%.2f cam_to_target=%.2f cam_angle=%.1f blocked=%s cam_safe=%.3f cam_dist_attr=%.2f" % [
			state, String(sp[0]), hpos.x, hpos.y, hpos.z, cpos.x, cpos.y, cpos.z,
			cpos.distance_to(head), Vector2(cpos.x - tpos.x, cpos.z - tpos.z).length(), deg,
			str(explorer.camera_blocked), float(explorer._cam_safe), float(explorer.camera_distance)])
	# Eye camera: the first-person eye sphere against Moon0 (centre 8.63, 17.88,
	# body radius 0.56). Place the eye 0.19 m inside the stone surface and read
	# the camera push after the real eye resolve.
	var moon0 := Vector2(8.63, 17.88)
	var ex := moon0.x
	var ez := moon0.y - 0.68
	_play()
	explorer.third_person = false
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(ex, _gy(island, ex, ez) + 0.08, ez)
	explorer.camera.position = Vector3(0, 1.42, 0)
	await _frames(1)
	var hpos2: Vector3 = explorer.global_position
	var eye_base := hpos2 + Vector3(0, 1.42, 0)
	var cam2: Camera3D = explorer.camera
	var push_live: Vector3 = cam2.global_position - eye_base
	print("QA735 eye_live state=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) push_len=%.3f dist_to_stone_axis=%.2f" % [
		state, hpos2.x, hpos2.y, hpos2.z, cam2.global_position.x, cam2.global_position.y, cam2.global_position.z,
		push_live.length(), Vector2(cam2.global_position.x - moon0.x, cam2.global_position.z - moon0.y).length()])
	await _seconds(0.4)
	explorer.global_position = Vector3(ex, _gy(island, ex, ez) + 0.08, ez)
	explorer.velocity = Vector3.ZERO
	explorer.camera.position = Vector3(0, 1.42, 0)
	for k in 4:
		explorer._resolve_camera_collision(0.016, 1.42)
	var push_direct: Vector3 = explorer.camera.global_position - (explorer.global_position + Vector3(0, 1.42, 0))
	print("QA735 eye_direct state=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) push_len=%.3f dist_to_stone_axis=%.2f" % [
		state, explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
		explorer.camera.global_position.x, explorer.camera.global_position.y, explorer.camera.global_position.z,
		push_direct.length(), Vector2(explorer.camera.global_position.x - moon0.x, explorer.camera.global_position.z - moon0.y).length()])
	explorer.third_person = true
	explorer.camera.position = Vector3.ZERO
	explorer.camera_push = Vector3.ZERO


func _query735(island) -> void:
	# First person, no target under the reticle, in Hollow (court path) and in
	# Meadow (hub): the exact cost of one _inside_zap_target() call.
	var spots := [["hollow_path", 0.0, 18.0], ["hollow_court", 0.0, 15.5]]
	for sp: Array in spots:
		var px: float = float(sp[1])
		var pz: float = float(sp[2])
		_play()
		if explorer.third_person:
			explorer.toggle_view()
		explorer.global_position = Vector3(px, _gy(island, px, pz) + 0.08, pz)
		explorer.rotation.y = 0.0
		explorer.look_pitch = 0.0
		await _seconds(0.3)
		_play()
		var n := 2000
		var t0 := Time.get_ticks_usec()
		var ret := 0
		for i in n:
			if explorer._inside_zap_target() != null:
				ret += 1
		var dt := Time.get_ticks_usec() - t0
		print("QA735 query state=%s zone=%s label=%s calls=%d total_us=%d avg_us=%.2f per_frame_ms_at_60hz=%.4f hits=%d current_target=%s" % [
			state, String(island.id), String(sp[0]), n, dt, float(dt) / float(n), float(dt) / float(n) / 1000.0, ret,
			"none" if explorer.current_target == null else _chain(explorer.current_target as Node)])
	explorer.third_person = true
	# Same call in Meadow.
	_play()
	game._load_island("meadow")
	var until := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == "meadow" and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	_play()
	if explorer.third_person:
		explorer.toggle_view()
	explorer.global_position = Vector3(0.0, _gy(game.island, 0.0, 14.0) + 0.08, 14.0)
	explorer.rotation.y = 0.0
	explorer.look_pitch = 0.0
	await _seconds(0.4)
	_play()
	var n2 := 2000
	var t1 := Time.get_ticks_usec()
	var ret2 := 0
	for i in n2:
		if explorer._inside_zap_target() != null:
			ret2 += 1
	var dt2 := Time.get_ticks_usec() - t1
	print("QA735 query state=%s zone=meadow label=meadow_hub calls=%d total_us=%d avg_us=%.2f per_frame_ms_at_60hz=%.4f hits=%d current_target=%s" % [
		state, n2, dt2, float(dt2) / float(n2), float(dt2) / float(n2) / 1000.0, ret2,
		"none" if explorer.current_target == null else _chain(explorer.current_target as Node)])
	explorer.third_person = true


func _capture_still(vtag: String, hour: String) -> void:
	if still_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	game.hud.visible = false
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var name_text := "735-%s-%s-%s.png" % [state, vtag, str(LABEL_HOUR.get(hour, hour))]
	img.save_png(still_dir.path_join(name_text))
	print("QA735 still saved %s" % name_text)


func _stills735(island) -> void:
	for spec: Dictionary in STILLS:
		var vtag: String = str(spec.tag)
		var sx: float = float(spec.sx)
		var sz: float = float(spec.sz)
		var lx: float = float(spec.lx)
		var lz: float = float(spec.lz)
		var look_y := 0.0
		if spec.has("abs_y"):
			look_y = float(spec.abs_y)
		else:
			look_y = _gy(island, lx, lz) + float(spec.ly)
		for hour: String in HOURS_SHOW:
			game.island.hour.apply_hour(hour, false)
			if String(spec.view) == "first":
				await _place_shot_fp(island, sx, sz, Vector3(lx, look_y, lz))
			else:
				await _place_shot(island, sx, sz, Vector3(lx, look_y, lz))
			await _capture_still(vtag, hour)
	game.island.hour.apply_hour("low-tide", false)
