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
##
## Piece 462 adds guards for the authored-GLB and runtime coplanar pairs fixed
## in that piece, with the node names in every failure line:
##   - puzzle stage slabs: no two slab-like cylinders under `<zone>-puzzles`
##     (visible or hidden merged sources) may share a top plane within 2 mm over
##     more than 0.05 m2. The check prints how many slabs it compared. Pairs
##     that live in mutually exclusive toggle groups of the same mechanism
##     (PuzzleNClosed vs PuzzleNOpen vs PuzzleNStep*) are not compared, because
##     they are never shown together.
##   - title panels: TitleFrame and TitlePlate quads must sit at least 15 mm apart
##     along their billboard normal (QuadMesh.center_offset.z).
##   - island arch: arch root is at least 3 mm above the Walkable base, and the
##     ArchStone, ArchMoss, ArchCopper, ArchWoodLight and ArchLantern surfaces
##     have no coplanar overlapping triangles within 0.5 mm.
##   - Cove lighthouse: Lighthouse_Cove_stone vs Lighthouse_Wet_slate and
##     Lighthouse_Warm_window have no coplanar overlapping triangles within 0.5 mm.
##   - Cove SortingHollow: its stone base column vs the lesson's StaticBatch1 has
##     no coplanar overlapping triangles within 0.5 mm.
##   - treasure chest: body vs lock within 0.5 mm.
##   - Hollow MoonObservatory: MoonStoneDark vs MoonStone within 0.5 mm.
##   - Hollow wishing lanterns: visible child mesh pairs (including StaticBatch0
##     vs StaticBatch1) within 0.5 mm.

const ZONES := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]
const SAME_PLACE_M := 0.005
const COPLANAR_TOL_M := 0.0005
const MIN_OVERLAP_M2 := 0.00002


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
		var slab := _puzzle_slabs_line(tree, zone)
		var slab_line: String = slab["line"]
		_check(slab_line.is_empty(), "zone %s puzzle stage slabs clear of each other (%d compared)%s" % [zone, int(slab["compared"]), "" if slab_line.is_empty() else ": " + slab_line])
		var title_line := _title_layers_line(tree)
		_check(title_line.is_empty(), "zone %s title layers clear in depth%s" % [zone, "" if title_line.is_empty() else ": " + title_line])
		var arch_line := _arch_line(tree)
		_check(arch_line.is_empty(), "zone %s island arch clear of terrain and itself%s" % [zone, "" if arch_line.is_empty() else ": " + arch_line])
		var chest_line := _chest_line(tree)
		_check(chest_line.is_empty(), "zone %s treasure chest body and lock clear%s" % [zone, "" if chest_line.is_empty() else ": " + chest_line])
		if zone == "falls":
			var fl := _find_ledge_line(tree)
			_check(fl.is_empty(), "zone falls FindLedge top faces clear of each other%s" % ("" if fl.is_empty() else ": " + fl))
			var wp := _named_children_pairs_line(tree, "WindPerch", COPLANAR_TOL_M, "WindPerch")
			_check(wp.is_empty(), "zone falls WindPerch faces clear of each other%s" % ("" if wp.is_empty() else ": " + wp))
			var wc := _named_children_pairs_line(tree, "WindColumn", COPLANAR_TOL_M, "WindColumn")
			_check(wc.is_empty(), "zone falls WindColumn faces clear of each other%s" % ("" if wc.is_empty() else ": " + wc))
			var ls := _named_children_pairs_line(tree, "LedgeShelf", COPLANAR_TOL_M, "LedgeShelf")
			_check(ls.is_empty(), "zone falls LedgeShelf faces clear of each other%s" % ("" if ls.is_empty() else ": " + ls))
			var cw := _named_children_pairs_line(tree, "CountingWheel", COPLANAR_TOL_M, "CountingWheel", 0.0025)
			_check(cw.is_empty(), "zone falls CountingWheel planks and plaques clear of each other%s" % ("" if cw.is_empty() else ": " + cw))
			var rotor := _rotor_line(tree)
			_check(rotor.is_empty(), "zone falls mill wheel paddle and divider faces clear%s" % ("" if rotor.is_empty() else ": " + rotor))
		if zone == "grove":
			var pp := _pad_vs_walkable_line(tree, "PopPad0")
			_check(pp.is_empty(), "zone grove PopPad0 base clear of Walkable%s" % ("" if pp.is_empty() else ": " + pp))
			var qt := _named_children_pairs_line(tree, "QuestTarget", COPLANAR_TOL_M, "QuestTarget")
			_check(qt.is_empty(), "zone grove QuestTarget faces clear of each other%s" % ("" if qt.is_empty() else ": " + qt))
		if zone == "peaks":
			var br := _peaks_bridge_line(tree)
			_check(br.is_empty(), "zone peaks measure bridge faces clear of each other%s" % ("" if br.is_empty() else ": " + br))
			var bs := _peaks_bridge_slab_line(tree)
			_check(bs.is_empty(), "zone peaks measure bridge clear of puzzle stage slabs%s" % ("" if bs.is_empty() else ": " + bs))
		if zone == "words":
			var ss := _storysong_line(tree)
			_check(ss.is_empty(), "zone words StorysongStage oak and gold faces clear%s" % ("" if ss.is_empty() else ": " + ss))
			var sp := _story_page_line(tree)
			_check(sp.is_empty(), "zone words story page halves clear of each other%s" % ("" if sp.is_empty() else ": " + sp))
			var pf := _named_children_pairs_line(tree, "PagePuffStory", COPLANAR_TOL_M, "PagePuffStory", 0.004)
			_check(pf.is_empty(), "zone words PagePuffStory faces clear of each other%s" % ("" if pf.is_empty() else ": " + pf))
		if zone == "cove":
			var lh := _lighthouse_line(tree)
			_check(lh.is_empty(), "zone cove lighthouse gallery disc clear of Whitewash%s" % ("" if lh.is_empty() else ": " + lh))
			var lh_pairs := _lighthouse_pairs_line(tree)
			_check(lh_pairs.is_empty(), "zone cove lighthouse stone/slate/window faces clear%s" % ("" if lh_pairs.is_empty() else ": " + lh_pairs))
			var sort_line := _sorting_line(tree)
			_check(sort_line.is_empty(), "zone cove SortingHollow base clear of batched mesh%s" % ("" if sort_line.is_empty() else ": " + sort_line))
		if zone == "hollow":
			var moon_line := _moon_line(tree)
			_check(moon_line.is_empty(), "zone hollow MoonObservatory dark vs stone faces clear%s" % ("" if moon_line.is_empty() else ": " + moon_line))
			var wish_line := _wishing_line(tree)
			_check(wish_line.is_empty(), "zone hollow wishing lantern faces clear%s" % ("" if wish_line.is_empty() else ": " + wish_line))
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


