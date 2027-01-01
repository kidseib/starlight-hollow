extends "qa_base.gd"

## Piece 740 audit probe. Runs on the sealed 11.129 EXE (--main-pack) and on a
## clean source tree (--path) with the same file. Own probe, not 739's.
## Measures: packed flag and version; Hollow pins (bodies, occluders, lights,
## shadow casters, moon solids, dress batches); 735 court orb seats and stems;
## 737 moon stone shapes vs visible mesh, moon face metadata vs visible orbs,
## first-person inside-box moon shot at lane_north; chase camera at the bad
## stand and at lane_north; five view draw-call and triangle counts (windowed).
## Env: STARLIGHT_QA_740_MODE (pack), arg: still/out dir (unused).

const DRESS := "HollowDress727"
const OBS := Vector2(10.0, 23.0)
const VIEWS := [
	["hollow-arrival", 0.0, 32.5, 0.0, 1.4, 20.0],
	["hollow-mid", 0.0, 18.0, 6.0, 1.2, 23.0],
	["hollow-observatory", 5.4, 26.2, 10.0, 1.2, 23.0],
	["hollow-wishing", 0.0, 15.5, 0.0, 0.9, 8.7],
	["hollow-path", -2.2, 26.5, -2.8, 0.8, 13.0],
]

var state := "pack"
var mode := "pack"
var island_root: Node = null
var all_lines: Array = []


func _scenario() -> void:
	state = OS.get_environment("STARLIGHT_QA_740_STATE")
	if state.is_empty():
		state = "pack"
	mode = OS.get_environment("STARLIGHT_QA_740_MODE")
	if mode.is_empty():
		mode = "pack"
	var packed := FileAccess.file_exists("res://project.binary") and not FileAccess.file_exists("res://project.godot")
	var vs: String = str(ProjectSettings.get_setting("application/config/version", "?"))
	print("QA740 window state=%s mode=%s packed=%s project_binary=%s project_godot=%s template=%s version_setting=%s engine=%s display=%s image=%dx%d" % [
		state, mode, str(packed), str(FileAccess.file_exists("res://project.binary")),
		str(FileAccess.file_exists("res://project.godot")), str(OS.has_feature("template")), vs,
		str(Engine.get_version_info().get("string", "?")), DisplayServer.get_name(),
		root.get_texture().get_width(), root.get_texture().get_height()])
	_check(vs == "godot-alpha.11.129", "740 version setting is godot-alpha.11.129 (%s)" % vs)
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
	_check(island != null and island.id == "hollow", "740 loaded Lantern Hollow (%s)" % str(island.id if island != null else "none"))
	island_root = island
	all_lines = []
	if island.has_signal("narrated") and not island.narrated.is_connected(_on_narrated):
		island.narrated.connect(_on_narrated)
	await _pack740(island)
	_check(true, "740 probe mode %s finished" % mode)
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
	print("QA740 stats tag=%s state=%s nodes=%d surfaces=%d instances=%d tris=%d materials=%d material_keys=%d frame_draws=%.1f frame_prims=%.1f" % [
		vtag, state, nodes, surfaces, instances, tris, active.size(), keys.size(), frame_draws, frame_prims])
	return {"nodes": nodes, "surfaces": surfaces, "instances": instances, "tris": tris,
		"materials": active.size(), "keys": keys.size(), "frame_draws": frame_draws, "frame_prims": frame_prims}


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


func _ray_sphere_d(from: Vector3, dir: Vector3, centre: Vector3, radius: float) -> float:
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


func _vis_what(from: Vector3, dir: Vector3, geo: Dictionary) -> String:
	var d := dir.normalized()
	var best := -1.0
	var what := "none"
	var fd := _ray_sphere_d(from, d, geo["centre"], float(geo["r"]) + 0.05)
	if fd >= 0.0:
		best = fd
		what = "moon"
	var orbs: Array = geo["orbs"]
	for i in orbs.size():
		var o: Dictionary = orbs[i]
		var od := _ray_sphere_d(from, d, o["pos"], float(o["r"]) + 0.05)
		if od >= 0.0 and (best < 0.0 or od < best):
			best = od
			what = "ring_orb%d" % i
	if best < 0.0:
		return "none@-1.00"
	return "%s@%.2f" % [what, best]


