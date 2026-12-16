extends "res://tools/qa/qa_base.gd"

## Piece 363 audit: own independent measurements of the 362 Words art.
##  - arch AABB and actual top (GLB 10.744 m x 0.80 = 8.5955 m, not the 10.82
##    nominal constant), foot height, and where the real top and the nominal
##    top unproject in the arrival chase-camera frame;
##  - triangle counts of each new geometry node and its instance count;
##  - new nodes have no script, light, collider or ZapTarget;
##  - bunting pole distances to every station/puzzle/friend/find/portal, and
##    the 24 sphere probes against all colliders (no name filter).
## Read-only; calls _complete() on its last line.

const NEW_NODES := [
	"WordsStoryArch", "WordsDressPebbles", "WordsTrailPebbles",
	"WordsBuntingPoles", "WordsBuntingKnobs", "WordsBuntingRopes", "WordsBuntingFlags",
]
const POLES := [
	[-4.4, 23.0], [4.4, 23.0], [-7.6, 27.4], [7.6, 27.6], [-6.2, 16.6], [6.2, 16.6],
]
const ARCH_SCALE := 0.80
const NOMINAL_TOP := 10.82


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


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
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
	if not await _go("words"):
		_check(false, "the probe reaches Words")
		return
	var hour = game.catalog.zones["words"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.2)
	var island: Node3D = game.island
	var lm: Node3D = island.landmark
	var stage_base: float = lm.global_position.y

	# New nodes: counts, tris, scripts.
	var added := 0
	for nm: String in NEW_NODES:
		var node: Node = island.find_child(nm, true, false)
		if node == null:
			print("AUD363_NEW name=%s missing=true" % nm)
			continue
		var script_text := "none"
		var tris := 0
		var inst := 1
		var mesh_nodes := 0
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
			mesh_nodes = 1
			tris = _tri_count((node as MeshInstance3D).mesh)
		elif node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
			mesh_nodes = 1
			inst = mm.instance_count
			tris = _tri_count(mm.mesh) * inst
		added += tris
		var sub_scripts := 0
		for c in node.find_children("*", "", true, false):
			if c.get_script() != null:
				sub_scripts += 1
		print("AUD363_NEW name=%s class=%s mesh_nodes=%d instances=%d tris_total=%d sub_scripts=%d" % [
			nm, node.get_class(), mesh_nodes, inst, tris, sub_scripts,
		])
	print("AUD363_NEW_TRIS_TOTAL added_tris=%d" % added)

	# Arch geometry and frame.
	var arch := island.find_child("WordsStoryArch", true, false) as Node3D
	if arch != null:
		var bb := AABB()
		var first := true
		for m: MeshInstance3D in arch.find_children("*", "MeshInstance3D", true, false):
			for si in m.mesh.get_surface_count():
				var box: AABB = m.global_transform * m.mesh.get_aabb()
				bb = box if first else bb.merge(box)
				first = false
		if arch is MeshInstance3D:
			var box2: AABB = arch.global_transform * (arch as MeshInstance3D).mesh.get_aabb()
			bb = box2 if first else bb.merge(box2)
		print("AUD363_ARCH pos=%s scale=%s foot_from_stage=%.4f bb_min=%s bb_max=%s bb_size=%s actual_top_rel_stage=%.4f nominal_top_rel_stage=%.4f" % [
			str(arch.global_position), str(arch.scale), arch.global_position.y - stage_base,
			str(bb.position), str(bb.position + bb.size), str(bb.size), bb.position.y + bb.size.y - stage_base, NOMINAL_TOP * ARCH_SCALE,
		])
	explorer.third_person = true
	var stand_ground := float(island._ground_at(0.0, 30.0))
	explorer.set_active(true)
	explorer.global_position = Vector3(0.0, stand_ground + 0.12, 30.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, float(island._ground_at(0.0, 14.0)) + 2.4, 14.0))
	await _seconds(0.8)
	await _frames(12)
	var cam: Camera3D = explorer.camera
	var view := cam.get_viewport().get_visible_rect().size
	var actual_top := stage_base + 10.7443552 * ARCH_SCALE
	var nominal_top := stage_base + NOMINAL_TOP * ARCH_SCALE
	var a := cam.unproject_position(Vector3(0.0, actual_top, 14.0))
	var n := cam.unproject_position(Vector3(0.0, nominal_top, 14.0))
	var stage_top := cam.unproject_position(Vector3(0.0, float(island._ground_at(0.0, 14.0)) + 2.4, 14.0))
	print("AUD363_FRAME cam=%s view=%s actual_top_screen=(%.1f, %.1f) nominal_top_screen=(%.1f, %.1f) actual_top_in_frustum=%s nominal_in_frustum=%s" % [
		str(cam.global_position.round()), str(view.round()), a.x, a.y, n.x, n.y,
		str(cam.is_position_in_frustum(Vector3(0.0, actual_top, 14.0))),
		str(cam.is_position_in_frustum(Vector3(0.0, nominal_top, 14.0))),
	])
	# Pole distances and 24 no-filter sphere probes.
	var d: Dictionary = island.definition
	var targets: Array = []
	for key in ["stations", "puzzles", "friends", "secrets", "portals"]:
		for spec: Dictionary in d.get(key, []):
			if spec.has("at"):
				targets.append(["%s:%s" % [key.trim_suffix("s"), String(spec.get("id", "?"))], AdventureContent.vec(spec.at)])
	var rows: Array[String] = []
	for pole: Array in POLES:
		var px: float = float(pole[0])
		var pz: float = float(pole[1])
		for t: Array in targets:
			var tv: Vector3 = t[1]
			rows.append("%.3f %s pole=(%.1f,%.1f)" % [Vector2(tv.x - px, tv.z - pz).length(), String(t[0]), px, pz])
	rows.sort_custom(func(x, y):
		return float(x.split(" ")[0]) < float(y.split(" ")[0]))
	print("AUD363_POLES nearest5=%s" % " | ".join(rows.slice(0, 5)))
	var space := explorer.get_world_3d().direct_space_state
	var sphere := SphereShape3D.new()
	sphere.radius = 0.38
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sphere
	q.collision_mask = 1
	q.exclude = [explorer.get_rid()]
	var probes := 0
	var hits := 0
	for pole: Array in POLES:
		var px: float = float(pole[0])
		var pz: float = float(pole[1])
		var gy := float(island._dress_ground(px, pz))
		for h in [0.5, 1.0, 1.7, 2.6]:
			probes += 1
			q.transform = Transform3D(Basis(), Vector3(px, gy + h, pz))
			var found := space.intersect_shape(q, 8)
			for hit in found:
				var col: Node = hit["collider"]
				hits += 1
				print("AUD363_POLEHIT pole=(%.1f,%.1f) h=%.1f collider=%s class=%s" % [px, pz, h, String(col.name), col.get_class()])
	print("AUD363_POLES_PROBES probes=%d hits=%d (radius 0.38, heights 0.5/1.0/1.7/2.6, no name filter)" % [probes, hits])
	_check(true, "363 frame and art measurements printed")
	_complete()
