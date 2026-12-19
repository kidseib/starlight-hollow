extends "res://tools/qa/qa_base.gd"

## Piece 450: the two hero props. Guards the asset contract the game relies on:
## one atlas and one material per prop, 1,500-4,000 triangles for the Starbolt
## and 2,000-5,000 for the Leafwhisk, the Leafwhisk body plus its spinning
## IntakeFan node, the blaster mouth at the runtime muzzle point and its handle
## at the grip point, the whisk brush at its brush point and its stem at the
## whisk grip, and both props attached in third and first person with no extra
## mesh pieces. Seat, rigidity and animation stay guarded by qa_435_animations.
##
## Run: qa.ps1 -Scenario tools/qa/qa_450_hero_tools.gd

const BLASTER_TRIS_MIN := 1500
const BLASTER_TRIS_MAX := 4000
const WHISK_TRIS_MIN := 2000
const WHISK_TRIS_MAX := 5000
const ATLAS_MIN := 256
# Runtime muzzle points (explorer.gd): blaster spark (0, 0.005, -0.71), ring at
# z -0.655, Whisk brush (0, 0, -0.55). The modelled mouth sits at z -0.65 and
# the brush fan reaches about z -0.50.
const BLASTER_MUZZLE_Z := -0.71
const BLASTER_MOUTH_RANGE := Vector2(-0.69, -0.62)
const WHISK_BRUSH_Z := -0.55
const WHISK_BRUSH_RANGE := Vector2(-0.62, -0.40)
const BLASTER_GRIP := Vector3(0.0, -0.17, 0.0)
const WHISK_GRIP := Vector3(0.0, -0.16, 0.0)

var ex


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	ex = game.explorer
	await _settle()
	ex.set_active(true)
	await _frames(2)
	_check(ex != null, "the explorer is present")
	_check(ex.active, "the explorer is active before the prop checks")
	_check_third_person_parts()
	_check_first_person_parts()
	await _check_views_swap()
	_complete()


func _settle() -> void:
	ex.thumb = Vector2.ZERO
	ex.jump_hold = false
	ex.crouch_finger = -1
	for i in 360:
		await physics_frame
		if ex.is_on_floor() and not ex.gliding and ex.velocity.length() < 0.3 and ex.land_timer <= 0.0 and ex.crouch_blend <= 0.0:
			break
	await _frames(10)


func _meshes(root: Node) -> Array:
	var found: Array = []
	for node in root.find_children("*", "MeshInstance3D", true, false):
		found.append(node)
	return found


func _mesh_stats(mesh_node: MeshInstance3D, label: String) -> Dictionary:
	var mesh: Mesh = mesh_node.mesh
	var tris := 0
	var surfaces := mesh.get_surface_count()
	var mats := {}
	var textures := {}
	for s in surfaces:
		var arrays: Array = mesh.surface_get_arrays(s)
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		if idx.size() > 0:
			tris += idx.size() / 3
		else:
			tris += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
		var mat: Material = mesh.surface_get_material(s)
		_check(mat != null, "%s surface %d has a material" % [label, s])
		if mat != null:
			mats[mat.get_instance_id()] = mat
			if mat is BaseMaterial3D:
				var tex: Texture2D = (mat as BaseMaterial3D).albedo_texture
				_check(tex != null, "%s surface %d has an albedo atlas" % [label, s])
				if tex != null:
					textures[tex.get_instance_id()] = tex
					var w := tex.get_width()
					var h := tex.get_height()
					_check(w >= ATLAS_MIN and h >= ATLAS_MIN and w == h, "%s atlas is square and at least %d px (%dx%d)" % [label, ATLAS_MIN, w, h])
	var bounds := mesh.get_aabb()
	return {"tris": tris, "surfaces": surfaces, "mats": mats, "textures": textures, "bounds": bounds}


func _union_bounds(a: AABB, b: AABB) -> AABB:
	return a.merge(b)


func _world_points(mesh_node: MeshInstance3D) -> PackedVector3Array:
	return mesh_node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]


func _min_dist(points: PackedVector3Array, target: Vector3) -> float:
	var best := 9.0
	var local := target
	for p in points:
		var d := Vector3(p.x, p.y, p.z).distance_to(local)
		if d < best:
			best = d
	return best