func _in_box(target: Node, point: Vector3) -> bool:
	for ch in target.get_children():
		var cs := ch as CollisionShape3D
		if cs == null or cs.shape is not BoxShape3D:
			continue
		var half: Vector3 = (cs.shape as BoxShape3D).size * 0.5
		var local: Vector3 = cs.global_transform.affine_inverse() * point
		return absf(local.x) <= half.x and absf(local.y) <= half.y and absf(local.z) <= half.z
	return false


func _do_shot(island) -> Dictionary:
	if island.get("wonder_cooldown") != null:
		island.set("wonder_cooldown", 0.0)
	all_lines = []
	explorer.pending_zap = true
	await _frames(5)
	var wl: Array = island.get("wonder_line")
	var cd := 0.0
	if island.get("wonder_cooldown") != null:
		cd = float(island.get("wonder_cooldown"))
	var moon_line: bool = wl.size() > 0 and all_lines.has(str(wl[0]))
	explorer.pending_zap = false
	return {"fired": cd > 0.0 and moon_line, "moon_line": moon_line, "cooldown": cd,
		"lines": "|".join(PackedStringArray(all_lines))}


func _place(island, px: float, pz: float, third: bool) -> void:
	_play()
	explorer.third_person = third
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(px, _gy(island, px, pz) + 0.08, pz)
	await _seconds(0.25)
	_play()


func _stones(island) -> Array:
	var out: Array = []
	var grp: Node = island.find_child(DRESS, true, false)
	if grp == null:
		return out
	for i in 6:
		var mi := island.find_child("Moon%d" % i, true, false) as MeshInstance3D
		var fn := island.find_child("MoonFoot%d" % i, true, false) as MeshInstance3D
		if mi == null or not (mi.mesh is CylinderMesh):
			continue
		var cyl := mi.mesh as CylinderMesh
		var fr: float = cyl.top_radius + 0.14
		var fy0: float = mi.global_position.y + cyl.height * 0.5 - 0.06
		var fy1: float = fy0 + 0.24
		if fn != null and fn.mesh is CylinderMesh:
			var fcyl := fn.mesh as CylinderMesh
			fr = fcyl.top_radius
			fy0 = fn.global_position.y - fcyl.height * 0.5
			fy1 = fn.global_position.y + fcyl.height * 0.5
		out.append({"name": "Moon%d" % i, "x": mi.global_position.x, "z": mi.global_position.z,
			"y0": mi.global_position.y - cyl.height * 0.5, "y1": mi.global_position.y + cyl.height * 0.5,
			"r": cyl.top_radius, "fr": fr, "fy0": fy0, "fy1": fy1})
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
	if ab.length_squared() < 1.0e-9:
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


