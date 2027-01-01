extends "res://tools/qa/qa_base.gd"

## Piece 732 audit probe (independent of the 731 probe): measures Lantern Hollow
## structure, counts, injected walks and the moon aim on a given tree.
## Env:
##   STARLIGHT_QA_732_MODE  : geo | world | walks | aim | all (default all)
##   STARLIGHT_QA_732_STATE : label only (before | after)
## Run with STARLIGHT_QA_NO_MERGE=1 for geo/walks, merge on for world.

const DRESS := "HollowDress727"
const SOLIDS := "HollowMoonSolids731"
const OBS := Vector2(10.0, 23.0)
const HOURGLASS := Vector2(5.80, 22.50)
const VIEWS := [
	["hollow-arrival", 0.0, 32.5, 0.0, 1.4, 20.0],
	["hollow-mid", 0.0, 18.0, 6.0, 1.2, 23.0],
	["hollow-observatory", 5.4, 26.2, 10.0, 1.2, 23.0],
	["hollow-wishing", 0.0, 15.5, 0.0, 0.9, 8.7],
	["hollow-path", -2.2, 26.5, -2.8, 0.8, 13.0],
]

var mode := "all"
var state := "after"
var island_root: Node = null
var last_lines: Array = []


func _scenario() -> void:
	mode = OS.get_environment("STARLIGHT_QA_732_MODE")
	if mode.is_empty():
		mode = "all"
	state = OS.get_environment("STARLIGHT_QA_732_STATE")
	if state.is_empty():
		state = "after"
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
	_check(island != null and island.id == "hollow", "732 loaded Lantern Hollow")
	print("QA732 window state=%s mode=%s display=%s version=%s merge=%s" % [
		state, mode, DisplayServer.get_name(), str(ProjectSettings.get_setting("application/config/version", "?")),
		"off" if OS.get_environment("STARLIGHT_QA_NO_MERGE") == "1" else "on"])
	island_root = island
	if island.has_signal("narrated") and not island.narrated.is_connected(_on_line):
		island.narrated.connect(_on_line)
	if mode == "geo" or mode == "all":
		_geo(island)
	if mode == "world" or mode == "all":
		await _world(island)
	if mode == "walks" or mode == "all":
		await _walks(island)
	if mode == "aim" or mode == "all":
		await _aim(island)
	_check(true, "732 probe mode %s finished" % mode)
	_complete()


func _on_line(lines: Array) -> void:
	last_lines = lines.duplicate()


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


func _pieces(island) -> Array:
	var grp: Node = island.find_child(DRESS, true, false)
	var out: Array = []
	if grp == null:
		return out
	for n: Node in grp.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var b := _box_of(mi)
		out.append({"name": String(mi.name), "lo": b[0], "hi": b[1], "mi": mi})
	return out