func _check_third_person_parts() -> void:
	_check(ex.held_blaster_bone != null and ex.held_blaster_bone.bone_name == "hand.R", "the held tool bone rides hand.R")
	if ex.held_blaster_bone == null:
		return
	_check(ex.held_blaster != null and ex.held_blaster.get_parent() == ex.held_blaster_bone, "the held Starbolt is a child of the hand.R bone attachment")
	_check(ex.held_whisk != null and ex.held_whisk.get_parent() == ex.held_blaster_bone, "the held Leafwhisk is a child of the hand.R bone attachment")
	if ex.held_blaster == null or ex.held_whisk == null:
		return
	_check(absf(ex.held_blaster.scale.x - 0.62) < 0.001, "the held Starbolt keeps its 0.62 seat scale (%.3f)" % ex.held_blaster.scale.x)
	_check(absf(ex.held_whisk.scale.x - 0.52) < 0.001, "the held Leafwhisk keeps its 0.52 seat scale (%.3f)" % ex.held_whisk.scale.x)

	var b_meshes := _meshes(ex.held_blaster)
	var w_meshes := _meshes(ex.held_whisk)
	print("QA450 held_blaster_meshes=%d held_whisk_meshes=%d" % [b_meshes.size(), w_meshes.size()])
	_check(b_meshes.size() == 1, "the held Starbolt is one mesh piece (%d)" % b_meshes.size())
	_check(w_meshes.size() == 2, "the held Leafwhisk is body plus IntakeFan, two mesh pieces (%d)" % w_meshes.size())
	if b_meshes.is_empty() or w_meshes.is_empty():
		return
	var b: Dictionary = _mesh_stats(b_meshes[0], "blaster")
	var b_tris: int = b["tris"]
	var b_bounds: AABB = b["bounds"]
	print("QA450 blaster tris=%d surfaces=%d mats=%d atlases=%d bounds=[%.3f..%.3f, %.3f..%.3f, %.3f..%.3f]" % [
		b_tris, b["surfaces"], (b["mats"] as Dictionary).size(), (b["textures"] as Dictionary).size(),
		b_bounds.position.x, b_bounds.end.x, b_bounds.position.y, b_bounds.end.y, b_bounds.position.z, b_bounds.end.z])
	_check(b_tris >= BLASTER_TRIS_MIN and b_tris <= BLASTER_TRIS_MAX, "the Starbolt is %d triangles (range %d-%d)" % [b_tris, BLASTER_TRIS_MIN, BLASTER_TRIS_MAX])
	_check(b["surfaces"] == 1, "the Starbolt is one surface (%d)" % b["surfaces"])
	_check((b["mats"] as Dictionary).size() == 1, "the Starbolt uses one material (%d)" % (b["mats"] as Dictionary).size())
	_check((b["textures"] as Dictionary).size() == 1, "the Starbolt uses one atlas (%d)" % (b["textures"] as Dictionary).size())
	# muzzle geometry at the runtime shot point
	_check(b_bounds.position.z >= BLASTER_MOUTH_RANGE.x and b_bounds.position.z <= BLASTER_MOUTH_RANGE.y,
		"the Starbolt mouth sits at z %.3f (range %.2f to %.2f)" % [b_bounds.position.z, BLASTER_MOUTH_RANGE.x, BLASTER_MOUTH_RANGE.y])
	var b_pts := _world_points(b_meshes[0])
	var axis_gap := _min_dist(b_pts, Vector3(0.0, 0.005, b_bounds.position.z + 0.05))
	var spark_gap := absf(BLASTER_MUZZLE_Z - b_bounds.position.z)
	print("QA450 blaster bore_gap=%.3f spark_to_mouth=%.3f grip_gap=%.3f" % [axis_gap, spark_gap, _min_dist(b_pts, BLASTER_GRIP)])
	_check(spark_gap <= 0.08, "the runtime muzzle spark sits just past the modelled mouth (%.3f m, max 0.08)" % spark_gap)
	_check(axis_gap <= 0.06, "the modelled bore is centred on the shot axis (%.3f m from the axis point, max 0.06)" % axis_gap)
	_check(_min_dist(b_pts, BLASTER_GRIP) <= 0.06, "the Starbolt grip point lies on its handle (%.3f m to the nearest vertex, max 0.06)" % _min_dist(b_pts, BLASTER_GRIP))
	_check(b_bounds.has_point(BLASTER_GRIP), "the Starbolt grip point is inside the model bounds")

	var w_tris := 0
	var w_bounds := AABB()
	var w_mats := {}
	var w_textures := {}
	var fan_found := false
	var first := true
	for node in w_meshes:
		var wi := node as MeshInstance3D
		var stats: Dictionary = _mesh_stats(wi, "whisk")
		w_tris += stats["tris"]
		for id in (stats["mats"] as Dictionary):
			w_mats[id] = true
		for id in (stats["textures"] as Dictionary):
			w_textures[id] = true
		w_bounds = stats["bounds"] if first else _union_bounds(w_bounds, stats["bounds"])
		first = false
		var path := String(ex.held_whisk.get_path_to(wi))
		if path.contains("IntakeFan"):
			fan_found = true
	print("QA450 whisk tris=%d mats=%d atlases=%d bounds=[%.3f..%.3f, %.3f..%.3f, %.3f..%.3f] fan=%s" % [
		w_tris, w_mats.size(), w_textures.size(),
		w_bounds.position.x, w_bounds.end.x, w_bounds.position.y, w_bounds.end.y,
		w_bounds.position.z, w_bounds.end.z, str(fan_found)])
	_check(w_tris >= WHISK_TRIS_MIN and w_tris <= WHISK_TRIS_MAX, "the Leafwhisk is %d triangles (range %d-%d)" % [w_tris, WHISK_TRIS_MIN, WHISK_TRIS_MAX])
	_check(w_mats.size() == 1, "the Leafwhisk uses one material (%d)" % w_mats.size())
	_check(w_textures.size() == 1, "the Leafwhisk uses one atlas (%d)" % w_textures.size())
	_check(fan_found, "the Leafwhisk carries its IntakeFan node")
	_check(ex.whisk.find_child("IntakeFan", true, false) != null, "the first-person Leafwhisk also carries IntakeFan")
	_check(w_bounds.position.z >= WHISK_BRUSH_RANGE.x and w_bounds.position.z <= WHISK_BRUSH_RANGE.y,
		"the Leafwhisk brush reaches z %.3f (range %.2f to %.2f)" % [w_bounds.position.z, WHISK_BRUSH_RANGE.x, WHISK_BRUSH_RANGE.y])
	var w_pts := PackedVector3Array()
	for node in w_meshes:
		w_pts.append_array(_world_points(node as MeshInstance3D))
	var brush_gap := absf(WHISK_BRUSH_Z - w_bounds.position.z)
	print("QA450 whisk brush_gap=%.3f grip_gap=%.3f" % [brush_gap, _min_dist(w_pts, WHISK_GRIP)])
	_check(brush_gap <= 0.09, "the runtime brush point sits just past the Leafwhisk fan (%.3f m, max 0.09)" % brush_gap)
	_check(_min_dist(w_pts, WHISK_GRIP) <= 0.06, "the Leafwhisk grip point lies on its stem (%.3f m to the nearest vertex, max 0.06)" % _min_dist(w_pts, WHISK_GRIP))
	_check(w_bounds.has_point(WHISK_GRIP), "the Leafwhisk grip point is inside the model bounds")