# ---------- 462 helpers ------------------------------------------------------

func _surface_tris(mi: MeshInstance3D, s: int, xf: Transform3D) -> Array:
	var out: Array = []
	var arr := mi.mesh.surface_get_arrays(s)
	if arr.size() == 0 or arr[Mesh.ARRAY_VERTEX] == null:
		return out
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var n_tri: int = (idx.size() / 3) if idx.size() > 0 else (verts.size() / 3)
	for t in n_tri:
		var i0: int = idx[t * 3] if idx.size() > 0 else t * 3
		var i1: int = idx[t * 3 + 1] if idx.size() > 0 else t * 3 + 1
		var i2: int = idx[t * 3 + 2] if idx.size() > 0 else t * 3 + 2
		out.append([xf * verts[i0], xf * verts[i1], xf * verts[i2]])
	return out


func _node_tris(mi: MeshInstance3D) -> Array:
	var out: Array = []
	if mi == null or mi.mesh == null:
		return out
	var xf := mi.global_transform
	for s in mi.mesh.get_surface_count():
		out.append_array(_surface_tris(mi, s, xf))
	return out


func _mesh_surface_tris(mi: MeshInstance3D, mat_name: String) -> Array:
	var out: Array = []
	if mi == null or mi.mesh == null:
		return out
	var xf := mi.global_transform
	for s in mi.mesh.get_surface_count():
		var mat = mi.get_active_material(s)
		if mat == null:
			mat = mi.mesh.surface_get_material(s)
		if mat == null or String(mat.resource_name) != mat_name:
			continue
		out.append_array(_surface_tris(mi, s, xf))
	return out


func _tri_area2_2d(a: Vector2, b: Vector2, c: Vector2) -> float:
	return 0.5 * ((b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x))