func _geo(island) -> void:
	var dress: Node = island.find_child(DRESS, true, false)
	var solids: Node = island.find_child(SOLIDS, true, false)
	var pieces := _pieces(island)
	var moon_bodies: Array = []
	for n: Node in island.find_children("*", "StaticBody3D", true, false):
		if String(n.name).begins_with("MoonSolid"):
			moon_bodies.append(n)
	var dress_bodies: int = 0 if dress == null else dress.find_children("*", "StaticBody3D", true, false).size()
	var solids_in_dress := false
	if dress != null and solids != null:
		solids_in_dress = dress == solids or dress.is_ancestor_of(solids)
	print("QA732 geo_begin state=%s dress=%s dress_parent=%s solids=%s solids_parent=%s solids_inside_dress=%s pieces=%d moon_bodies=%d dress_bodies=%d solids_bodies=%d" % [
		state, str(dress != null), (String(dress.get_parent().name) if dress != null else "-"),
		str(solids != null), (String(solids.get_parent().name) if solids != null else "-"),
		str(solids_in_dress), pieces.size(), moon_bodies.size(), dress_bodies,
		(solids.find_children("*", "StaticBody3D", true, false).size() if solids != null else 0)])
	# Only the moon target opts into inside_reachable.
	var opt_in: Array[String] = []
	var zap_total := 0
	for z: Node in island.find_children("*", "ZapTarget", true, false):
		zap_total += 1
		if z.get("inside_reachable") == true:
			opt_in.append(String(z.name))
	print("QA732 geo_targets state=%s zap_targets=%d inside_reachable_true=%d names=[%s]" % [
		state, zap_total, opt_in.size(), " ".join(opt_in)])
	# Dress light and material counts.
	var lights := 0 if dress == null else dress.find_children("*", "Light3D", true, false).size()
	var mats := {}
	var shadow_on := 0
	for p: Dictionary in pieces:
		var mi := p.mi as MeshInstance3D
		if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			shadow_on += 1
		for s in mi.mesh.get_surface_count():
			var m: Material = mi.get_active_material(s)
			if m != null:
				mats[m.get_instance_id()] = true
	print("QA732 geo_dress state=%s pieces=%d shadow_on=%d lights=%d material_instances=%d" % [
		state, pieces.size(), shadow_on, lights, mats.size()])
	for p: Dictionary in pieces:
		var nm := String(p.name)
		if not (nm.begins_with("Moon") or nm.begins_with("Flag") or nm.begins_with("Glow")):
			continue
		var lo: Vector3 = p.lo
		var hi: Vector3 = p.hi
		var c := Vector2((lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5)
		var gy := _gy(island, c.x, c.y)
		var mi := p.mi as MeshInstance3D
		var mat := "-"
		if mi.mesh.get_surface_count() > 0:
			var mm: Material = mi.get_active_material(0)
			if mm is StandardMaterial3D:
				mat = "#" + (mm as StandardMaterial3D).albedo_color.to_html(false)
		print("QA732 piece state=%s name=%s centre=(%.2f,%.2f) size=(%.3f,%.3f,%.3f) bottom_gap=%+.3f top_above=%+.3f shadow=%d mat=%s" % [
			state, nm, c.x, c.y, hi.x - lo.x, hi.y - lo.y, hi.z - lo.z, lo.y - gy, hi.y - gy,
			0 if mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF else 1, mat])
	for body: Node in moon_bodies:
		var b := body as Node3D
		var cs: CollisionShape3D = null
		for ch in b.get_children():
			if ch is CollisionShape3D:
				cs = ch as CollisionShape3D
		var rad := -1.0
		var hh := -1.0
		var stype := "none"
		if cs != null and cs.shape != null:
			stype = cs.shape.get_class()
			if cs.shape is CylinderShape3D:
				rad = (cs.shape as CylinderShape3D).radius
				hh = (cs.shape as CylinderShape3D).height
		var gyb := _gy(island, b.global_position.x, b.global_position.z)
		var bot := b.global_position.y - hh * 0.5
		print("QA732 solid state=%s name=%s pos=(%.2f,%.2f,%.2f) shape=%s radius=%.2f height=%.2f bottom_gap=%+.3f top_gap=%+.3f layer=%d mask=%d occluder=%s shapes=%d" % [
			state, String(b.name), b.global_position.x, b.global_position.y, b.global_position.z, stype,
			rad, hh, bot - gyb, (b.global_position.y + hh * 0.5) - gyb, (body as StaticBody3D).collision_layer,
			(body as StaticBody3D).collision_mask, str(body.has_meta("camera_occluder")),
			body.find_children("*", "CollisionShape3D", true, false).size()])
	for p: Dictionary in pieces:
		var nm := String(p.name)
		if not nm.begins_with("Moon") or nm.begins_with("MoonFoot") or nm.begins_with("GlowMoon"):
			continue
		var lo: Vector3 = p.lo
		var hi: Vector3 = p.hi
		var c3 := (lo + hi) * 0.5
		var out_dir := Vector2(c3.x - OBS.x, c3.z - OBS.y).normalized()
		var mi := p.mi as MeshInstance3D
		var stone_r := -1.0
		if mi.mesh is CylinderMesh:
			stone_r = (mi.mesh as CylinderMesh).top_radius
		var gy := _gy(island, c3.x, c3.z)
		for hgt in [0.12, 1.0]:
			var eye := Vector3(c3.x + out_dir.x * 2.5, gy + float(hgt), c3.z + out_dir.y * 2.5)
			var axis := Vector3(c3.x, gy + float(hgt), c3.z)
			var hit := _ray(eye, axis, 1)
			var hit_txt := "none"
			var edge := -1.0
			if not hit.is_empty():
				hit_txt = _chain(hit.collider as Node)
				edge = 2.5 - eye.distance_to(hit.position as Vector3)
			print("QA732 moonray state=%s name=%s height=%.2f stone_r=%.2f hit=%s edge=%.2f" % [
				state, nm, float(hgt), stone_r, hit_txt, edge])
	for p: Dictionary in pieces:
		var nm := String(p.name)
		if not nm.begins_with("Flag"):
			continue
		var mi2 := p.mi as MeshInstance3D
		var xf: Transform3D = mi2.global_transform
		var hi2: Vector3 = p.hi
		var top := hi2.y
		var tmin := 999.0
		var tmax := -999.0
		var above := 0
		for ix in 7:
			for iz in 5:
				var lx := -0.75 + 1.5 * float(ix) / 6.0
				var lz := -0.45 + 0.9 * float(iz) / 4.0
				var w: Vector3 = xf * Vector3(lx, 0.0, lz)
				var rel := _gy(island, w.x, w.z) - top
				tmin = minf(tmin, rel)
				tmax = maxf(tmax, rel)
				if rel < 0.0:
					above += 1
		var lo2: Vector3 = p.lo
		var c2 := Vector2((lo2.x + hi2.x) * 0.5, (lo2.z + hi2.z) * 0.5)
		var rot := mi2.rotation.y
		var v := HOURGLASS - c2
		var local := Vector2(v.x * cos(rot) - v.y * sin(rot), v.x * sin(rot) + v.y * cos(rot))
		var clamped := Vector2(clampf(local.x, -0.75, 0.75), clampf(local.y, -0.45, 0.45))
		print("QA732 flag state=%s name=%s centre=(%.2f,%.2f) top=%.3f terrain_minus_top=[%+.3f..%+.3f] above_points=%d/35 hourglass_centre=%.3f nearest_rotated_edge=%.3f" % [
			state, nm, c2.x, c2.y, top, tmin, tmax, above, c2.distance_to(HOURGLASS), (local - clamped).length()])


func _place(island, sx: float, sz: float, look: Vector3) -> void:
	_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, float(island._ground_at(sx, sz)) + 0.10, sz)
	explorer.third_person = true
	_aim_shot_at(look)
	await _seconds(0.6)
	explorer.camera.make_current()
	await _frames(10)
	game.hud.visible = false