func _pack740(island) -> void:
	# --- pins, dress, 735 seats/stems, 737 stone shapes -------------------------
	var grp: Node = island.find_child(DRESS, true, false)
	var d_draws := 0
	var d_names: Array = []
	if grp != null:
		for child in grp.get_children():
			if child is MeshInstance3D and (child as MeshInstance3D).is_visible_in_tree():
				d_draws += 1
				d_names.append(String(child.name))
	var d_bodies := 0
	var d_lights := 0
	var d_shadow := 0
	if grp != null:
		d_bodies = grp.find_children("*", "StaticBody3D", true, false).size()
		d_lights = grp.find_children("*", "Light3D", true, false).size()
		for node: Node in grp.find_children("*", "GeometryInstance3D", true, false):
			var gg := node as GeometryInstance3D
			if gg.is_visible_in_tree() and gg.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				d_shadow += 1
	var bodies_all: int = island.find_children("*", "StaticBody3D", true, false).size()
	var occ := 0
	for node2: Node in island.find_children("*", "StaticBody3D", true, false):
		if node2.has_meta("camera_occluder"):
			occ += 1
	var lights: int = island.find_children("*", "Light3D", true, false).size()
	var shadow_casters := 0
	var caster_kinds := {}
	for node3: Node in island.find_children("*", "GeometryInstance3D", true, false):
		var g := node3 as GeometryInstance3D
		if g.is_visible_in_tree() and g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			shadow_casters += 1
			var k := g.get_class()
			caster_kinds[k] = int(caster_kinds.get(k, 0)) + 1
	var moon_bodies := 0
	for node4: Node in island.find_children("*", "StaticBody3D", true, false):
		if String(node4.name).begins_with("MoonSolid"):
			moon_bodies += 1
	var ck: Array[String] = []
	for k2 in caster_kinds:
		ck.append("%s=%d" % [str(k2), int(caster_kinds[k2])])
	print("QA740 pins state=%s display=%s bodies_all=%d camera_occ=%d lights=%d shadow_casters=%d casters=%s moon_solids=%d dress_batches=%d dress_list=[%s] dress_bodies=%d dress_lights=%d dress_shadow=%d" % [
		state, DisplayServer.get_name(), bodies_all, occ, lights, shadow_casters, ",".join(ck), moon_bodies,
		d_draws, " ".join(d_names), d_bodies, d_lights, d_shadow])
	if DisplayServer.get_name() != "headless":
		_check(bodies_all == 198 and occ == 122 and lights == 9 and moon_bodies == 6 and d_draws == 3,
			"740 pins: bodies 198, occluders 122, lights 9, moon solids 6, dress batches 3 (shadow casters counted %d at this frame)" % shadow_casters)
	else:
		_check(moon_bodies == 6 and d_draws == 3, "740 pins headless: moon solids 6, dress batches 3 (caster count differs headless)")
	# 735: seats and stems under the six court orbs.
	var seats := 0
	var stems := 0
	var seats_vis := 0
	var stems_vis := 0
	var geo_ok := 0
	var geo_txt: Array[String] = []
	for i in 6:
		var seat := island.find_child("GlowSeat%d" % i, true, false) as MeshInstance3D
		var stem := island.find_child("GlowStem%d" % i, true, false) as MeshInstance3D
		var orb := island.find_child("Glow%d" % i, true, false) as MeshInstance3D
		if seat != null:
			seats += 1
			if seat.is_visible_in_tree():
				seats_vis += 1
		if stem != null:
			stems += 1
			if stem.is_visible_in_tree():
				stems_vis += 1
		if seat != null and stem != null and orb != null:
			var sb: Array = _box_of(seat)
			var tb: Array = _box_of(stem)
			var ob: Array = _box_of(orb)
			var seat_bot: float = (sb[0] as Vector3).y - _gy(island, seat.global_position.x, seat.global_position.z)
			var stem_bot: float = (tb[0] as Vector3).y - _gy(island, stem.global_position.x, stem.global_position.z)
			var orb_bot: float = (ob[0] as Vector3).y - _gy(island, orb.global_position.x, orb.global_position.z)
			geo_txt.append("%d:seat=%.3f/%.3f stem=%.3f/%.3f orb=%.3f/%.3f shadow=%d/%d" % [
				i, seat_bot, (sb[1] as Vector3).y - _gy(island, seat.global_position.x, seat.global_position.z),
				stem_bot, (tb[1] as Vector3).y - _gy(island, stem.global_position.x, stem.global_position.z),
				orb_bot, (ob[1] as Vector3).y - _gy(island, orb.global_position.x, orb.global_position.z),
				seat.cast_shadow, stem.cast_shadow])
			if absf(seat_bot - 0.140) < 0.02 and absf(stem_bot - 0.185) < 0.02 and absf(orb_bot - 0.680) < 0.02 \
					and seat.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
					and stem.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				geo_ok += 1
	print("QA740 seats state=%s seats=%d stems=%d visible_nodes=%d/%d geo_ok=%d [%s]" % [state, seats, stems, seats_vis, stems_vis, geo_ok, " | ".join(geo_txt)])
	_check(seats == 6 and stems == 6 and geo_ok == 6,
		"740 735 court seats/stems: GlowSeat0..5 x%d, GlowStem0..5 x%d, heights on the kerb/into the orb x%d" % [seats, stems, geo_ok])
	# 737: stone shapes equal the visible meshes; foot ring exact.
	var shapes_txt: Array[String] = []
	var stones_ok := 0
	var grp_count: int = island.get_tree().get_nodes_in_group("camera_ignored_solids").size()
	for i in 6:
		var body := island.find_child("MoonSolid%d" % i, true, false) as StaticBody3D
		var mi := island.find_child("Moon%d" % i, true, false) as MeshInstance3D
		var fi := island.find_child("MoonFoot%d" % i, true, false) as MeshInstance3D
		var n := 0
		var stone_ok := false
		var foot_ok := false
		if body != null:
			for ch in body.get_children():
				var cs := ch as CollisionShape3D
				if cs == null or not (cs.shape is CylinderShape3D):
					continue
				n += 1
				var cyl := cs.shape as CylinderShape3D
				if String(cs.name) == "StoneShape" and mi != null and mi.mesh is CylinderMesh:
					var mc := mi.mesh as CylinderMesh
					var top: float = mi.global_position.y + mc.height * 0.5
					var cs_top: float = cs.global_position.y + cyl.height * 0.5
					stone_ok = absf(cyl.radius - mc.top_radius) < 0.002 and absf(cyl.height - mc.height) < 0.002 and absf(cs_top - top) < 0.002
				if String(cs.name) == "FootShape" and fi != null and fi.mesh is CylinderMesh:
					var fc := fi.mesh as CylinderMesh
					var ftop: float = fi.global_position.y + fc.height * 0.5
					var cs_top2: float = cs.global_position.y + cyl.height * 0.5
					foot_ok = absf(cyl.radius - fc.top_radius) < 0.002 and absf(cyl.height - fc.height) < 0.002 and absf(cs_top2 - ftop) < 0.002
		var layer_ok: bool = body != null and body.collision_layer == 1 and body.collision_mask == 0 and body.is_in_group("camera_ignored_solids")
		shapes_txt.append("%d:%d/%s/%s/%s" % [i, n, str(stone_ok), str(foot_ok), str(layer_ok)])
		if body != null and n == 2 and stone_ok and foot_ok and layer_ok:
			stones_ok += 1
	print("QA740 stones state=%s ok=%d group=%d [%s]" % [state, stones_ok, grp_count, " ".join(shapes_txt)])
	_check(stones_ok == 6 and grp_count == 6, "740 737 stone shapes: 6 MoonSolid bodies, 2 exact shapes each, in camera_ignored_solids")
	var geo := _moon_geo(island)
	var lm: Node3D = geo["lm"] as Node3D
	var meta_txt := "none"
	var meta_ok := false
	if lm.has_meta("wonder_face_centre") and lm.has_meta("wonder_face_radius") and lm.has_meta("wonder_face_orbs"):
		var mc: Vector3 = (geo["xf"] as Transform3D) * (lm.get_meta("wonder_face_centre") as Vector3)
		var mr: float = float(lm.get_meta("wonder_face_radius")) * float(geo["scale"])
		var orbs: Array = lm.get_meta("wonder_face_orbs") as Array
		meta_txt = "centre=(%.3f,%.3f,%.3f) r=%.3f orbs=%d" % [mc.x, mc.y, mc.z, mr, orbs.size()]
		meta_ok = mc.distance_to(geo["centre"]) < 0.002 and absf(mr - float(geo["r"])) < 0.002 and orbs.size() == 7
	print("QA740 meta state=%s %s" % [state, meta_txt])
	_check(meta_ok, "740 737 moon face metadata: centre and radius 1.26 match, 7 ring orbs")
	# Explorer rule functions carried in the code.
	var has_vis: bool = explorer.has_method("_inside_visible_distance")
	var has_stone: bool = explorer.has_method("chase_camera_stone_fraction")
	print("QA740 methods state=%s inside_visible_distance=%s chase_camera_stone_fraction=%s" % [state, str(has_vis), str(has_stone)])
	_check(has_vis and has_stone, "740 737 explorer rule functions are present in the code")
	var rule_txt := "n/a"
	if has_vis:
		var centre: Vector3 = geo["centre"]
		var orb4: Vector3 = (geo["orbs"][4] as Dictionary)["pos"]
		# Same four unit probes as the 738 audit's edge mode.
		var eye_m: Vector3 = centre + Vector3(0.10, 0, 0)
		var eye_o: Vector3 = orb4 + Vector3(0.10, 0, 0)
		var v_in: float = float(explorer.call("_inside_visible_distance", geo["target"], eye_m, (centre - eye_m).normalized()))
		var v_in_orb: float = float(explorer.call("_inside_visible_distance", geo["target"], eye_o, (orb4 - eye_o).normalized()))
		var v_out: float = float(explorer.call("_inside_visible_distance", geo["target"], centre + Vector3(0, 0, 2.0), Vector3(0, 0, -1)))
		var v_far: float = float(explorer.call("_inside_visible_distance", geo["target"], centre + Vector3(3.0, 0, 0), Vector3(-1, 0, 0)))
		rule_txt = "inside_moon=%.3f inside_orb4=%.3f outside2.00=%.3f outside3.00=%.3f" % [v_in, v_in_orb, v_out, v_far]
		_check(v_in < 0.0 and v_in_orb < 0.0 and absf(v_out - 0.249) < 0.01 and absf(v_far - 1.249) < 0.01,
			"740 737 inside-visible rule: eye inside the orb gives no hit, 2.00 m outside reads 0.249, 3.00 m reads 1.249 (%s)" % rule_txt)
	print("QA740 rule state=%s %s" % [state, rule_txt])
	# --- 737 first-person moon shot from inside the box at lane_north ----------
	var target: ZapTarget = geo["target"] as ZapTarget
	await _place(island, 10.0, 26.4, false)
	_play()
	explorer.velocity = Vector3.ZERO
	var eye: Vector3 = explorer.global_position + Vector3(0, 1.42, 0)
	var look := _moon_pt(geo, Vector3(0, -1.26, 0))
	var d := look - eye
	explorer.rotation.y = atan2(-d.x, -d.z)
	explorer.look_pitch = atan2(d.y, Vector2(d.x, d.z).length())
	explorer.camera.rotation.x = explorer.look_pitch
	explorer.camera.rotation.y = 0.0
	await _frames(14)
	_play()
	explorer.camera.make_current()
	await _frames(4)
	var fwd: Vector3 = -explorer.camera.global_basis.z
	var cpos: Vector3 = explorer.camera.global_position
	var inb: bool = _in_box(target, cpos)
	var vis := _vis_what(cpos, fwd, geo)
	var shot := await _do_shot(island)
	print("QA740 shot state=%s stand=lane_north view=first eye=(%.2f,%.2f,%.2f) eye_in_box=%s vis=%s fired=%s cooldown=%.2f lines=[%s]" % [
		state, cpos.x, cpos.y, cpos.z, str(inb), vis, str(shot["fired"]), float(shot["cooldown"]), String(shot["lines"])])
	_check(inb and String(vis).begins_with("moon@") and bool(shot["fired"]),
		"740 737 first-person lane_north moon_bottom shot fires from inside the box (vis %s)" % vis)
	# --- 737 chase camera at the bad stand and at lane_north -------------------
	var stones := _stones(island)
	_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(11.63, _gy(island, 11.63, 17.88) + 0.08, 17.88)
	explorer.rotation.y = deg_to_rad(30.0)
	explorer.look_pitch = 0.0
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
	var dist_bad := cp.distance_to(hp)
	print("QA740 cam state=%s label=bad_stand stand=(11.63,17.88) yaw=30 pitch=0.00 cam=(%.2f,%.2f,%.2f) cam_to_head=%.2f cam_in_stone=%s stone_between=%s" % [
		state, cp.x, cp.y, cp.z, dist_bad, inside, between])
	_check(dist_bad < 1.2 and inside == "" and between == "", "740 737 bad-stand camera stops on the near side of Moon1 (%.2f m, clear)" % dist_bad)
	# lane_north third person aimed at the moon centre: full boom, target under the centre ray.
	await _place(island, 10.0, 26.4, true)
	_play()
	explorer.velocity = Vector3.ZERO
	var eye2: Vector3 = explorer.global_position + Vector3(0, 1.42, 0)
	var d2: Vector3 = (geo["centre"] as Vector3) - eye2
	explorer.rotation.y = atan2(-d2.x, -d2.z)
	explorer.look_pitch = atan2(d2.y, Vector2(d2.x, d2.z).length())
	explorer._chase_started = false
	await _seconds(0.7)
	explorer.camera.make_current()
	await _frames(18)
	_play()
	var cp2: Vector3 = explorer.camera.global_position
	var hp2: Vector3 = explorer.global_position + Vector3(0, 1.45, 0)
	var q := PhysicsRayQueryParameters3D.create(cp2, _moon_pt(geo, Vector3(0, 0, 0)) + Vector3(0, 0.19, 0))
	q.collision_mask = 2
	var hit: Dictionary = (game.get_world_3d() as World3D).direct_space_state.intersect_ray(q)
	var hit_name := "none"
	var hit_d := -1.0
	if not hit.is_empty():
		var col: Node = hit.get("collider") as Node
		hit_name = String(col.name) if col != null else "?"
		hit_d = cp2.distance_to(hit["position"] as Vector3)
	print("QA740 cam state=%s label=lane_north stand=(10.00,26.40) cam=(%.2f,%.2f,%.2f) cam_to_head=%.2f centre_ray=%s@%.2f" % [
		state, cp2.x, cp2.y, cp2.z, cp2.distance_to(hp2), hit_name, hit_d])
	_check(cp2.distance_to(hp2) > 4.0 and hit_name == String(target.name), "740 lane_north camera at full boom and centre ray hits the moon target (%s at %.2f m)" % [hit_name, hit_d])
	# --- draw calls and triangles per view (windowed only) ---------------------
	if DisplayServer.get_name() == "headless":
		print("QA740 stats skipped headless")
		return
	for view: Array in VIEWS:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		var lx: float = float(view[3])
		var lz: float = float(view[5])
		var look_y: float = float(island._ground_at(lx, lz)) + float(view[4])
		game.island.hour.apply_hour("low-tide", false)
		_play()
		explorer.third_person = true
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(sx, float(island._ground_at(sx, sz)) + 0.10, sz)
		await _seconds(0.2)
		var look3 := Vector3(lx, look_y, lz)
		var eye3: Vector3 = explorer.global_position + Vector3(0, 1.42, 0)
		var d3: Vector3 = look3 - eye3
		explorer.rotation.y = atan2(-d3.x, -d3.z)
		explorer.look_pitch = atan2(d3.y, Vector2(d3.x, d3.z).length())
		explorer._chase_started = false
		await _seconds(0.6)
		explorer.camera.make_current()
		await _frames(10)
		game.hud.visible = false
		await _mesh_stats(island, vtag + "-dress-on")
		if grp != null:
			grp.visible = false
			await _frames(6)
			await _mesh_stats(island, vtag + "-dress-off")
			grp.visible = true
			await _frames(4)
	# Shadow casters again after the views (particles may finish or appear).
	var sc2 := 0
	var kinds2 := {}
	for node5: Node in island.find_children("*", "GeometryInstance3D", true, false):
		var g2 := node5 as GeometryInstance3D
		if g2.is_visible_in_tree() and g2.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			sc2 += 1
			kinds2[g2.get_class()] = int(kinds2.get(g2.get_class(), 0)) + 1
	var ck2: Array[String] = []
	for k3 in kinds2:
		ck2.append("%s=%d" % [str(k3), int(kinds2[k3])])
	print("QA740 pins_end state=%s shadow_casters=%d casters=%s" % [state, sc2, ",".join(ck2)])