func _clip_area_2d(A: Array, B: Array) -> float:
	if _tri_area2_2d(B[0], B[1], B[2]) < 0.0:
		B = [B[0], B[2], B[1]]
	var out_pts: Array = [A[0], A[1], A[2]]
	for i in 3:
		if out_pts.is_empty():
			return 0.0
		var p1: Vector2 = B[i]
		var p2: Vector2 = B[(i + 1) % 3]
		var ex := p2.x - p1.x
		var ey := p2.y - p1.y
		var inp := out_pts
		out_pts = []
		for j in inp.size():
			var cur: Vector2 = inp[j]
			var prv: Vector2 = inp[(j - 1 + inp.size()) % inp.size()]
			var dc := ex * (cur.y - p1.y) - ey * (cur.x - p1.x)
			var dp := ex * (prv.y - p1.y) - ey * (prv.x - p1.x)
			if dc >= 0.0:
				if dp < 0.0:
					var t := dp / (dp - dc)
					out_pts.append(prv + (cur - prv) * t)
				out_pts.append(cur)
			elif dp >= 0.0:
				var t := dp / (dp - dc)
				out_pts.append(prv + (cur - prv) * t)
	var area := 0.0
	for i in out_pts.size():
		var a: Vector2 = out_pts[i]
		var b: Vector2 = out_pts[(i + 1) % out_pts.size()]
		area += a.x * b.y - b.x * a.y
	return absf(area) * 0.5


## First coplanar / near-coplanar overlapping triangle pair between two triangle
## lists, as a failure line with both object names, or "" when clear.
func _coplanar_pair(tris_a: Array, tris_b: Array, tol_m: float, label: String) -> String:
	return _coplanar_pair_min(tris_a, tris_b, tol_m, label, MIN_OVERLAP_M2)


func _coplanar_pair_min(tris_a: Array, tris_b: Array, tol_m: float, label: String, min_area: float) -> String:
	if tris_a.is_empty() or tris_b.is_empty():
		return ""
	var same := is_same(tris_a, tris_b)
	const CELL := 0.75
	var b_prep: Array = []
	var cells: Dictionary = {}
	var big: Array = []
	for j in tris_b.size():
		var tb: Array = tris_b[j]
		var n: Vector3 = (tb[1] - tb[0]).cross(tb[2] - tb[0])
		var ln := n.length()
		if ln < 1e-12:
			continue
		n /= ln
		var bb := AABB(tb[0], Vector3.ZERO).expand(tb[1]).expand(tb[2])
		var idx := b_prep.size()
		b_prep.append([tb, n, bb])
		var x0 := int(floor(bb.position.x / CELL))
		var x1 := int(floor(bb.end.x / CELL))
		var z0 := int(floor(bb.position.z / CELL))
		var z1 := int(floor(bb.end.z / CELL))
		if (x1 - x0 + 1) * (z1 - z0 + 1) > 9:
			big.append(idx)
		else:
			for cx in range(x0, x1 + 1):
				for cz in range(z0, z1 + 1):
					var key := Vector2i(cx, cz)
					if not cells.has(key):
						cells[key] = []
					cells[key].append(idx)
	for i in tris_a.size():
		var ta: Array = tris_a[i]
		var na: Vector3 = (ta[1] - ta[0]).cross(ta[2] - ta[0])
		var la := na.length()
		if la < 1e-12:
			continue
		na /= la
		var ab := AABB(ta[0], Vector3.ZERO).expand(ta[1]).expand(ta[2])
		var x0 := int(floor(ab.position.x / CELL))
		var x1 := int(floor(ab.end.x / CELL))
		var z0 := int(floor(ab.position.z / CELL))
		var z1 := int(floor(ab.end.z / CELL))
		var cand: Array = []
		if (x1 - x0 + 1) * (z1 - z0 + 1) > 9:
			for j in b_prep.size():
				cand.append(j)
		else:
			for cx in range(x0, x1 + 1):
				for cz in range(z0, z1 + 1):
					var key := Vector2i(cx, cz)
					if cells.has(key):
						cand.append_array(cells[key])
			cand.append_array(big)
		var seen: Dictionary = {}
		for j in cand:
			if same and j <= i:
				continue
			if seen.has(j):
				continue
			seen[j] = true
			var eb: Array = b_prep[j]
			var tb: Array = eb[0]
			var nb: Vector3 = eb[1]
			var bb: AABB = eb[2]
			if ab.position.x > bb.end.x + 1e-5 or bb.position.x > ab.end.x + 1e-5 or ab.position.z > bb.end.z + 1e-5 or bb.position.z > ab.end.z + 1e-5:
				continue
			if absf(na.dot(nb)) < 0.995:
				continue
			var sep := maxf(absf(na.dot(tb[0] - ta[0])), absf(nb.dot(ta[0] - tb[0])))
			if sep > tol_m:
				continue
			var ref := Vector3(0, 0, 1) if absf(na.z) < 0.9 else Vector3(1, 0, 0)
			var u := na.cross(ref).normalized()
			var v := na.cross(u)
			var pa: Array = []
			var pb: Array = []
			for k in 3:
				var qa: Vector3 = ta[k] - ta[0]
				var qb: Vector3 = tb[k] - ta[0]
				pa.append(Vector2(qa.dot(u), qa.dot(v)))
				pb.append(Vector2(qb.dot(u), qb.dot(v)))
			var area := _clip_area_2d(pa, pb)
			if area >= min_area:
				var sample: Vector3 = (ta[0] + ta[1] + ta[2] + tb[0] + tb[1] + tb[2]) / 6.0
				return "%s: coplanar faces %.2f mm apart over %.2f cm2 at (%.2f, %.2f, %.2f)" % [label, sep * 1000.0, area * 10000.0, sample.x, sample.y, sample.z]
	return ""