func _mkey(material: Material) -> String:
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


func _stats(island, vtag: String) -> Dictionary:
	var nodes := 0
	var surfaces := 0
	var instances := 0
	var tris := 0
	var active := {}
	var keys := {}
	var stack: Array = [island]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch in cur.get_children():
			stack.append(ch)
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
			surfaces += mm.mesh.get_surface_count()
			tris += (mm.mesh.get_faces().size() / 3) * n
			for s in mm.mesh.get_surface_count():
				var mat: Material = item.material_override
				if mat == null:
					mat = mm.mesh.surface_get_material(s)
				if mat != null:
					active[mat.get_instance_id()] = true
					keys[_mkey(mat)] = true
			continue
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			if not mi.is_visible_in_tree() or mi.mesh == null:
				continue
			nodes += 1
			instances += 1
			surfaces += mi.mesh.get_surface_count()
			tris += mi.mesh.get_faces().size() / 3
			for s in mi.mesh.get_surface_count():
				var mat2: Material = mi.get_active_material(s)
				if mat2 != null:
					active[mat2.get_instance_id()] = true
					keys[_mkey(mat2)] = true
	var draws := 0.0
	var prims := 0.0
	for i in 6:
		await RenderingServer.frame_post_draw
		draws += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prims += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	draws /= 6.0
	prims /= 6.0
	print("QA732 view state=%s view=%s nodes=%d surfaces=%d instances=%d tris=%d materials=%d keys=%d draws=%.1f prims=%.1f" % [
		state, vtag, nodes, surfaces, instances, tris, active.size(), keys.size(), draws, prims])
	return {"nodes": nodes, "surfaces": surfaces, "instances": instances, "tris": tris,
		"materials": active.size(), "keys": keys.size(), "draws": draws, "prims": prims}


