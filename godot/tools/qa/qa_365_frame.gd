extends "res://tools/qa/qa_base.gd"

## Piece 365 audit: own independent measurements of the 364 Peaks art.
##  - crown and crystal node facts (class, mesh nodes, surfaces, tris, instances,
##    scripts, shadows, material, colliders, ZapTargets, lights);
##  - crown runtime AABB, position, scale and foot height;
##  - ACTUAL top vertices of the crown mesh in world space, on the +x and -x
##    sides, unprojected in the arrival chase camera, next to the nominal
##    points the 364 check probe uses;
##  - crystal spots, nearest distances to every beat/pad/find/portal/spawn, and
##    32 unfiltered sphere probes against all colliders;
##  - PeaksDress children (no kerb) and the triangle ledger.
## Read-only; calls _complete() on its last line.

const SPOTS := [
	[-4.2, 31.2, 1.10], [4.4, 31.0, 1.15], [-4.0, 28.2, 0.95], [5.0, 26.6, 0.90],
	[-12.8, 29.0, 1.00], [12.0, 27.0, 0.95], [-4.6, 22.6, 0.85], [3.2, 22.5, 0.80],
	[-8.8, 20.6, 0.95], [10.8, 19.4, 1.00], [-12.6, 5.6, 0.95], [12.8, 0.4, 0.90],
	[-18.5, -1.5, 1.00], [17.5, -3.0, 0.95], [-8.6, -13.2, 0.90], [7.6, -19.5, 0.90],
]
const EXTRA_BEATS := [
	["pad-sun", -7.0, 24.0], ["pad-leaf", 0.0, 21.0], ["pad-star", 7.0, 24.0],
	["pattern-board", 0.0, 18.0], ["lantern", -6.0, 27.0],
	["character-beat", -13.2, 23.6], ["hourglass", 5.8, 23.5], ["spawn", 0.0, 32.0],
]
const CHECK_RIGHT := Vector3(5.58, 11.883, -0.27)
const CHECK_LEFT := Vector3(-5.445, 11.883, -0.09)
const SCALE := 0.90


func _tri_count(mesh: Mesh) -> int:
	if mesh == null:
		return 0
	var total := 0
	for s in mesh.get_surface_count():
		var arr := mesh.surface_get_arrays(s)
		var idx = arr[Mesh.ARRAY_INDEX]
		if idx != null and idx.size() > 0:
			total += int(idx.size()) / 3
		else:
			var verts = arr[Mesh.ARRAY_VERTEX]
			if verts != null:
				total += int(verts.size()) / 3
	return total