## 486: the Puzzle* toggle group a slab sits in ("Puzzle1Closed", "Puzzle1Open",
## "Puzzle1Step2", ...), or "" when it is not under one.
func _puzzle_toggle_of(node: Node, stage: Node) -> String:
	var n: Node = node
	while n != null and n != stage:
		var s := String(n.name)
		if s.begins_with("Puzzle"):
			return s
		n = n.get_parent()
	return ""


## 486: the mechanism number of a Puzzle* toggle group name ("Puzzle1Closed"
## -> "1"), or "" when the name has no number.
func _puzzle_mechanism_of(toggle: String) -> String:
	if not toggle.begins_with("Puzzle"):
		return ""
	var out := ""
	for i in range(6, toggle.length()):
		var ch := toggle[i]
		if ch >= "0" and ch <= "9":
			out += ch
		else:
			break
	return out


func _puzzle_slabs_line(tree: Node, zone: String) -> Dictionary:
	var stage := tree.find_child("%s-puzzles" % zone, true, false) as Node3D
	if stage == null:
		return {"line": "", "compared": 0}
	# 462: on the fixed tree the replaced slabs carry meta "stage_slab"; check
	# only those so authored stage art (gate stones, tables) is not misread as a
	# slab. 486: piece 483 hides the merged slab sources with the rest of the
	# stage art, so this reads the slab geometry whether the node is visible or
	# hidden, like the Peaks bridge-vs-slab check reads hidden slab holders. On
	# a tree before the fix no slab has the meta, so fall back to the visible
	# geometric filter and catch the stacked replacement slabs.
	var marked: Array = []
	for node in stage.find_children("*", "Node3D", true, false):
		var holder := node as Node3D
		if holder != null and holder.has_meta("stage_slab"):
			var self_mi := holder as MeshInstance3D
			if self_mi != null and self_mi.mesh != null:
				marked.append(self_mi)
			for c in holder.find_children("*", "MeshInstance3D", true, false):
				var cm := c as MeshInstance3D
				if cm != null and cm.mesh != null:
					marked.append(cm)
	var candidates: Array = marked
	var require_visible := false
	if candidates.is_empty():
		for node in stage.find_children("*", "MeshInstance3D", true, false):
			candidates.append(node)
		require_visible = true
	var slabs: Array = []
	for node in candidates:
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		if require_visible and not mi.is_visible_in_tree():
			continue
		if not (mi.mesh is ArrayMesh or mi.mesh is PrimitiveMesh):
			continue
		var box := mi.global_transform * mi.get_aabb()
		var width := maxf(box.size.x, box.size.z)
		if box.size.y > 0.8 or width < 1.6 or width > 9.0:
			continue
		if minf(box.size.x, box.size.z) / maxf(0.001, width) < 0.65:
			continue
		var e := {"mi": mi, "box": box, "cyl": false, "cx": box.position.x + box.size.x * 0.5, "cz": box.position.z + box.size.z * 0.5, "r": width * 0.5, "top": box.end.y, "toggle": _puzzle_toggle_of(mi, stage)}
		if mi.mesh is CylinderMesh:
			# A round slab under a rotated/scaled stage parent has a misleading
			# world AABB; read its true world centre, radius and top face instead.
			var cm2 := mi.mesh as CylinderMesh
			var cw: Vector3 = mi.global_transform * Vector3.ZERO
			var tw: Vector3 = mi.global_transform * Vector3(0, cm2.height * 0.5, 0)
			var sc := maxf(mi.global_transform.basis.x.length(), mi.global_transform.basis.z.length())
			e["cyl"] = true
			e["cx"] = cw.x
			e["cz"] = cw.z
			e["r"] = maxf(cm2.top_radius, cm2.bottom_radius) * sc
			e["top"] = tw.y
		slabs.append(e)
	for i in slabs.size():
		for j in range(i + 1, slabs.size()):
			var a: Dictionary = slabs[i]
			var b: Dictionary = slabs[j]
			var toggle_a: String = a["toggle"]
			var toggle_b: String = b["toggle"]
			if toggle_a != toggle_b:
				var mech_a := _puzzle_mechanism_of(toggle_a)
				var mech_b := _puzzle_mechanism_of(toggle_b)
				if not mech_a.is_empty() and mech_a == mech_b:
					continue
			if absf(float(a["top"]) - float(b["top"])) >= 0.002:
				continue
			var dist := Vector2(float(a["cx"]) - float(b["cx"]), float(a["cz"]) - float(b["cz"])).length()
			if a["cyl"] and b["cyl"]:
				if dist >= float(a["r"]) + float(b["r"]) - 0.02:
					continue
			else:
				var ba: AABB = a["box"]
				var bb: AABB = b["box"]
				var bx := maxf(0.0, minf(ba.end.x, bb.end.x) - maxf(ba.position.x, bb.position.x))
				var bz := maxf(0.0, minf(ba.end.z, bb.end.z) - maxf(ba.position.z, bb.position.z))
				if bx * bz <= 0.05:
					continue
			var ba2: AABB = a["box"]
			var bb2: AABB = b["box"]
			var ox := maxf(0.0, minf(ba2.end.x, bb2.end.x) - maxf(ba2.position.x, bb2.position.x))
			var oz := maxf(0.0, minf(ba2.end.z, bb2.end.z) - maxf(ba2.position.z, bb2.position.z))
			return {"line": "%s and %s slab tops %.2f mm apart over %.2f m2 (discs %.2f m apart, r %.2f + %.2f)" % [String((a["mi"] as MeshInstance3D).name), String((b["mi"] as MeshInstance3D).name), absf(float(a["top"]) - float(b["top"])) * 1000.0, maxf(ox * oz, 0.0001), dist, float(a["r"]), float(b["r"])], "compared": slabs.size()}
	return {"line": "", "compared": slabs.size()}