func _world(island) -> void:
	var dress: Node = island.find_child(DRESS, true, false)
	var solids: Node = island.find_child(SOLIDS, true, false)
	var batches: Array[String] = []
	if dress != null:
		for ch in dress.get_children():
			if ch is MeshInstance3D:
				batches.append(String(ch.name))
	var bodies_all: int = island.find_children("*", "StaticBody3D", true, false).size()
	var shapes_all: int = island.find_children("*", "CollisionShape3D", true, false).size()
	var occ := 0
	for n: Node in island.find_children("*", "StaticBody3D", true, false):
		if n.has_meta("camera_occluder"):
			occ += 1
	var lights: int = island.find_children("*", "Light3D", true, false).size()
	var shadow := 0
	var kinds := {}
	for n2: Node in island.find_children("*", "GeometryInstance3D", true, false):
		var g := n2 as GeometryInstance3D
		if g.is_visible_in_tree() and g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			shadow += 1
			var k := g.get_class()
			kinds[k] = int(kinds.get(k, 0)) + 1
	var kt: Array[String] = []
	for k2 in kinds:
		kt.append("%s=%d" % [str(k2), int(kinds[k2])])
	var d_bodies: int = 0 if dress == null else dress.find_children("*", "StaticBody3D", true, false).size()
	var d_lights: int = 0 if dress == null else dress.find_children("*", "Light3D", true, false).size()
	var d_shadow := 0
	if dress != null:
		for n3: Node in dress.find_children("*", "GeometryInstance3D", true, false):
			var gg := n3 as GeometryInstance3D
			if gg.is_visible_in_tree() and gg.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				d_shadow += 1
	var s_bodies: int = 0 if solids == null else solids.find_children("*", "StaticBody3D", true, false).size()
	print("QA732 world state=%s display=%s bodies=%d shapes=%d occ=%d lights=%d shadow=%d casters=[%s] moon_solids=%d dress_batches=%d dress_bodies=%d dress_lights=%d dress_shadow=%d" % [
		state, DisplayServer.get_name(), bodies_all, shapes_all, occ, lights, shadow, ",".join(kt), s_bodies,
		batches.size(), d_bodies, d_lights, d_shadow])
	print("QA732 world_batches state=%s names=[%s]" % [state, " ".join(batches)])
	for view: Array in VIEWS:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		var lx: float = float(view[3])
		var lz: float = float(view[5])
		var look_y: float = float(island._ground_at(lx, lz)) + float(view[4])
		game.island.hour.apply_hour("low-tide", false)
		await _place(island, sx, sz, Vector3(lx, look_y, lz))
		await _stats(island, vtag + "-on")
		if dress != null:
			dress.visible = false
			await _frames(6)
			await _stats(island, vtag + "-off")
			dress.visible = true
			await _frames(4)


