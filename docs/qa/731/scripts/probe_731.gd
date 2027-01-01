extends "res://tools/qa/qa_base.gd"

## Piece 731 probe: Lantern Hollow polish pass (six moon stones solid with feet,
## three lane flags no longer clipping feet, six court glow orbs raised above
## the kerb stones, observatory moon target can be zapped from inside its box).
## Modes (STARLIGHT_QA_731_MODE): fixes | world | walks | aim | stills | all.
##   fixes  : dress piece geometry, moon solid bodies and ray hits, flag terrain
##            grid, orb heights, spacing (run with STARLIGHT_QA_NO_MERGE=1).
##   world  : merged world counts and per-view mesh/draw stats (windowed, merge on).
##   walks  : injected walks: through each old moon stone spot, across all three
##            flags, and the lane/approach/court walks (merge off).
##   aim    : the game's own aim ray and pending_zap at every approach stand in
##            third person and first person, plus a far outside control.
##   stills : before/after stills for each fix at day and noon.
## Env: STARLIGHT_QA_731_TAG, STARLIGHT_QA_731_STATE (before|after).
## Args: <still_dir>.

const HOLLOW_DRESS := "HollowDress727"
const OBS_XZ := Vector2(10.0, 23.0)
const WISH_XZ := Vector2(0.0, 8.7)
const HOURS_SHOW := ["low-tide", "green-noon"]
const LABEL_HOUR := {"low-tide": "day", "green-noon": "noon"}
const VIEWS := [
	["hollow-arrival", 0.0, 32.5, 0.0, 1.4, 20.0],
	["hollow-mid", 0.0, 18.0, 6.0, 1.2, 23.0],
	["hollow-observatory", 5.4, 26.2, 10.0, 1.2, 23.0],
	["hollow-wishing", 0.0, 15.5, 0.0, 0.9, 8.7],
	["hollow-path", -2.2, 26.5, -2.8, 0.8, 13.0],
]
const STILLS := [
	{"tag": "fix1-moonstone", "sx": 7.35, "sz": 30.7, "lx": 7.35, "lz": 27.45, "ly": 1.15},
	{"tag": "fix2-flags", "sx": 0.6, "sz": 27.4, "lx": 3.6, "lz": 24.25, "ly": 0.12},
	{"tag": "fix3-glow", "sx": 3.1, "sz": 16.0, "lx": 5.59, "lz": 13.39, "ly": 0.45},
	{"tag": "fix4-aim", "sx": 7.40, "sz": 24.50, "lx": 10.0, "lz": 24.08, "abs_y": 1.65},
]

var still_dir := ""
var tag := "run"
var state := "before"
var mode := "all"
var island_root: Node = null
var last_narrated: Array = []
var _obs_island = null


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_731_TAG")
	if tag.is_empty():
		tag = "run"
	state = OS.get_environment("STARLIGHT_QA_731_STATE")
	if state.is_empty():
		state = "before"
	mode = OS.get_environment("STARLIGHT_QA_731_MODE")
	if mode.is_empty():
		mode = "all"
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	game._load_island("hollow")
	await _wait_island("hollow")
	_force_play()
	game.hud.visible = false
	await _frames(8)
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "hollow", "731 loaded Lantern Hollow (%s)" % str(island.id if island != null else "none"))
	var vps: Vector2 = root.get_visible_rect().size
	print("QA731 window tag=%s state=%s mode=%s image=%dx%d logical=%.0fx%.0f display=%s version=%s merge=%s" % [
		tag, state, mode, root.get_texture().get_width(), root.get_texture().get_height(),
		vps.x, vps.y, DisplayServer.get_name(), str(ProjectSettings.get_setting("application/config/version", "?")),
		"off" if OS.get_environment("STARLIGHT_QA_NO_MERGE") == "1" else "on"])
	island_root = island
	last_narrated = []
	if island.has_signal("narrated") and not island.narrated.is_connected(_on_narrated):
		island.narrated.connect(_on_narrated)
	if mode == "fixes" or mode == "all":
		_fixes731(island)
	if mode == "world" or mode == "all":
		await _world731(island)
	if mode == "walks" or mode == "all":
		await _walks731(island)
	if mode == "aim" or mode == "all":
		await _aim731(island)
	if mode == "stills" or mode == "all":
		await _stills731(island)
	_check(true, "731 probe mode %s finished" % mode)
	_complete()