func _title_layers_line(tree: Node) -> String:
	for node in tree.find_children("*", "Node3D", true, false):
		var arch := node as Node3D
		if arch == null or not arch.has_meta("title_plate"):
			continue
		var plate := arch.get_meta("title_plate") as MeshInstance3D
		if plate == null or not (plate.mesh is QuadMesh) or not plate.is_visible_in_tree():
			continue
		var plate_off: float = (plate.mesh as QuadMesh).center_offset.z
		# 515: the arch sign must depth-test every layer (title, frame, plate); a
		# sign with depth testing off draws over trees and walls in front of it.
		var plate_mat := plate.material_override as StandardMaterial3D
		if plate_mat != null and plate_mat.no_depth_test:
			return "TitlePlate disables depth test in %s (515: signs must depth-test)" % String(arch.name)
		var title_label := arch.get_meta("title_label", null) as Label3D
		if title_label != null and title_label.no_depth_test:
			return "arch title disables depth test in %s (515: signs must depth-test)" % String(arch.name)
		var frames: Array = []
		for c in arch.get_children():
			if c == plate:
				continue
			var fr := c as MeshInstance3D
			if fr == null or not (fr.mesh is QuadMesh) or not fr.is_visible_in_tree():
				continue
			var mo := fr.material_override as StandardMaterial3D
			if mo == null or mo.billboard_mode == BaseMaterial3D.BILLBOARD_DISABLED:
				continue
			if mo.no_depth_test:
				return "%s disables depth test in %s (515: signs must depth-test)" % [String(fr.name), String(arch.name)]
			frames.append(fr)
		if frames.is_empty():
			return "TitlePlate has no TitleFrame quad sibling in %s" % String(arch.name)
		for i in frames.size():
			var fi: MeshInstance3D = frames[i]
			var oi: float = (fi.mesh as QuadMesh).center_offset.z
			if absf(plate_off - oi) < 0.015:
				return "%s (%.1f mm) and TitlePlate (%.1f mm) quad planes %.2f mm apart in depth" % [String(fi.name), oi * 1000.0, plate_off * 1000.0, absf(plate_off - oi) * 1000.0]
			for j in range(i + 1, frames.size()):
				var fj: MeshInstance3D = frames[j]
				var oj: float = (fj.mesh as QuadMesh).center_offset.z
				if absf(oi - oj) < 0.015:
					return "%s (%.1f mm) and %s (%.1f mm) quad planes %.2f mm apart in depth" % [String(fi.name), oi * 1000.0, String(fj.name), oj * 1000.0, absf(oi - oj) * 1000.0]
	return ""


