extends "res://tools/qa/qa_base.gd"

## Piece 466 evidence-only probe for correction 8 of the 465 audit: measure every
## coplanar pair among the visible child meshes of the Words PagePuffStory, with
## the same triangle test and 0.5 mm tolerance as qa_458_flicker.gd but with no
## overlap floor, so the guard-only 37.71 cm2 pair is either reproduced with its
## names and area or shown to be absent. Not guarded and not in the suite.
##
## Run: godot --headless --audio-driver Dummy --path godot \
##   --script res://tools/qa/qa_466_puff_probe.gd


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	_ensure_playing()
	if not await _go("words"):
		_check(false, "the probe opens the Words zone")
		return
	await _frames(8)
	var holder := game.find_child("PagePuffStory", true, false) as Node3D
	if holder == null or not holder.is_visible_in_tree():
		_check(false, "the visible PagePuffStory exists in the Words zone")
		return
	var nodes: Array = []
	_collect(holder, nodes)
	print("V466_PUFF_PROBE nodes=%d" % nodes.size())
	var found := 0
	for i in nodes.size():
		for j in range(i + 1, nodes.size()):
			var a := nodes[i] as MeshInstance3D
			var b := nodes[j] as MeshInstance3D
			var r := _pair_all(_node_tris(a), _node_tris(b), 0.0005)
			if not r.is_empty():
				found += 1
				print("V466_PUFF_PAIR %s vs %s: %.2f mm %.2f cm2 at (%.2f, %.2f, %.2f) tri_a=%d tri_b=%d" % [
					String(a.name), String(b.name), float(r[0]) * 1000.0, float(r[1]) * 10000.0,
					r[2].x, r[2].y, r[2].z, r[3], r[4]])
	print("V466_PUFF_DONE pairs=%d nodes=%d" % [found, nodes.size()])
	_complete()


func _collect(root: Node, out: Array) -> void:
	for c in root.get_children():
		var mi := c as MeshInstance3D
		if mi != null and mi.mesh != null and mi.is_visible_in_tree():
			out.append(mi)
		_collect(c, out)


func _node_tris(mi: MeshInstance3D) -> Array:
	var out: Array = []
	if mi == null or mi.mesh == null:
		return out
	var xf := mi.global_transform
	for s in mi.mesh.get_surface_count():
		var arr := mi.mesh.surface_get_arrays(s)
		if arr.size() == 0 or arr[Mesh.ARRAY_VERTEX] == null:
			continue
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var n_tri: int = (idx.size() / 3) if idx.size() > 0 else (verts.size() / 3)
		for t in n_tri:
			var i0: int = idx[t * 3] if idx.size() > 0 else t * 3
			var i1: int = idx[t * 3 + 1] if idx.size() > 0 else t * 3 + 1
			var i2: int = idx[t * 3 + 2] if idx.size() > 0 else t * 3 + 2
			out.append([xf * verts[i0], xf * verts[i1], xf * verts[i2]])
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


## Largest coplanar overlapping pair over all triangle pairs: [sep_m, area_m2, sample, tris_a, tris_b] or [].
func _pair_all(tris_a: Array, tris_b: Array, tol_m: float) -> Array:
	var best: Array = []
	var best_area := 0.0
	for i in tris_a.size():
		var ta: Array = tris_a[i]
		var na: Vector3 = (ta[1] - ta[0]).cross(ta[2] - ta[0])
		var la := na.length()
		if la < 1e-12:
			continue
		na /= la
		var ab := AABB(ta[0], Vector3.ZERO).expand(ta[1]).expand(ta[2])
		for j in tris_b.size():
			var tb: Array = tris_b[j]
			var nb: Vector3 = (tb[1] - tb[0]).cross(tb[2] - tb[0])
			var lb := nb.length()
			if lb < 1e-12:
				continue
			nb /= lb
			if absf(na.dot(nb)) < 0.995:
				continue
			var bb := AABB(tb[0], Vector3.ZERO).expand(tb[1]).expand(tb[2])
			if ab.position.x > bb.end.x + 1e-5 or bb.position.x > ab.end.x + 1e-5 or ab.position.z > bb.end.z + 1e-5 or bb.position.z > ab.end.z + 1e-5:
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
			if area > best_area:
				best_area = area
				var sample: Vector3 = (ta[0] + ta[1] + ta[2] + tb[0] + tb[1] + tb[2]) / 6.0
				best = [sep, area, sample, tris_a.size(), tris_b.size()]
	return best