func _on_narrated(lines: Array) -> void:
	last_narrated = lines.duplicate()


func _force_play() -> void:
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
	_force_play()
	game.hud.visible = false


func _ground_y(island, x: float, z: float) -> float:
	var h := float(island._terrain_height(x, z))
	if not is_finite(h) or h == INF:
		h = float(island._ground_at(x, z))
	return h


func _lane_floor(island, x: float, z: float) -> float:
	return _ground_y(island, x, z)


func _ray_hit(eye: Vector3, at: Vector3, mask: int) -> Dictionary:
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


func _place_shot(island, sx: float, sz: float, look: Vector3) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, float(island._ground_at(sx, sz)) + 0.10, sz)
	explorer.third_person = true
	_aim_shot_at(look)
	await _seconds(0.6)
	explorer.camera.make_current()
	await _frames(10)
	game.hud.visible = false


func _capture_still(vtag: String, hour: String) -> void:
	if still_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	game.hud.visible = false
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var name_text := "731-%s-%s-%s.png" % [state, vtag, str(LABEL_HOUR.get(hour, hour))]
	img.save_png(still_dir.path_join(name_text))
	print("QA731 still saved %s" % name_text)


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
	print("QA731 stats tag=%s state=%s view=%s hour=low-tide nodes=%d surfaces=%d instances=%d tris=%d materials=%d material_keys=%d frame_draws=%.1f frame_prims=%.1f" % [
		tag, state, vtag, nodes, surfaces, instances, tris, active.size(), keys.size(), frame_draws, frame_prims])
	return {"nodes": nodes, "surfaces": surfaces, "instances": instances, "tris": tris,
		"materials": active.size(), "keys": keys.size(), "frame_draws": frame_draws, "frame_prims": frame_prims}


func _piece_aabb(mi: MeshInstance3D) -> Array:
	var xf: Transform3D = mi.global_transform
	var box: AABB = mi.mesh.get_aabb()
	var lo := Vector3(1.0e9, 1.0e9, 1.0e9)
	var hi := Vector3(-1.0e9, -1.0e9, -1.0e9)
	for i in 8:
		var corner: Vector3 = xf * (box.position + Vector3(box.size.x if i & 1 else 0.0, box.size.y if i & 2 else 0.0, box.size.z if i & 4 else 0.0))
		lo = Vector3(minf(lo.x, corner.x), minf(lo.y, corner.y), minf(lo.z, corner.z))
		hi = Vector3(maxf(hi.x, corner.x), maxf(hi.y, corner.y), maxf(hi.z, corner.z))
	return [lo, hi]


func _pieces731(island) -> Array:
	var grp: Node = island.find_child(HOLLOW_DRESS, true, false)
	var out: Array = []
	if grp == null:
		return out
	for node in grp.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var ab: Array = _piece_aabb(mi)
		out.append({"name": String(mi.name), "lo": ab[0], "hi": ab[1], "mi": mi})
	return out