func _arch_line(tree: Node) -> String:
	var holder := tree.find_child("island-arch", true, false) as Node3D
	if holder == null:
		return ""
	if holder.position.y < 0.003:
		return "IslandArch arch root is %.2f mm above the Walkable base (needs >= 3 mm)" % [holder.position.y * 1000.0]
	var arch := holder.find_child("IslandArch", true, false) as MeshInstance3D
	if arch == null or arch.mesh == null:
		return "IslandArch mesh missing under island-arch"
	var stone := _mesh_surface_tris(arch, "ArchStone")
	var line := _coplanar_pair(stone, stone, COPLANAR_TOL_M, "IslandArch ArchStone vs ArchStone")
	if not line.is_empty():
		return line
	line = _coplanar_pair(stone, _mesh_surface_tris(arch, "ArchMoss"), COPLANAR_TOL_M, "IslandArch ArchStone vs ArchMoss")
	if not line.is_empty():
		return line
	var copper := _mesh_surface_tris(arch, "ArchCopper")
	line = _coplanar_pair(copper, _mesh_surface_tris(arch, "ArchWoodLight"), COPLANAR_TOL_M, "IslandArch ArchCopper vs ArchWoodLight")
	if not line.is_empty():
		return line
	return _coplanar_pair(copper, _mesh_surface_tris(arch, "ArchLantern"), COPLANAR_TOL_M, "IslandArch ArchCopper vs ArchLantern")


func _lighthouse_pairs_line(tree: Node) -> String:
	var model := tree.find_child("CoveLighthouse", true, false) as Node3D
	if model == null:
		return "CoveLighthouse node missing"
	var stone := model.find_child("Lighthouse_Cove_stone", true, false) as MeshInstance3D
	var slate := model.find_child("Lighthouse_Wet_slate", true, false) as MeshInstance3D
	var glass := model.find_child("Lighthouse_Warm_window", true, false) as MeshInstance3D
	var line := _coplanar_pair(_node_tris(stone), _node_tris(slate), COPLANAR_TOL_M, "Lighthouse_Cove_stone vs Lighthouse_Wet_slate")
	if line.is_empty():
		line = _coplanar_pair(_node_tris(stone), _node_tris(glass), COPLANAR_TOL_M, "Lighthouse_Cove_stone vs Lighthouse_Warm_window")
	return line


func _sorting_line(tree: Node) -> String:
	for node in tree.find_children("SortingHollow", "Node3D", true, false):
		var fixture := node as Node3D
		if fixture == null:
			continue
		if fixture.position.y < 0.003:
			return "SortingHollow fixture base is %.2f mm above the lesson StaticBatch1 plane (needs >= 3 mm) under %s" % [fixture.position.y * 1000.0, String(fixture.get_parent().name)]
		if not fixture.is_visible_in_tree():
			continue
		var lesson := fixture.get_parent()
		if lesson == null:
			continue
		var batch := lesson.get_node_or_null("StaticBatch1") as MeshInstance3D
		if batch == null or not batch.is_visible_in_tree():
			continue
		for c in fixture.get_children():
			var mi := c as MeshInstance3D
			if mi == null or mi.mesh == null or not mi.is_visible_in_tree():
				continue
			var box := mi.global_transform * mi.get_aabb()
			var w := maxf(box.size.x, box.size.z)
			if w < 1.4 or w > 1.6:
				continue
			var line := _coplanar_pair(_node_tris(mi), _node_tris(batch), COPLANAR_TOL_M, "SortingHollow %s vs StaticBatch1" % String(mi.name))
			if not line.is_empty():
				return line
	return ""


func _chest_line(tree: Node) -> String:
	var chest := tree.find_child("treasure_chest", true, false) as Node3D
	if chest == null:
		return ""
	var body := chest.find_child("body", true, false) as MeshInstance3D
	var lock := chest.find_child("lock", true, false) as MeshInstance3D
	if body == null or lock == null:
		return "treasure_chest body/lock node missing"
	return _coplanar_pair(_node_tris(body), _node_tris(lock), COPLANAR_TOL_M, "treasure_chest body vs lock")