func _walk(island, label: String, sx: float, sz: float, tx: float, tz: float, stop: float, maxf: int, pieces: Array, watch: Array, stone := "") -> void:
	_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, _gy(island, sx, sz) + 0.08, sz)
	_aim_at(Vector3(tx, _gy(island, tx, tz) + 1.1, tz))
	await _seconds(0.35)
	_play()
	var start: Vector3 = explorer.global_position
	var frames := 0
	var reached := false
	var stall := 0
	var max_stall := 0
	var prev := Vector2(start.x, start.z)
	var min_clear := 99.0
	var holes := 0
	var below := 0
	var rec := {}
	for wn: String in watch:
		rec[wn] = {"over": 0, "inside": 0, "min_h": 99.0, "min_foot": 99.0}
	var stone_r := -1.0
	var stone_c := Vector2.ZERO
	for p: Dictionary in pieces:
		if String(p.name) == stone:
			var mi := p.mi as MeshInstance3D
			if mi.mesh is CylinderMesh:
				stone_r = (mi.mesh as CylinderMesh).top_radius
			var lo0: Vector3 = p.lo
			var hi0: Vector3 = p.hi
			stone_c = Vector2((lo0.x + hi0.x) * 0.5, (lo0.z + hi0.z) * 0.5)
	var min_axis := 99.0
	_key(KEY_W, true)
	while frames < maxf:
		await physics_frame
		frames += 1
		if not explorer.active:
			_play()
		var p3: Vector3 = explorer.global_position
		var gy := _gy(island, p3.x, p3.z)
		if not is_finite(gy) or gy == INF:
			holes += 1
			gy = p3.y
		var clear := p3.y - gy
		min_clear = minf(min_clear, clear)
		if clear < -0.45:
			below += 1
		var cur := Vector2(p3.x, p3.z)
		if not stone.is_empty():
			min_axis = minf(min_axis, cur.distance_to(stone_c))
		for p: Dictionary in pieces:
			var nm := String(p.name)
			if not rec.has(nm):
				continue
			var lo: Vector3 = p.lo
			var hi: Vector3 = p.hi
			var ddx := maxf(maxf(lo.x - p3.x, p3.x - hi.x), 0.0)
			var ddz := maxf(maxf(lo.z - p3.z, p3.z - hi.z), 0.0)
			var hd := Vector2(ddx, ddz).length()
			var r: Dictionary = rec[nm]
			r["min_h"] = minf(float(r["min_h"]), hd)
			if hd <= 0.0:
				r["over"] = int(r["over"]) + 1
				r["min_foot"] = minf(float(r["min_foot"]), p3.y - hi.y)
				if p3.y < hi.y:
					r["inside"] = int(r["inside"]) + 1
		if cur.distance_to(Vector2(tx, tz)) <= stop:
			reached = true
			break
		if cur.distance_to(prev) < 0.002 and cur.distance_to(Vector2(tx, tz)) > stop + 0.3 and frames > 10:
			stall += 1
			max_stall = maxi(max_stall, stall)
		else:
			stall = 0
		prev = cur
	_key(KEY_W, false)
	await _seconds(0.2)
	_play()
	var endp: Vector3 = explorer.global_position
	var inside_total := 0
	var touched: Array[String] = []
	for wn: String in watch:
		var r2: Dictionary = rec[wn]
		inside_total += int(r2["inside"])
		if int(r2["over"]) > 0:
			touched.append("%s(over=%d,inside=%d,min_h=%.2f,min_foot=%+.3f)" % [
				wn, int(r2["over"]), int(r2["inside"]), float(r2["min_h"]), float(r2["min_foot"])])
	var stone_txt := ""
	if not stone.is_empty():
		stone_txt = " stone_r=%.2f min_axis=%.2f stone_clear=%+.2f cap_clear=%+.2f" % [
			stone_r, min_axis, min_axis - stone_r, min_axis - stone_r - 0.33]
	print("QA732 walk state=%s label=%s frames=%d end=(%.2f,%.2f,%.2f) walked=%.2f remain=%.2f reached=%s max_stall=%d min_clear=%.2f holes=%d below=%d inside_foot_frames=%d touched=[%s]%s" % [
		state, label, frames, endp.x, endp.y, endp.z,
		Vector2(endp.x - start.x, endp.z - start.z).length(),
		Vector2(endp.x - tx, endp.z - tz).length(), str(reached), max_stall, min_clear, holes, below,
		inside_total, " ".join(touched), stone_txt])