func _check_first_person_parts() -> void:
	_check(ex.blaster != null and ex.blaster.get_parent() == ex.camera, "the first-person Starbolt sits on the eye camera")
	_check(ex.whisk != null and ex.whisk.get_parent() == ex.camera, "the first-person Leafwhisk sits on the eye camera")
	if ex.blaster == null or ex.whisk == null:
		return
	var fp_b: Array = []
	for node in ex.blaster.find_children("*", "MeshInstance3D", true, false):
		if node.name == "MuzzleRing" or (ex.muzzle != null and ex.muzzle.is_ancestor_of(node)):
			continue
		fp_b.append(node)
	var fp_w := _meshes(ex.whisk)
	print("QA450 fp_blaster_meshes=%d fp_whisk_meshes=%d" % [fp_b.size(), fp_w.size()])
	_check(fp_b.size() == 1, "the first-person Starbolt is one mesh piece (%d)" % fp_b.size())
	_check(fp_w.size() == 2, "the first-person Leafwhisk is two mesh pieces (%d)" % fp_w.size())
	var b_stats: Dictionary = _mesh_stats(fp_b[0], "fp blaster")
	var w_tris := 0
	for node in fp_w:
		var stats: Dictionary = _mesh_stats(node as MeshInstance3D, "fp whisk")
		w_tris += stats["tris"]
	_check(b_stats["surfaces"] == 1, "the first-person Starbolt stays one surface (%d)" % b_stats["surfaces"])
	_check(w_tris >= WHISK_TRIS_MIN and w_tris <= WHISK_TRIS_MAX, "the first-person Leafwhisk stays %d triangles" % w_tris)
	# The camera muzzle node drives the first-person shot origin.
	_check(ex.muzzle != null and ex.muzzle.get_parent() == ex.blaster, "the camera muzzle spark is a child of the first-person Starbolt")
	if ex.muzzle != null:
		print("QA450 fp_muzzle=(%.3f,%.3f,%.3f)" % [ex.muzzle.position.x, ex.muzzle.position.y, ex.muzzle.position.z])
		_check(ex.muzzle.position.distance_to(Vector3(0.0, 0.005, -0.71)) <= 0.0001, "the first-person muzzle stays at blaster-local (0, 0.005, -0.71)")


func _check_views_swap() -> void:
	# First person: only the tool in hand shows.
	var e1 = game.explorer
	if not e1.active:
		e1.set_active(true)
	e1.third_person = false
	e1._apply_view()
	await _frames(2)
	_check(is_instance_valid(e1), "the explorer stays valid through the view swap")
	_check(e1.active, "the explorer stays active through the view swap")
	_check(not e1.using_whisk and e1.blaster.visible and not e1.whisk.visible, "in first person the Starbolt view model shows and the Leafwhisk hides")
	e1._switch_tool()
	await _frames(2)
	_check(e1.using_whisk and e1.whisk.visible and not e1.blaster.visible, "after the switch in first person only the Leafwhisk view model shows")
	# Back to third person: only the held tool in the right hand shows.
	e1.third_person = true
	e1._apply_view()
	await _frames(2)
	_check(e1.held_whisk.visible and not e1.held_blaster.visible, "in third person the held Leafwhisk shows and the Starbolt hides")
	e1._switch_tool()
	await _frames(2)
	_check(e1.held_blaster.visible and not e1.held_whisk.visible, "after the switch the held Starbolt shows and the Leafwhisk hides")
	_check(not e1.using_whisk, "the tool switch returns to the Starbolt")