func _moon_line(tree: Node) -> String:
	var mi := tree.find_child("MoonObservatory", true, false) as MeshInstance3D
	if mi == null or mi.mesh == null:
		return ""
	return _coplanar_pair(_mesh_surface_tris(mi, "MoonStoneDark"), _mesh_surface_tris(mi, "MoonStone"), COPLANAR_TOL_M, "MoonObservatory MoonStoneDark vs MoonStone")


func _wishing_line(tree: Node) -> String:
	for node in tree.find_children("wishing_lantern", "Node3D", true, false):
		var holder := node as Node3D
		if holder == null or not holder.is_visible_in_tree():
			continue
		var parts: Array = []
		for c in holder.get_children():
			var mi := c as MeshInstance3D
			if mi != null and mi.mesh != null and mi.is_visible_in_tree():
				parts.append(mi)
		for i in parts.size():
			for j in range(i + 1, parts.size()):
				var line := _coplanar_pair(_node_tris(parts[i]), _node_tris(parts[j]), COPLANAR_TOL_M, "wishing_lantern %s vs %s" % [String((parts[i] as MeshInstance3D).name), String((parts[j] as MeshInstance3D).name)])
				if not line.is_empty():
					return line
	return ""


# ---------- 464 helpers ------------------------------------------------------

func _collect_mesh_nodes(root: Node, out: Array) -> void:
	for c in root.get_children():
		var mi := c as MeshInstance3D
		if mi != null and mi.mesh != null and mi.is_visible_in_tree() and not (mi.is_in_group("contact_shadow") or String(mi.name).begins_with("ContactShadow")):
			out.append(mi)
		_collect_mesh_nodes(c, out)


func _all_tris(nodes: Array) -> Array:
	var out: Array = []
	for mi: MeshInstance3D in nodes:
		out.append_array(_node_tris(mi))
	return out


func _pairs_line(nodes: Array, tol: float, label: String) -> String:
	for i in nodes.size():
		for j in range(i + 1, nodes.size()):
			var a := nodes[i] as MeshInstance3D
			var b := nodes[j] as MeshInstance3D
			var line := _coplanar_pair(_node_tris(a), _node_tris(b), tol, "%s %s and %s" % [label, String(a.name), String(b.name)])
			if not line.is_empty():
				return line
	return ""


## Same as _pairs_line but only reports an overlap at least `min_area_m2`.
func _pairs_line_min(nodes: Array, tol: float, label: String, min_area_m2: float) -> String:
	for i in nodes.size():
		for j in range(i + 1, nodes.size()):
			var a := nodes[i] as MeshInstance3D
			var b := nodes[j] as MeshInstance3D
			var line := _coplanar_pair_min(_node_tris(a), _node_tris(b), tol, "%s %s and %s" % [label, String(a.name), String(b.name)], min_area_m2)
			if not line.is_empty():
				return line
	return ""


func _named_children_pairs_line(tree: Node, node_name: String, tol: float, label: String, min_area_m2 := 0.0) -> String:
	var holder := tree.find_child(node_name, true, false) as Node3D
	if holder == null or not holder.is_visible_in_tree():
		return ""
	var nodes: Array = []
	_collect_mesh_nodes(holder, nodes)
	if min_area_m2 > 0.0:
		return _pairs_line_min(nodes, tol, label, min_area_m2)
	return _pairs_line(nodes, tol, label)


func _named_direct_children_pairs_line(tree: Node, node_name: String, tol: float, label: String) -> String:
	var holder := tree.find_child(node_name, true, false) as Node3D
	if holder == null or not holder.is_visible_in_tree():
		return ""
	var nodes: Array = []
	for c in holder.get_children():
		var mi := c as MeshInstance3D
		if mi != null and mi.mesh != null and mi.is_visible_in_tree():
			nodes.append(mi)
	return _pairs_line(nodes, tol, label)


func _rotor_line(tree: Node) -> String:
	var holder := tree.find_child("WheelRotor", true, false) as Node3D
	if holder == null or not holder.is_visible_in_tree():
		return ""
	var oak := holder.find_child("Rotor_Mill_oak", true, false) as MeshInstance3D
	var paddle := holder.find_child("Rotor_Sawn_paddle", true, false) as MeshInstance3D
	if oak == null or paddle == null:
		return ""
	return _coplanar_pair(_node_tris(oak), _node_tris(paddle), COPLANAR_TOL_M, "WheelRotor Rotor_Mill_oak and Rotor_Sawn_paddle")


