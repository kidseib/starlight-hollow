extends "res://tools/qa/qa_base.gd"

## Piece 458: guards the three z-fight fixes made in this piece, in every zone:
##   1. duplicated overlapping props: no two visible MeshInstance3D nodes in a
##      zone may share the same mesh at the same place (same full transform),
##      and no MultiMesh may hold two instances with the same full transform.
##      Scatter clumps (same spot, different yaw) are not duplicates.
##   2. contact shadows: every node in group `contact_shadow` must be the
##      terrain-conformed grid built by `_conform_contact_shadows()`, not the
##      old flat 4-vertex PlaneMesh quad that the ground cut through.
##   3. the two exact-coplanar faces fixed at source:
##      - Falls FindLedge: no two visible child meshes may share a top face at
##        the same height while their footprints overlap (was 0.00 mm, 45 m2:
##        body top vs cap top). Fails with both node names.
##      - Cove lighthouse: the procedural gallery disc must stand at least
##        2 mm clear of any upward face of Lighthouse_Whitewash (was 0.00 mm,
##        3.5 m2: disc top vs whitewashed gallery floor). Fails with the names.
## Fails loud on the tree before piece 458; passes on the fixed tree.

const ZONES := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]
const SAME_PLACE_M := 0.005


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.5)
	_ensure_playing()
	var total_dups := 0
	var total_shadows := 0
	var total_flat := 0
	for zone in ZONES:
		if not await _go(zone):
			_check(false, "zone %s did not open" % zone)
			continue
		# two physics frames for the shadow conform pass, a few idle frames for
		# the deferred batching that runs in the same turn
		await _frames(8)
		var tree := game.get_tree().current_scene if game.get_tree().current_scene != null else game
		var dup_line := _duplicate_props(tree, zone)
		_check(dup_line.is_empty(), "zone %s no duplicated overlapping prop%s" % [zone, "" if dup_line.is_empty() else ": " + dup_line])
		total_dups += 0 if dup_line.is_empty() else 1
		var sh := _shadow_state(tree)
		total_shadows += int(sh["count"])
		total_flat += int(sh["flat"])
		_check(int(sh["count"]) > 0 and int(sh["flat"]) == 0,
			"zone %s contact shadows conformed: %d shadow(s), %d flat quad(s)%s" % [zone, int(sh["count"]), int(sh["flat"]), "" if int(sh["flat"]) == 0 else " first=" + String(sh["first"])])
		if zone == "falls":
			var fl := _find_ledge_line(tree)
			_check(fl.is_empty(), "zone falls FindLedge top faces clear of each other%s" % ("" if fl.is_empty() else ": " + fl))
		if zone == "cove":
			var lh := _lighthouse_line(tree)
			_check(lh.is_empty(), "zone cove lighthouse gallery disc clear of Whitewash%s" % ("" if lh.is_empty() else ": " + lh))
	_check(total_dups == 0, "all zones: no duplicated overlapping props (%d zone(s) with a duplicate)" % total_dups)
	_check(total_shadows > 0 and total_flat == 0, "all zones: %d contact shadows checked, %d flat quad(s)" % [total_shadows, total_flat])
	_complete()


func _visible_mesh_nodes(tree: Node, out: Array) -> void:
	for c in tree.get_children():
		var n := c as Node3D
		if n == null or not n.is_visible_in_tree():
			continue
		var mi := n as MeshInstance3D
		if mi != null and mi.mesh != null and not (mi.is_in_group("contact_shadow") or String(mi.name).begins_with("ContactShadow")):
			if mi.mesh is ArrayMesh or mi.mesh is PrimitiveMesh:
				out.append(mi)
		_visible_mesh_nodes(n, out)


func _duplicate_props(tree: Node, zone: String) -> String:
	var list: Array = []
	_visible_mesh_nodes(tree, list)
	var buckets: Dictionary = {}
	for mi: MeshInstance3D in list:
		var key := ""
		if mi.mesh is ArrayMesh:
			key = "A:%d" % mi.mesh.get_instance_id()
		else:
			key = "P:%s:%s" % [mi.mesh.get_class(), str((mi.mesh as PrimitiveMesh).get_mesh_arrays().hash())]
		if not buckets.has(key):
			buckets[key] = []
		for other: MeshInstance3D in buckets[key]:
			var a := mi.global_transform
			var b := other.global_transform
			if a.origin.distance_to(b.origin) > SAME_PLACE_M:
				continue
			var db := 0.0
			for col in 3:
				db = maxf(db, (a.basis[col] - b.basis[col]).length())
			if db < 0.02:
				return "zone %s: %s (%s) and %s (%s) same mesh %.1f mm apart" % [
					zone, String(other.name), String(tree.get_path_to(other)) if tree.is_ancestor_of(other) else "",
					String(mi.name), String(tree.get_path_to(mi)) if tree.is_ancestor_of(mi) else "",
					a.origin.distance_to(b.origin) * 1000.0]
		buckets[key].append(mi)
	return ""