func _walks(island) -> void:
	var pieces := _pieces(island)
	var watch: Array = []
	var moons: Array[String] = []
	for p: Dictionary in pieces:
		var nm := String(p.name)
		if nm.begins_with("Moon") or nm.begins_with("Flag"):
			watch.append(nm)
		if nm.begins_with("Moon") and not nm.begins_with("MoonFoot") and not nm.begins_with("GlowMoon"):
			moons.append(nm)
	print("QA732 walks_begin state=%s pieces=%d watch=%d moons=%d" % [state, pieces.size(), watch.size(), moons.size()])
	for nm2: String in moons:
		var pr: Dictionary = {}
		for p2: Dictionary in pieces:
			if String(p2.name) == nm2:
				pr = p2
		if pr.is_empty():
			continue
		var lo: Vector3 = pr.lo
		var hi: Vector3 = pr.hi
		var c := Vector2((lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5)
		var out_dir := (c - OBS).normalized()
		var s0 := c + out_dir * 2.0
		var t0 := c - out_dir * 2.0
		await _walk(island, "through_%s" % nm2, s0.x, s0.y, t0.x, t0.y, 0.35, 320, pieces, watch, nm2)
	await _walk(island, "flag_centres_line", 0.25, 25.0, 6.98, 23.65, 0.3, 300, pieces, watch)
	await _walk(island, "flag_line_to_apron", 0.2, 27.2, 6.9, 23.1, 0.3, 480, pieces, watch)
	await _walk(island, "lane_to_first_flag", -1.5, 27.5, 1.7, 24.7, 0.25, 480, pieces, watch)
	await _walk(island, "obs_approach_probe", 2.0, 25.5, 7.03, 22.79, 0.42, 480, pieces, watch)
	await _walk(island, "arrival_lane_to_bell", 0.0, 31.2, 0.0, 19.62, 0.62, 480, pieces, watch)
	await _walk(island, "lane_north_to_obs", 10.0, 29.5, 10.0, 25.7, 0.3, 480, pieces, watch)
	await _walk(island, "northwest_diag_to_obs", 6.0, 28.5, 9.0, 24.5, 0.3, 480, pieces, watch)
	await _walk(island, "northeast_diag_to_obs", 13.8, 28.2, 11.0, 24.8, 0.3, 480, pieces, watch)
	await _walk(island, "wish_court_from_path", 0.0, 16.0, 0.0, 10.79, 0.59, 480, pieces, watch)
	await _walk(island, "wish_court_from_east", 11.0, 9.0, 2.0, 9.0, 0.3, 480, pieces, watch)


func _in_box(target: ZapTarget, point: Vector3) -> bool:
	for ch in target.get_children():
		var cs := ch as CollisionShape3D
		if cs == null or cs.shape is not BoxShape3D:
			continue
		var half: Vector3 = (cs.shape as BoxShape3D).size * 0.5
		var local: Vector3 = cs.global_transform.affine_inverse() * point
		return absf(local.x) <= half.x and absf(local.y) <= half.y and absf(local.z) <= half.z
	return false


func _walk_in(island, sx: float, sz: float, tx: float, tz: float, stop: float) -> Vector3:
	_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, _gy(island, sx, sz) + 0.08, sz)
	_aim_at(Vector3(tx, _gy(island, tx, tz) + 1.1, tz))
	await _seconds(0.35)
	_play()
	var frames := 0
	var reached := false
	var prev := Vector2(sx, sz)
	var max_stall := 0
	var stall := 0
	_key(KEY_W, true)
	while frames < 480:
		await physics_frame
		frames += 1
		if not explorer.active:
			_play()
		var p: Vector3 = explorer.global_position
		var cur := Vector2(p.x, p.z)
		var remain := cur.distance_to(Vector2(tx, tz))
		if remain <= stop:
			reached = true
			break
		if cur.distance_to(prev) < 0.002 and remain > stop + 0.3 and frames > 10:
			stall += 1
			max_stall = maxi(max_stall, stall)
		else:
			stall = 0
		prev = cur
	_key(KEY_W, false)
	await _seconds(0.2)
	_play()
	print("QA732 aimwalk state=%s frames=%d end=(%.2f,%.2f,%.2f) reached=%s max_stall=%d" % [
		state, frames, explorer.global_position.x, explorer.global_position.y, explorer.global_position.z, str(reached), max_stall])
	return explorer.global_position