func _count_colliders(root: Node) -> int:
	var total := 0
	var stack: Array = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is CollisionShape3D or cur is Area3D:
			total += 1
		for child in cur.get_children():
			stack.append(child)
	return total


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1152, 648)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	if not await _go("peaks"):
		_check(false, "the probe reaches Peaks")
		return
	var hour = game.catalog.zones["peaks"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.2)
	var island: Node3D = game.island
	var lm: Node3D = island.landmark
	var ground14: float = lm.global_position.y
	var ray14: float = float(island._ground_at(0.0, 14.0))

	# New nodes: classes, tris, scripts, shadows, materials, colliders.
	var added := 0
	for nm: String in ["PeaksSummitCrown", "PeaksStarCrystals"]:
		var node: Node = island.find_child(nm, true, false)
		if node == null:
			print("AUD365_NEW name=%s missing=true" % nm)
			continue
		var tris := 0
		var inst := 1
		var mesh_nodes := 0
		var surf := 0
		var cols_ok := false
		var shadow := "n/a"
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
			var mi: MeshInstance3D = node
			mesh_nodes = 1
			surf = mi.mesh.get_surface_count()
			tris = _tri_count(mi.mesh)
			cols_ok = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] != null
			shadow = str(mi.cast_shadow)
			added += tris
		elif node is Node3D and not (node is MultiMeshInstance3D):
			var inner := node.find_children("*", "MeshInstance3D", true, false)
			var all_off := true
			var all_cols := true
			for item in inner:
				var mmi_in: MeshInstance3D = item as MeshInstance3D
				if mmi_in == null or mmi_in.mesh == null:
					continue
				mesh_nodes += 1
				surf += mmi_in.mesh.get_surface_count()
				tris += _tri_count(mmi_in.mesh)
				if mmi_in.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] == null:
					all_cols = false
				if mmi_in.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or mmi_in.material_override == null:
					all_off = false
			cols_ok = all_cols and mesh_nodes > 0
			shadow = "all_off_and_material_override=%s" % str(all_off)
			added += tris
		elif node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			var mmi: MultiMeshInstance3D = node
			var mm: MultiMesh = mmi.multimesh
			mesh_nodes = 1
			inst = mm.instance_count
			if mm.mesh != null:
				surf = mm.mesh.get_surface_count()
				tris = _tri_count(mm.mesh) * inst
				cols_ok = mm.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] != null
			shadow = str(mmi.cast_shadow)
			added += tris
		var sub_scripts := 0
		if node.get_script() != null:
			sub_scripts += 1
		for c in node.find_children("*", "", true, false):
			if c.get_script() != null:
				sub_scripts += 1
		print("AUD365_NEW name=%s class=%s mesh_nodes=%d instances=%d surfaces=%d tris_total=%d vertex_colors=%s cast_shadow=%s scripts=%d colliders=%d zaps=%d lights=%d" % [
			nm, node.get_class(), mesh_nodes, inst, surf, tris, str(cols_ok), shadow,
			sub_scripts, _count_colliders(node), node.find_children("*", "ZapTarget", true, false).size(),
			node.find_children("*", "Light3D", true, false).size(),
		])
	print("AUD365_NEW_TRIS added_tris=%d" % added)

	# Crown AABB, position, scale, foot.
	var crown := island.find_child("PeaksSummitCrown", true, false) as Node3D
	var crown_mi: MeshInstance3D = null
	if crown != null:
		if crown is MeshInstance3D:
			crown_mi = crown as MeshInstance3D
		else:
			var found := crown.find_children("*", "MeshInstance3D", true, false)
			if found.size() > 0:
				crown_mi = found[0] as MeshInstance3D
		var bb := AABB()
		if crown_mi != null and crown_mi.mesh != null:
			bb = crown_mi.global_transform * crown_mi.mesh.get_aabb()
		print("AUD365_CROWN pos=%s scale=%s foot_from_landmark=%.4f landmark_y=%.4f ground_ray_after=%.4f bb_min=%s bb_max=%s bb_size=%s mesh_nodes=%d" % [
			str(crown.global_position), str(crown.scale), crown.global_position.y - ground14, ground14, ray14,
			str(bb.position), str(bb.position + bb.size), str(bb.size),
			crown.find_children("*", "MeshInstance3D", true, false).size(),
		])
		# Actual top vertices in world space.
		if crown_mi != null and crown_mi.mesh != null:
			var verts: PackedVector3Array = crown_mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var xf := crown_mi.global_transform
			var wtop := Vector3.ZERO
			var wright := Vector3.ZERO
			var wleft := Vector3.ZERO
			var hright := -1.0e9
			var hleft := -1.0e9
			var hall := -1.0e9
			for v in verts:
				var w: Vector3 = xf * v
				if w.y > hall:
					hall = w.y
					wtop = w
				if w.x > 0.0 and w.y > hright:
					hright = w.y
					wright = w
				if w.x < 0.0 and w.y > hleft:
					hleft = w.y
					wleft = w
			print("AUD365_TOPS verts=%d world_max_y=%.4f at=%s right_side_top=%s (y %.4f) left_side_top=%s (y %.4f)" % [
				verts.size(), hall, str(wtop), str(wright), hright, str(wleft), hleft,
			])
			# Arrival camera and unprojection.
			explorer.third_person = true
			var stand_ground := float(island._ground_at(0.0, 30.0))
			explorer.set_active(true)
			explorer.global_position = Vector3(0.0, stand_ground + 0.12, 30.0)
			explorer.velocity = Vector3.ZERO
			_aim_at(Vector3(0.0, ray14 + 3.6, 14.0))
			await _seconds(0.8)
			await _frames(12)
			var cam: Camera3D = explorer.camera
			var view := cam.get_viewport().get_visible_rect().size
			var r_actual := cam.unproject_position(wright)
			var l_actual := cam.unproject_position(wleft)
			var check_r_world := Vector3(CHECK_RIGHT.x * SCALE, ground14 + CHECK_RIGHT.y * SCALE, 14.0 + CHECK_RIGHT.z * SCALE)
			var check_l_world := Vector3(CHECK_LEFT.x * SCALE, ground14 + CHECK_LEFT.y * SCALE, 14.0 + CHECK_LEFT.z * SCALE)
			var r_check := cam.unproject_position(check_r_world)
			var l_check := cam.unproject_position(check_l_world)
			print("AUD365_FRAME cam=%s view=%s ground14=%.4f" % [str(cam.global_position), str(view), ground14])
			print("AUD365_TOPS_ACTUAL right_top_world=%s screen=(%.1f, %.1f) in_frustum=%s | left_top_world=%s screen=(%.1f, %.1f) in_frustum=%s" % [
				str(wright), r_actual.x, r_actual.y, str(cam.is_position_in_frustum(wright)),
				str(wleft), l_actual.x, l_actual.y, str(cam.is_position_in_frustum(wleft)),
			])
			print("AUD365_TOPS_CHECK right_world=%s screen=(%.1f, %.1f) | left_world=%s screen=(%.1f, %.1f)" % [
				str(check_r_world), r_check.x, r_check.y, str(check_l_world), l_check.x, l_check.y,
			])
			var px_err_r := Vector2(r_actual.x - r_check.x, r_actual.y - r_check.y)
			var px_err_l := Vector2(l_actual.x - l_check.x, l_actual.y - l_check.y)
			print("AUD365_TOPS_DELTA right_actual_minus_check=(%.1f, %.1f) px | left=(%.1f, %.1f) px" % [
				px_err_r.x, px_err_r.y, px_err_l.x, px_err_l.y,
			])

	# Crystals.
	var crystals := island.find_child("PeaksStarCrystals", true, false) as MultiMeshInstance3D
	if crystals != null and crystals.multimesh != null:
		var mm: MultiMesh = crystals.multimesh
		var origins: Array[String] = []
		var spots_ok := 0
		var full: Array[String] = []
		for i in mm.instance_count:
			var xft := mm.get_instance_transform(i)
			origins.append("%.3f,%.3f,%.3f" % [xft.origin.x, xft.origin.y, xft.origin.z])
			full.append("%.3f,%.3f,%.3f|%.3f|%.3f" % [xft.origin.x, xft.origin.y, xft.origin.z, xft.basis.get_scale().x, xft.basis.get_scale().y])
			if i < SPOTS.size():
				var sp: Array = SPOTS[i]
				if Vector2(xft.origin.x - float(sp[0]), xft.origin.z - float(sp[1])).length() < 0.01 and absf(xft.basis.get_scale().x - float(sp[2])) < 0.01:
					spots_ok += 1
		print("AUD365_CRYSTALS instances=%d spots_matched=%d use_colors=%s mesh_class=%s" % [
			mm.instance_count, spots_ok, str(mm.use_colors), mm.mesh.get_class() if mm.mesh != null else "none",
		])
		var d: Dictionary = island.definition
		var targets: Array = []
		for key in ["stations", "puzzles", "friends", "secrets", "portals"]:
			for spec: Dictionary in d.get(key, []):
				var at_v = spec.get("at", null)
				if at_v != null:
					targets.append(["%s:%s" % [key.trim_suffix("s"), String(spec.get("id", "?"))], AdventureContent.vec(at_v)])
		for item: Array in EXTRA_BEATS:
			targets.append(item)
		var rows: Array[String] = []
		for spot: Array in SPOTS:
			var sx: float = float(spot[0])
			var sz: float = float(spot[1])
			for t: Array in targets:
				var tx := 0.0
				var tz := 0.0
				if t[1] is Vector3:
					tx = (t[1] as Vector3).x
					tz = (t[1] as Vector3).z
				else:
					tx = float(t[1])
					tz = float(t[2])
				rows.append("%.3f %s spot=(%.1f,%.1f)" % [Vector2(tx - sx, tz - sz).length(), String(t[0]), sx, sz])
		rows.sort_custom(func(x, y): return float(x.split(" ")[0]) < float(y.split(" ")[0]))
		print("AUD365_CRYSTAL_NEAREST5 %s" % " | ".join(rows.slice(0, 5)))
		var space := explorer.get_world_3d().direct_space_state
		var sphere := SphereShape3D.new()
		sphere.radius = 0.35
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = sphere
		q.collision_mask = 1
		q.exclude = [explorer.get_rid()]
		var probes := 0
		var hits := 0
		for spot: Array in SPOTS:
			var sx: float = float(spot[0])
			var sz: float = float(spot[1])
			var gy: float = float(island._dress_ground(sx, sz))
			for h in [0.4, 1.0]:
				probes += 1
				q.transform = Transform3D(Basis(), Vector3(sx, gy + h, sz))
				var found := space.intersect_shape(q, 8)
				for hit in found:
					hits += 1
					var col: Node = hit["collider"]
					print("AUD365_CRYSTALHIT spot=(%.1f,%.1f) h=%.1f collider=%s class=%s" % [sx, sz, h, String(col.name), col.get_class()])
		print("AUD365_CRYSTAL_PROBES probes=%d hits=%d radius=0.35 heights=0.4,1.0 no_name_filter" % [probes, hits])

	# PeaksDress children.
	var pd: Node = island.get("peaks_dress")
	if pd != null:
		var parts: Array[String] = []
		var total := 0
		for child in pd.get_children():
			var cnt := 0
			if child is MultiMeshInstance3D and (child as MultiMeshInstance3D).multimesh != null:
				cnt = (child as MultiMeshInstance3D).multimesh.instance_count
				total += cnt
			parts.append("%s:%d" % [String(child.name), cnt])
		parts.sort()
		print("AUD365_DRESS children=%d pieces=%d %s" % [pd.get_child_count(), total, ", ".join(parts)])

	# Spire facts.
	var spire := lm.find_child("PeaksSpire", true, false) as Node3D
	print("AUD365_SPIRE landmark_pos=%s scale=%s spire=%s meshes=%d vane=%s bodies=%s target=%s wonder=%s" % [
		str(lm.global_position), str(lm.scale), str(spire != null),
		spire.find_children("*", "MeshInstance3D", true, false).size() if spire != null else 0,
		str(lm.find_child("SpireVane", true, false) != null),
		str(lm.find_children("*", "StaticBody3D", true, false).size()),
		str(island.landmark_target is ZapTarget), str(island.wonder_line),
	])
	_check(true, "365 frame and art measurements printed")
	_complete()