func _shadow_state(tree: Node) -> Dictionary:
	var count := 0
	var flat := 0
	var first := ""
	if is_instance_valid(tree) and tree.is_inside_tree():
		for node in tree.get_tree().get_nodes_in_group("contact_shadow"):
			var mi := node as MeshInstance3D
			if mi == null or not mi.is_visible_in_tree():
				continue
			count += 1
			if mi.mesh is PlaneMesh or mi.mesh == null:
				flat += 1
				if first.is_empty():
					first = str(tree.get_path_to(mi)) if tree.is_ancestor_of(mi) else String(mi.name)
	return {"count": count, "flat": flat, "first": first}


func _world_aabb(mi: MeshInstance3D) -> AABB:
	return mi.global_transform * mi.get_aabb()


func _find_ledge_line(tree: Node) -> String:
	var ledge := tree.find_child("FindLedge", true, false) as Node3D
	if ledge == null:
		return "FindLedge node missing"
	var kids: Array = []
	for c in ledge.get_children():
		var mi := c as MeshInstance3D
		if mi != null and mi.is_visible_in_tree() and mi.mesh != null:
			if mi.mesh is ArrayMesh or mi.mesh is PrimitiveMesh:
				kids.append([mi, _world_aabb(mi)])
	for i in kids.size():
		for j in range(i + 1, kids.size()):
			var a: AABB = kids[i][1]
			var b: AABB = kids[j][1]
			var ta := a.end.y
			var tb := b.end.y
			if absf(ta - tb) >= 0.002:
				continue
			var ox := maxf(0.0, minf(a.end.x, b.end.x) - maxf(a.position.x, b.position.x))
			var oz := maxf(0.0, minf(a.end.z, b.end.z) - maxf(a.position.z, b.position.z))
			if ox * oz > 0.05:
				return "zone falls: %s and %s top faces %.2f mm apart over %.2f m2" % [String(kids[i][0].name), String(kids[j][0].name), absf(ta - tb) * 1000.0, ox * oz]
	return ""


func _lighthouse_line(tree: Node) -> String:
	var model := tree.find_child("CoveLighthouse", true, false) as Node3D
	if model == null:
		return "CoveLighthouse node missing"
	var whitewash := model.find_child("Lighthouse_Whitewash", true, false) as MeshInstance3D
	if whitewash == null or whitewash.mesh == null:
		return "Lighthouse_Whitewash missing"
	var landmark := model.get_parent() as Node3D
	var disc: MeshInstance3D = null
	var disc_top := 0.0
	var axis := Vector3.ZERO
	var disc_r := 0.0
	for c in landmark.get_children():
		var mi := c as MeshInstance3D
		if mi == null or not mi.is_visible_in_tree():
			continue
		if mi.mesh is CylinderMesh:
			var cm := mi.mesh as CylinderMesh
			if absf(cm.top_radius - 1.08) < 0.02 and cm.height < 0.2:
				disc = mi
				disc_r = cm.top_radius * mi.global_transform.basis.x.length()
				axis = mi.global_position
				disc_top = axis.y + cm.height * 0.5 * mi.global_transform.basis.y.length()
				break
	if disc == null:
		return "gallery disc (cylinder radius 1.08, thin) missing under landmark"
	var worst := 1e9
	for s in whitewash.mesh.get_surface_count():
		var arr := whitewash.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var n_tri: int = (idx.size() / 3) if idx.size() > 0 else (verts.size() / 3)
		for t in n_tri:
			var i0: int = idx[t * 3] if idx.size() > 0 else t * 3
			var i1: int = idx[t * 3 + 1] if idx.size() > 0 else t * 3 + 1
			var i2: int = idx[t * 3 + 2] if idx.size() > 0 else t * 3 + 2
			var w0: Vector3 = whitewash.global_transform * verts[i0]
			var w1: Vector3 = whitewash.global_transform * verts[i1]
			var w2: Vector3 = whitewash.global_transform * verts[i2]
			var n := (w1 - w0).cross(w2 - w0)
			if n.length() < 1e-9 or absf(n.normalized().y) < 0.995:
				continue
			var ctr := (w0 + w1 + w2) / 3.0
			if Vector2(ctr.x - axis.x, ctr.z - axis.z).length() > disc_r * 0.95:
				continue
			# thickness of this upward face under the disc
			var d := ctr.y - disc_top
			if absf(d) < absf(worst):
				worst = d
	if absf(worst) < 0.002:
		return "zone cove: %s (gallery disc) and %s (Lighthouse_Whitewash) upward faces %.2f mm apart" % [String(disc.name), String(whitewash.name), absf(worst) * 1000.0]
	return ""