func _probe_aim(island, tpos: Vector3, label: String) -> void:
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
	var aim_hit := "none"
	if aim.is_colliding():
		aim_hit = _chain(aim.get_collider() as Node)
	var cur_t := "none"
	if explorer.current_target != null:
		cur_t = _chain(explorer.current_target as Node)
	var reach_t := "none"
	var rt: ZapTarget = explorer._zap_target_in_reach()
	if rt != null:
		reach_t = _chain(rt as Node)
	var fwd: Vector3 = -cam.global_basis.z
	var cam_hit := _ray(cpos, cpos + fwd * 30.0, 3)
	var cam_hit_txt := "none"
	var cam_hit_dist := -1.0
	if not cam_hit.is_empty():
		cam_hit_txt = _chain(cam_hit.collider as Node)
		cam_hit_dist = cpos.distance_to(cam_hit.position as Vector3)
	var deg := rad_to_deg(acos(clampf(fwd.normalized().dot((tpos - cpos).normalized()), -1.0, 1.0)))
	if island.get("wonder_cooldown") != null:
		island.set("wonder_cooldown", 0.0)
	last_lines = []
	explorer.pending_zap = true
	await _frames(5)
	var fired: bool = float(island.get("wonder_cooldown")) > 0.0
	explorer.pending_zap = false
	var line_txt := "none"
	if last_lines.size() > 0:
		line_txt = str(last_lines[0]).substr(0, 24).replace(" ", "_")
	print("QA732 aim state=%s label=%s view=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) inside_box=%s dist_flat=%.2f cam_angle=%.1f aim_hit=%s current=%s reach=%s fired=%s line=%s blocked=%s cam_centre=%s cam_dist=%.2f aim_len=%.2f mask=%d" % [
		state, label, "third" if explorer.third_person else "first", hpos.x, hpos.y, hpos.z,
		cpos.x, cpos.y, cpos.z, str(inside), Vector2(hpos.x - tpos.x, hpos.z - tpos.z).length(), deg,
		aim_hit, cur_t, reach_t, str(fired), line_txt, str(explorer.aim_blocked), cam_hit_txt,
		cam_hit_dist, absf(aim.target_position.z), aim.collision_mask])


func _aim(island) -> void:
	var target: Node = island.get("landmark_target")
	var tpos := Vector3(10.0, 1.65, 24.08)
	last_lines = []
	if target is ZapTarget:
		tpos = (target as ZapTarget).global_position
	var box_txt := "?"
	if target != null:
		for ch in target.get_children():
			if ch is CollisionShape3D and (ch as CollisionShape3D).shape is BoxShape3D:
				var bs: BoxShape3D = (ch as CollisionShape3D).shape
				box_txt = "(%.2f,%.2f,%.2f)" % [bs.size.x, bs.size.y, bs.size.z]
	var sc := Vector3.ZERO
	if target is Node3D:
		sc = (target as Node3D).global_transform.basis.get_scale()
	print("QA732 aim_begin state=%s target=(%.2f,%.2f,%.2f) box=%s scale=(%.3f,%.3f,%.3f) layer=%d aim_mask=%d reach=%.2f inside_reachable=%s" % [
		state, tpos.x, tpos.y, tpos.z, box_txt, sc.x, sc.y, sc.z,
		(target as CollisionObject3D).collision_layer if target is CollisionObject3D else -1,
		explorer.aim.collision_mask, float(explorer.AIM_REACH),
		str(target.get("inside_reachable")) if target != null else "-"])
	var stand := await _walk_in(island, 2.0, 25.5, 7.03, 22.79, 0.42)
	await _probe_aim(island, tpos, "walked_stand")
	explorer.third_person = false
	explorer.velocity = Vector3.ZERO
	explorer.global_position = stand
	await _seconds(0.3)
	_play()
	await _probe_aim(island, tpos, "walked_stand_fp")
	explorer.third_person = true
	var spots: Array = []
	for ang in [150.0, 170.0, 190.0, 210.0, 230.0]:
		var a := deg_to_rad(float(ang))
		spots.append(["arc%d" % int(ang), 10.0 + cos(a) * 3.0, 23.0 + sin(a) * 3.0])
	spots.append(["lane_north", 10.0, 26.4])
	spots.append(["far_outside", 2.0, 25.5])
	for sp: Array in spots:
		var px: float = float(sp[1])
		var pz: float = float(sp[2])
		for view in ["third", "first"]:
			explorer.third_person = view == "third"
			explorer.velocity = Vector3.ZERO
			explorer.global_position = Vector3(px, _gy(island, px, pz) + 0.08, pz)
			await _seconds(0.3)
			_play()
			await _probe_aim(island, tpos, str(sp[0]) if view == "third" else str(sp[0]) + "_fp")
		explorer.third_person = true