func _fixes731(island) -> void:
	var grp: Node = island.find_child(HOLLOW_DRESS, true, false)
	var pieces := _pieces731(island)
	var moon_bodies: Array = []
	for node: Node in island.find_children("*", "StaticBody3D", true, false):
		if String(node.name).begins_with("MoonSolid"):
			moon_bodies.append(node)
	print("QA731 fixes_begin state=%s dress=%s pieces=%d moon_solids=%d bodies_named_dress=%d" % [
		state, str(grp != null), pieces.size(), moon_bodies.size(),
		grp.find_children("*", "StaticBody3D", true, false).size() if grp != null else 0])
	var shadow_on := 0
	for p: Dictionary in pieces:
		var lo: Vector3 = p.lo
		var hi: Vector3 = p.hi
		var c := Vector2((lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5)
		var gy: float = _ground_y(island, c.x, c.y)
		var mi: MeshInstance3D = p.mi
		var mat_txt := "?"
		if mi.mesh.get_surface_count() > 0:
			var m: Material = mi.get_active_material(0)
			if m is StandardMaterial3D:
				mat_txt = "#" + (m as StandardMaterial3D).albedo_color.to_html(false)
		var sh := 1 if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF else 0
		shadow_on += sh
		var nm := String(p.name)
		if nm.begins_with("MoonFoot") or nm.begins_with("Moon") or nm.begins_with("Glow") or nm.begins_with("Flag") or nm.begins_with("Apron") or nm.begins_with("Kerb"):
			print("QA731 piece name=%s centre=(%.2f,%.2f) size=(%.2f,%.2f,%.2f) bottom=%.2f gap_ground=%+.3f top_above=%+.3f shadow=%d mat=%s" % [
				nm, c.x, c.y, hi.x - lo.x, hi.y - lo.y, hi.z - lo.z, lo.y, lo.y - gy, hi.y - gy, sh, mat_txt])
	print("QA731 dress_end state=%s pieces=%d shadow_on=%d" % [state, pieces.size(), shadow_on])
	# Moon solid bodies and a ray from 2.5 m outside each stone toward its axis.
	for body: Node in moon_bodies:
		var b := body as Node3D
		var cs := b.get_child(0) as CollisionShape3D if b.get_child_count() > 0 else null
		var rad := -1.0
		var hh := -1.0
		if cs != null and cs.shape is CylinderShape3D:
			rad = (cs.shape as CylinderShape3D).radius
			hh = (cs.shape as CylinderShape3D).height
		var gyb: float = _ground_y(island, b.global_position.x, b.global_position.z)
		var bot := b.global_position.y - hh * 0.5
		print("QA731 moonsolid name=%s pos=(%.2f,%.2f,%.2f) radius=%.2f height=%.2f bottom=%.2f gap_ground=%+.3f layer=%d mask=%d" % [
			String(b.name), b.global_position.x, b.global_position.y, b.global_position.z, rad, hh, bot, bot - gyb,
			(b as StaticBody3D).collision_layer, (b as StaticBody3D).collision_mask])
	for p: Dictionary in pieces:
		var nm := String(p.name)
		if not nm.begins_with("Moon") or nm.begins_with("MoonFoot") or nm.begins_with("GlowMoon"):
			continue
		var lo: Vector3 = p.lo
		var hi: Vector3 = p.hi
		var c3 := (lo + hi) * 0.5
		var out_dir := Vector2(c3.x - OBS_XZ.x, c3.z - OBS_XZ.y).normalized()
		var mi := p.mi as MeshInstance3D
		var stone_r := -1.0
		if mi.mesh is CylinderMesh:
			stone_r = (mi.mesh as CylinderMesh).top_radius
		var gy: float = _ground_y(island, c3.x, c3.z)
		for hgt in [0.12, 1.0]:
			var eye := Vector3(c3.x + out_dir.x * 2.5, gy + float(hgt), c3.z + out_dir.y * 2.5)
			var axis := Vector3(c3.x, gy + float(hgt), c3.z)
			var hit := _ray_hit(eye, axis, 1)
			var hit_txt := "none"
			var edge := -1.0
			if not hit.is_empty():
				var hc: Node = hit.collider as Node
				hit_txt = _chain(hc)
				edge = 2.5 - eye.distance_to(hit.position as Vector3)
			print("QA731 moonhit name=%s height=%.2f stone_r=%.2f hit=%s axis_edge=%.2f" % [nm, float(hgt), stone_r, hit_txt, edge])
	# Flag terrain grid: local footprint corners against the piece top.
	for p: Dictionary in pieces:
		var nm := String(p.name)
		if not nm.begins_with("Flag"):
			continue
		var mi := p.mi as MeshInstance3D
		var xf: Transform3D = mi.global_transform
		var hi: Vector3 = p.hi
		var top := hi.y
		var tmin := 999.0
		var tmax := -999.0
		var above := 0
		for ix in 7:
			for iz in 5:
				var lx := -0.75 + 1.5 * float(ix) / 6.0
				var lz := -0.45 + 0.9 * float(iz) / 4.0
				var w := xf * Vector3(lx, 0.0, lz)
				var g := _ground_y(island, w.x, w.z)
				var rel := g - top
				tmin = minf(tmin, rel)
				if rel < 0.0:
					above += 1
				tmax = maxf(tmax, rel)
		print("QA731 flaggrid name=%s top=%.3f terrain_minus_top=[%+.3f..%+.3f] grid_points_above_top=%d of 35" % [nm, top, tmin, tmax, above])
	# Flag spacing: centre distances and Flag2 nearest rotated edge to the hourglass.
	var hg := Vector2(5.80, 22.50)
	for p: Dictionary in pieces:
		var nm := String(p.name)
		if not nm.begins_with("Flag"):
			continue
		var lo: Vector3 = p.lo
		var hi: Vector3 = p.hi
		var c := Vector2((lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5)
		var cd := c.distance_to(hg)
		# Exact distance from the hourglass centre to the rotated 1.5 x 0.9 slab.
		var rot: float = (p.mi as MeshInstance3D).rotation.y
		var v := hg - c
		var local := Vector2(v.x * cos(rot) - v.y * sin(rot), v.x * sin(rot) + v.y * cos(rot))
		var clamped := Vector2(clampf(local.x, -0.75, 0.75), clampf(local.y, -0.45, 0.45))
		var edge_d := (local - clamped).length()
		print("QA731 flagspace name=%s centre=(%.2f,%.2f) hourglass_centre_dist=%.3f nearest_slab_edge_dist=%.3f" % [nm, c.x, c.y, cd, edge_d])
	# Orb heights: bottom above ground and above the kerb top (0.14 above ground at the same spot).
	for p: Dictionary in pieces:
		var nm := String(p.name)
		if not nm.begins_with("Glow"):
			continue
		var lo: Vector3 = p.lo
		var hi: Vector3 = p.hi
		var c := Vector2((lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5)
		var gy: float = _ground_y(island, c.x, c.y)
		var top := hi.y
		print("QA731 orb name=%s centre=(%.2f,%.2f) bottom=%+.3f top=%+.3f above_ground_bottom=%+.3f above_kerb_top=%+.3f" % [
			nm, c.x, c.y, lo.y, top, lo.y - gy, lo.y - (gy + 0.14)])
	# Dress light and material counts (this mode runs merge off).
	var lights_grp := 0
	var mats := {}
	for n2: Node in ([] if grp == null else grp.find_children("*", "GeometryInstance3D", true, false)):
		if not (n2 as GeometryInstance3D).is_visible_in_tree() or not (n2 is MeshInstance3D) or (n2 as MeshInstance3D).mesh == null:
			continue
		var mi2 := n2 as MeshInstance3D
		for s in mi2.mesh.get_surface_count():
			var m2: Material = mi2.get_active_material(s)
			if m2 != null:
				mats[m2.get_instance_id()] = true
	lights_grp = [] if grp == null else grp.find_children("*", "Light3D", true, false).size()
	print("QA731 dress_mats state=%s visible_material_instances=%d lights=%d" % [state, mats.size(), lights_grp])


func _world731(island) -> void:
	var grp: Node = island.find_child(HOLLOW_DRESS, true, false)
	var d_draws := 0
	var d_names: Array[String] = []
	var d_bodies := 0
	var d_lights := 0
	var d_shadow := 0
	if grp != null:
		for child in grp.get_children():
			if child is MeshInstance3D and (child as MeshInstance3D).is_visible_in_tree():
				d_draws += 1
				d_names.append(String(child.name))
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
	print("QA731 world tag=%s state=%s display=%s bodies_all=%d camera_occ=%d lights=%d shadow_casters=%d casters=%s moon_solids=%d dress_batches=%d dress_list=[%s] dress_bodies=%d dress_lights=%d dress_shadow=%d" % [
		tag, state, DisplayServer.get_name(), bodies_all, occ, lights, shadow_casters, ",".join(ck), moon_bodies,
		d_draws, " ".join(d_names), d_bodies, d_lights, d_shadow])
	# Observable solids in the dress: every layer-1 body under the stone group.
	for body: Node in island.find_children("*", "StaticBody3D", true, false):
		if String(body.name).begins_with("MoonSolid"):
			var b := body as Node3D
			print("QA731 world_body name=%s pos=(%.2f,%.2f) layer=%d" % [String(b.name), b.global_position.x, b.global_position.z, (body as StaticBody3D).collision_layer])
	for view: Array in VIEWS:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		var lx: float = float(view[3])
		var lz: float = float(view[5])
		var look_y: float = float(island._ground_at(lx, lz)) + float(view[4])
		game.island.hour.apply_hour("low-tide", false)
		await _place_shot(island, sx, sz, Vector3(lx, look_y, lz))
		await _mesh_stats(island, vtag + "-dress-on")
		if grp != null:
			grp.visible = false
			await _frames(6)
			await _mesh_stats(island, vtag + "-dress-off")
			grp.visible = true
			await _frames(4)


func _walk_piece731(island, label: String, sx: float, sz: float, tx: float, tz: float, stop_radius: float, max_frames: int, pieces: Array, watch: Array, stone_name := "") -> void:
	_force_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	var sy: float = _lane_floor(island, sx, sz)
	explorer.global_position = Vector3(sx, sy + 0.08, sz)
	_aim_at(Vector3(tx, _lane_floor(island, tx, tz) + 1.1, tz))
	await _seconds(0.35)
	_force_play()
	var start: Vector3 = explorer.global_position
	var frames := 0
	var reached := false
	var holes := 0
	var below := 0
	var min_clear := 99.0
	var stall := 0
	var max_stall := 0
	var prev := Vector2(start.x, start.z)
	var prev_y := start.y
	var min_axis := 99.0
	var stone_r := -1.0
	for p: Dictionary in pieces:
		if String(p.name) == stone_name:
			var mi := p.mi as MeshInstance3D
			if mi.mesh is CylinderMesh:
				stone_r = (mi.mesh as CylinderMesh).top_radius
	var rec := {}
	for wn: String in watch:
		rec[wn] = {"over": 0, "inside": 0, "min_h": 99.0, "min_foot": 99.0, "min_y": 99.0}
	_key(KEY_W, true)
	while frames < max_frames:
		await physics_frame
		frames += 1
		if not explorer.active:
			_force_play()
		var p3: Vector3 = explorer.global_position
		var gy: float = _lane_floor(island, p3.x, p3.z)
		if not is_finite(gy) or gy == INF:
			holes += 1
			gy = p3.y
		var clear := p3.y - gy
		min_clear = minf(min_clear, clear)
		if clear < -0.45:
			below += 1
		var cur := Vector2(p3.x, p3.z)
		if cur.distance_to(prev) < 0.002 and cur.distance_to(Vector2(tx, tz)) > stop_radius + 0.3 and frames > 10:
			stall += 1
			max_stall = maxi(max_stall, stall)
		else:
			stall = 0
		prev = cur
		prev_y = p3.y
		if not stone_name.is_empty():
			var sc := Vector2.ZERO
			for p2: Dictionary in pieces:
				if String(p2.name) == stone_name:
					var lo0: Vector3 = p2.lo
					var hi0: Vector3 = p2.hi
					sc = Vector2((lo0.x + hi0.x) * 0.5, (lo0.z + hi0.z) * 0.5)
			if sc != Vector2.ZERO:
				min_axis = minf(min_axis, cur.distance_to(sc))
		for p: Dictionary in pieces:
			var nm := String(p.name)
			if not rec.has(nm):
				continue
			var lo: Vector3 = p.lo
			var hi: Vector3 = p.hi
			var ddx: float = maxf(maxf(lo.x - p3.x, p3.x - hi.x), 0.0)
			var ddz: float = maxf(maxf(lo.z - p3.z, p3.z - hi.z), 0.0)
			var hd: float = Vector2(ddx, ddz).length()
			var r: Dictionary = rec[nm]
			r["min_h"] = minf(float(r["min_h"]), hd)
			if hd <= 0.0:
				r["over"] = int(r["over"]) + 1
				r["min_foot"] = minf(float(r["min_foot"]), p3.y - hi.y)
				if p3.y < hi.y:
					r["inside"] = int(r["inside"]) + 1
				r["min_y"] = minf(float(r["min_y"]), p3.y)
			elif p3.y < hi.y:
				r["min_y"] = minf(float(r["min_y"]), p3.y)
		if cur.distance_to(Vector2(tx, tz)) <= stop_radius:
			reached = true
			break
	_key(KEY_W, false)
	await _seconds(0.2)
	_force_play()
	var endp: Vector3 = explorer.global_position
	var walked := Vector2(endp.x - start.x, endp.z - start.z).length()
	var remain := Vector2(endp.x - tx, endp.z - tz).length()
	var touched: Array[String] = []
	var inside_total := 0
	for wn: String in watch:
		var r2: Dictionary = rec[wn]
		inside_total += int(r2["inside"])
		if int(r2["over"]) > 0 or float(r2["min_h"]) <= 0.6:
			touched.append("%s(over=%d,inside_foot=%d,min_h=%.2f,min_foot=%.3f)" % [
				wn, int(r2["over"]), int(r2["inside"]), float(r2["min_h"]), float(r2["min_foot"])])
	var stone_txt := ""
	if not stone_name.is_empty():
		stone_txt = " stone=%s stone_r=%.2f min_axis=%.2f stone_clear=%+.2f cap_clear=%+.2f" % [
			stone_name, stone_r, min_axis, min_axis - stone_r, min_axis - stone_r - 0.33]
	print("QA731 walk label=%s frames=%d start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) walked=%.2f remain=%.2f reached=%s max_stall=%d min_clear=%.2f holes=%d below=%d inside_foot_frames=%d touched=[%s]%s" % [
		label, frames, start.x, start.y, start.z, endp.x, endp.y, endp.z, walked, remain, str(reached), max_stall,
		min_clear, holes, below, inside_total, " ".join(touched), stone_txt])


func _walks731(island) -> void:
	var pieces := _pieces731(island)
	var watch: Array = []
	for p: Dictionary in pieces:
		var nm := String(p.name)
		if nm.begins_with("Moon") or nm.begins_with("Flag"):
			watch.append(nm)
	print("QA731 walks_begin state=%s pieces=%d watch=%d [%s]" % [state, pieces.size(), watch.size(), " ".join(watch)])
	# 1. Through each old moon stone spot: from 2.0 m outside the ring along the
	# radial line through the stone to 2.0 m inside it (old non-solid stones let
	# the walker pass straight through).
	var moon_names: Array[String] = []
	for p: Dictionary in pieces:
		var nm2 := String(p.name)
		if nm2.begins_with("Moon") and not nm2.begins_with("MoonFoot") and not nm2.begins_with("GlowMoon"):
			moon_names.append(nm2)
	for nm3: String in moon_names:
		var p4: Dictionary = {}
		for p5: Dictionary in pieces:
			if String(p5.name) == nm3:
				p4 = p5
		if p4.is_empty():
			continue
		var lo: Vector3 = p4.lo
		var hi: Vector3 = p4.hi
		var c := Vector2((lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5)
		var out_dir := (c - OBS_XZ).normalized()
		var s0 := c + out_dir * 2.0
		var t0 := c - out_dir * 2.0
		await _walk_piece731(island, "through_%s" % nm3, s0.x, s0.y, t0.x, t0.y, 0.35, 320, pieces, watch, nm3)
	# 2. Across all three flags: the line through the three flag centres, 1.5 m
	# before Flag0 to 1.5 m past Flag2, plus the 728 lane walks.
	await _walk_piece731(island, "flag_centres_line", 0.25, 25.0, 6.98, 23.65, 0.3, 300, pieces, watch)
	await _walk_piece731(island, "flag_line_to_apron", 0.2, 27.2, 6.9, 23.1, 0.3, 480, pieces, watch)
	await _walk_piece731(island, "lane_to_first_flag", -1.5, 27.5, 1.7, 24.7, 0.25, 480, pieces, watch)
	await _walk_piece731(island, "arrival_lane_to_bell", 0.0, 31.2, 0.0, 19.62, 0.62, 480, pieces, watch)
	await _walk_piece731(island, "obs_approach_probe", 2.0, 25.5, 7.03, 22.79, 0.42, 480, pieces, watch)
	await _walk_piece731(island, "lane_north_to_obs", 10.0, 29.5, 10.0, 25.7, 0.3, 480, pieces, watch)
	await _walk_piece731(island, "northwest_diag_to_obs", 6.0, 28.5, 9.0, 24.5, 0.3, 480, pieces, watch)
	await _walk_piece731(island, "northeast_diag_to_obs", 13.8, 28.2, 11.0, 24.8, 0.3, 480, pieces, watch)
	await _walk_piece731(island, "wish_court_from_path", 0.0, 16.0, 0.0, 10.79, 0.59, 480, pieces, watch)
	await _walk_piece731(island, "wish_court_from_east", 11.0, 9.0, 2.0, 9.0, 0.3, 480, pieces, watch)


func _box_contains(target: ZapTarget, point: Vector3) -> bool:
	for ch in target.get_children():
		var cs := ch as CollisionShape3D
		if cs == null or cs.shape is not BoxShape3D:
			continue
		var half: Vector3 = (cs.shape as BoxShape3D).size * 0.5
		var local: Vector3 = cs.global_transform.affine_inverse() * point
		return absf(local.x) <= half.x and absf(local.y) <= half.y and absf(local.z) <= half.z
	return false


func _walk_segment(island, label: String, sx: float, sz: float, tx: float, tz: float, stop_radius: float, max_frames: int) -> Vector3:
	_force_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	var sy: float = _lane_floor(island, sx, sz)
	explorer.global_position = Vector3(sx, sy + 0.08, sz)
	_aim_at(Vector3(tx, _lane_floor(island, tx, tz) + 1.1, tz))
	await _seconds(0.35)
	_force_play()
	var start: Vector3 = explorer.global_position
	var prev := Vector2(start.x, start.z)
	var frames := 0
	var reached := false
	var max_stall := 0
	var stall := 0
	_key(KEY_W, true)
	while frames < max_frames:
		await physics_frame
		frames += 1
		if not explorer.active:
			_force_play()
		var p: Vector3 = explorer.global_position
		var cur := Vector2(p.x, p.z)
		var remain := cur.distance_to(Vector2(tx, tz))
		if remain <= stop_radius:
			reached = true
			break
		if cur.distance_to(prev) < 0.002 and remain > stop_radius + 0.3 and frames > 10:
			stall += 1
			max_stall = maxi(max_stall, stall)
		else:
			stall = 0
		prev = cur
	_key(KEY_W, false)
	await _seconds(0.2)
	_force_play()
	var endp: Vector3 = explorer.global_position
	print("QA731 aimwalk state=%s seg=%s frames=%d end=(%.2f,%.2f,%.2f) reached=%s max_stall=%d" % [
		state, label, frames, endp.x, endp.y, endp.z, str(reached), max_stall])
	return endp


func _aim_probe731(island, tpos: Vector3, label: String) -> void:
	_force_play()
	_aim_shot_at(tpos)
	await _frames(12)
	explorer.camera.make_current()
	await _frames(15)
	_force_play()
	var cam: Camera3D = explorer.camera
	var aim: RayCast3D = explorer.aim
	var cpos: Vector3 = cam.global_position
	var hpos: Vector3 = explorer.global_position
	var target: Node = island.get("landmark_target")
	var head := hpos + Vector3(0, 1.45, 0)
	var eye := cpos if not explorer.third_person else head
	var inside := false
	if target is ZapTarget:
		inside = _box_contains(target as ZapTarget, eye)
	var hit_name := "none"
	var hit_is_target := false
	if aim.is_colliding():
		var hc0: Node = aim.get_collider() as Node
		hit_name = _chain(hc0)
		hit_is_target = hc0 == target or (target != null and (target.is_ancestor_of(hc0) or hc0.is_ancestor_of(target)))
	var cur_name := "none"
	if explorer.current_target != null:
		cur_name = _chain(explorer.current_target as Node)
	var reach_name := "none"
	var rt: ZapTarget = explorer._zap_target_in_reach()
	if rt != null:
		reach_name = _chain(rt as Node)
	var assist_name := "none"
	var at: ZapTarget = explorer._assist_target()
	if at != null:
		assist_name = _chain(at as Node)
	var fwd: Vector3 = -cam.global_basis.z
	var cam_hit := _ray_hit(cpos, cpos + fwd * 30.0, 3)
	var cam_hit_name := "none"
	var cam_hit_pos := Vector3.ZERO
	var cam_hit_dist := -1.0
	if not cam_hit.is_empty():
		cam_hit_name = _chain(cam_hit.collider as Node)
		cam_hit_pos = cam_hit.position
		cam_hit_dist = cpos.distance_to(cam_hit_pos)
	var ray_to_t := _ray_hit(cpos, tpos, 3)
	var ray_to_t_name := "none"
	if not ray_to_t.is_empty():
		ray_to_t_name = _chain(ray_to_t.collider as Node)
	var dot_deg := rad_to_deg(acos(clampf(fwd.normalized().dot((tpos - cpos).normalized()), -1.0, 1.0)))
	if island.get("wonder_cooldown") != null:
		island.set("wonder_cooldown", 0.0)
	last_narrated = []
	explorer.pending_zap = true
	await _frames(5)
	var fired: bool = float(island.get("wonder_cooldown")) > 0.0
	explorer.pending_zap = false
	var line_txt := "none"
	if last_narrated.size() > 0:
		line_txt = str(last_narrated[0]).substr(0, 28).replace(" ", "_")
	print("QA731 aim label=%s view=%s state=%s child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) eye_inside_box=%s dist_to_target=%.2f cam_to_target_angle=%.1f aim_hit=%s aim_hit_is_target=%s current_target=%s in_reach=%s assist=%s wonder_fired=%s wonder_line=%s aim_blocked=%s cam_centre_hit=%s cam_centre_dist=%.2f cam_to_target_hit=%s aim_len=%.2f aim_mask=%d" % [
		label, "third" if explorer.third_person else "first", state, hpos.x, hpos.y, hpos.z, cpos.x, cpos.y, cpos.z,
		str(inside), Vector2(hpos.x - tpos.x, hpos.z - tpos.z).length(), dot_deg,
		hit_name, str(hit_is_target), cur_name, reach_name, assist_name, str(fired), line_txt,
		str(explorer.aim_blocked), cam_hit_name, cam_hit_dist, ray_to_t_name, absf(aim.target_position.z), aim.collision_mask])


func _aim731(island) -> void:
	var target: Node = island.get("landmark_target")
	var tpos := Vector3(10.0, 1.65, 24.08)
	last_narrated = []
	if target is ZapTarget:
		tpos = (target as ZapTarget).global_position
	var box_txt := "?"
	if target != null:
		for ch in target.get_children():
			if ch is CollisionShape3D and (ch as CollisionShape3D).shape is BoxShape3D:
				var bs: BoxShape3D = (ch as CollisionShape3D).shape
				box_txt = "size=(%.2f,%.2f,%.2f)" % [bs.size.x, bs.size.y, bs.size.z]
	var tscale := Vector3.ZERO
	if target is Node3D:
		tscale = (target as Node3D).global_transform.basis.get_scale()
	print("QA731 aim_begin state=%s target_pos=(%.2f,%.2f,%.2f) target_box=%s scale=(%.3f,%.3f,%.3f) target_layer=%d aim_mask=%d aim_reach=%.2f" % [
		state, tpos.x, tpos.y, tpos.z, box_txt, tscale.x, tscale.y, tscale.z,
		(target as CollisionObject3D).collision_layer if target is CollisionObject3D else -1,
		explorer.aim.collision_mask, float(explorer.AIM_REACH)])
	await _walk_segment(island, "aim:walk_in", 2.0, 25.5, 7.03, 22.79, 0.42, 480)
	var stand: Vector3 = explorer.global_position
	await _aim_probe731(island, tpos, "walked_stand")
	var spots: Array = []
	for ang_deg in [150.0, 170.0, 190.0, 210.0, 230.0]:
		var a := deg_to_rad(ang_deg)
		var px: float = 10.0 + cos(a) * 3.0
		var pz: float = 23.0 + sin(a) * 3.0
		spots.append(["arc%d" % int(ang_deg), px, pz])
	spots.append(["lane_north", 10.0, 26.4])
	spots.append(["far_outside", 2.0, 25.5])
	for sp: Array in spots:
		var px2: float = float(sp[1])
		var pz2: float = float(sp[2])
		explorer.third_person = true
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(px2, _lane_floor(island, px2, pz2) + 0.08, pz2)
		await _seconds(0.3)
		_force_play()
		await _aim_probe731(island, tpos, str(sp[0]))
		# Same spot in first person.
		explorer.third_person = false
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(px2, _lane_floor(island, px2, pz2) + 0.08, pz2)
		await _seconds(0.3)
		_force_play()
		await _aim_probe731(island, tpos, str(sp[0]) + "_fp")
		explorer.third_person = true
	# Walked stand first person too.
	explorer.third_person = false
	explorer.velocity = Vector3.ZERO
	explorer.global_position = stand
	await _seconds(0.3)
	_force_play()
	await _aim_probe731(island, tpos, "walked_stand_fp")
	explorer.third_person = true


func _stills731(island) -> void:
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
			look_y = _ground_y(island, lx, lz) + float(spec.ly)
		for hour: String in HOURS_SHOW:
			game.island.hour.apply_hour(hour, false)
			await _place_shot(island, sx, sz, Vector3(lx, look_y, lz))
			await _capture_still(vtag, hour)
	game.island.hour.apply_hour("low-tide", false)