func _pad_vs_walkable_line(tree: Node, pad_name: String) -> String:
	var pad := tree.find_child(pad_name, true, false) as Node3D
	if pad == null or not pad.is_visible_in_tree():
		return ""
	# Only the current zone's ground is visible; earlier Walkable nodes belong
	# to zones that are hidden right now.
	var walk: MeshInstance3D = null
	for c in tree.find_children("Walkable", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi != null and mi.mesh != null and mi.is_visible_in_tree():
			walk = mi
			break
	if walk == null:
		return ""
	var nodes: Array = []
	_collect_mesh_nodes(pad, nodes)
	if nodes.is_empty():
		return ""
	# 464: the pad base sat on the ground at 0.02 mm; the fix lifts the base
	# 4 mm, so a 1 mm near-coplanar tolerance catches the old stack and clears
	# the new one.
	return _coplanar_pair_min(_all_tris(nodes), _node_tris(walk), 0.001, "%s vs Walkable" % pad_name, 0.01)


func _peaks_bridge_line(tree: Node) -> String:
	var stage := tree.find_child("peaks-puzzles", true, false) as Node3D
	if stage == null:
		return ""
	var closed: Node3D = null
	for c in stage.find_children("Puzzle0Closed", "Node3D", true, false):
		var n := c as Node3D
		if n != null and n.is_visible_in_tree():
			closed = n
			break
	if closed == null:
		return ""
	var nodes: Array = []
	for c in closed.find_children("measure-bridge-static*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi != null and mi.mesh != null and mi.is_visible_in_tree():
			nodes.append(mi)
	return _pairs_line(nodes, COPLANAR_TOL_M, "measure bridge")


func _peaks_bridge_slab_line(tree: Node) -> String:
	var stage := tree.find_child("peaks-puzzles", true, false) as Node3D
	if stage == null:
		return ""
	var closed: Node3D = null
	for c in stage.find_children("Puzzle0Closed", "Node3D", true, false):
		var n := c as Node3D
		if n != null and n.is_visible_in_tree():
			closed = n
			break
	if closed == null:
		return ""
	var static3: MeshInstance3D = null
	for c in closed.find_children("measure-bridge-static3", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi != null and mi.mesh != null and mi.is_visible_in_tree():
			static3 = mi
			break
	if static3 == null:
		return ""
	var slabs: Array = []
	for node in closed.find_children("*", "Node3D", true, false):
		var holder := node as Node3D
		if holder == null or not holder.has_meta("stage_slab"):
			continue
		var self_mi := holder as MeshInstance3D
		if self_mi != null and self_mi.mesh != null:
			slabs.append(self_mi)
		for c in holder.find_children("*", "MeshInstance3D", true, false):
			var cm := c as MeshInstance3D
			if cm != null and cm.mesh != null:
				slabs.append(cm)
	for slab_mi: MeshInstance3D in slabs:
		# 464: the slab top sat 0.97 mm from the bridge wood plane; the fix
		# lifts every slab 4 mm, so the guard needs a 1.5 mm near-coplanar margin.
		var line := _coplanar_pair(_node_tris(slab_mi), _node_tris(static3), 0.0015, "measure-bridge stage slab %s vs measure-bridge-static3" % String(slab_mi.name))
		if not line.is_empty():
			return line
	return ""


func _storysong_line(tree: Node) -> String:
	var oak := tree.find_child("Stage_Stage_oak", true, false) as MeshInstance3D
	var gold := tree.find_child("Stage_Story_gold", true, false) as MeshInstance3D
	if oak == null or gold == null or not oak.is_visible_in_tree():
		return ""
	return _coplanar_pair(_node_tris(oak), _node_tris(gold), COPLANAR_TOL_M, "StorysongStage Stage_Stage_oak vs Stage_Story_gold")


func _story_page_line(tree: Node) -> String:
	for node in tree.find_children("story_page", "Node3D", true, false):
		var holder := node as Node3D
		if holder == null or not holder.is_visible_in_tree():
			continue
		var nodes: Array = []
		for c in holder.get_children():
			var mi := c as MeshInstance3D
			if mi != null and mi.mesh != null and mi.is_visible_in_tree():
				nodes.append(mi)
		var line := _pairs_line(nodes, COPLANAR_TOL_M, "story_page")
		if not line.is_empty():
			return line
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
