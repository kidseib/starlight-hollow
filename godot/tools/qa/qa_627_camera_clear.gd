extends "res://tools/qa/qa_base.gd"

## Piece 627: the chase camera at three hub places nobody has proven:
##   1. bridge_gate  the lowered pond-bridge far-bank gate (PondBridgeRead, 621)
##   2. market_lane  the market lantern spire: its banner and hanging lantern
##   3. cove_arch    the Cove portal arch on the worn path to the Cove sign
##
## For each place a ground grid (0.4 m, radius 5 m) is walked with the game's
## own chase camera: 16 yaws, 7 pitches (0.9 up to 0.9 down, the full orbit
## range). A pose is:
##   INSIDE   the settled camera is within 0.05 m of the place's drawn mesh and
##            a 6-ray parity test counts it inside on 5 or 6 rays;
##   BEHIND   the straight line from the settled camera to the head crosses the
##            place's mesh (the object sits between camera and child);
##   HEAD     the child's own head (feet + 1.45 m) is within 0.24 m of the mesh
##            (the sphere cast starts in contact and reports no hit).
## CAM627 lines are the checks; D627 <place> lines are the measurements.

const PLACES := ["bridge_gate", "market_lane", "cove_arch"]
const CENTRE := {
	"bridge_gate": Vector3(-17.44, 0.0, 1.95),
	"market_lane": Vector3(4.6, 0.0, -1.4),
	"cove_arch": Vector3(-29.0, 0.0, 2.23),
}
const RADIUS := 5.0
const GRID := 0.4
const YAWS := 16
const PITCHES := [0.0, -0.35, -0.7, -0.9, 0.35, 0.7, 0.9]
const SPHERE_R := 0.22
const TOUCH := 0.05
const HEAD_TOUCH := 0.24
const CELL := 2.0
const MARGIN := 0.35
const CAM_OFFSET := Vector3(0.85, 1.8, 4.0)
const ORBIT_LIMIT := 0.9
const HEAD_H := 1.45

var pool_meshes: Array = []
var pool_tris := PackedVector3Array()
var pool_owner := PackedStringArray()
var pool_ranges: Array = []
var cells := {}


func _rel(n: Node) -> String:
	var parts: Array = []
	var cur: Node = n
	while cur != null and cur != game:
		parts.push_front(str(cur.name))
		cur = cur.get_parent()
	return "/".join(parts)


func _v(v: Vector3) -> String:
	return "(%.2f,%.2f,%.2f)" % [v.x, v.y, v.z]


func _mesh_opaque(mi: MeshInstance3D) -> bool:
	if mi.mesh == null:
		return false
	for s in mi.mesh.get_surface_count():
		var mat: Material = mi.mesh.surface_get_material(s)
		var base_mat := mat as BaseMaterial3D
		if base_mat != null:
			if base_mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				return false
			if base_mat.albedo_color.a < 0.92:
				return false
		elif mat is ShaderMaterial:
			var sm := mat as ShaderMaterial
			var path := sm.shader.resource_path if sm.shader != null else ""
			if path.contains("water") or path.contains("sky") or path.contains("glow") or path.contains("beam"):
				return false
	return true


func _portal_for(dest: String) -> Node3D:
	var portals: Array = game.island.get("portals")
	if portals != null:
		for p in portals:
			if str((p as Node).get_meta("destination")) == dest:
				return p as Node3D
	return null


func _place_meshes(place: String) -> Array:
	var out: Array = []
	if place == "cove_arch":
		var portal := _portal_for("cove")
		if portal == null:
			return out
		for node in portal.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi != null and mi.is_visible_in_tree() and str(mi.name) == "IslandArch":
				out.append(mi)
		return out
	for node in game.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or not mi.is_visible_in_tree() or not _mesh_opaque(mi):
			continue
		var rel := _rel(mi)
		if place == "bridge_gate" and (rel.contains("PondBridgeRead/") or rel.contains("BridgeArchLantern/")):
			out.append(mi)
		elif place == "market_lane" and rel.contains("MarketLanternSpire/"):
			out.append(mi)
	return out


func _build_pool(place: String) -> void:
	pool_meshes = _place_meshes(place)
	pool_tris = PackedVector3Array()
	pool_owner = PackedStringArray()
	pool_ranges = []
	cells = {}
	for mi in pool_meshes:
		var mesh: MeshInstance3D = mi
		var xf := mesh.global_transform
		var start := pool_owner.size()
		for s in mesh.mesh.get_surface_count():
			var arrays: Array = mesh.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			if verts.is_empty():
				continue
			if arrays[Mesh.ARRAY_INDEX] != null:
				var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				for t in idx.size() / 3:
					pool_tris.append(xf * verts[idx[t * 3]])
					pool_tris.append(xf * verts[idx[t * 3 + 1]])
					pool_tris.append(xf * verts[idx[t * 3 + 2]])
					pool_owner.append(_rel(mesh))
			else:
				for t in verts.size() / 3:
					pool_tris.append(xf * verts[t * 3])
					pool_tris.append(xf * verts[t * 3 + 1])
					pool_tris.append(xf * verts[t * 3 + 2])
					pool_owner.append(_rel(mesh))
		pool_ranges.append([start, pool_owner.size(), _rel(mesh)])
		pool_occ[_rel(mesh)] = _has_occ(mesh)
	var tri_n := pool_owner.size()
	for t in tri_n:
		var a := pool_tris[t * 3]
		var b := pool_tris[t * 3 + 1]
		var c := pool_tris[t * 3 + 2]
		var lo := Vector3(minf(a.x, minf(b.x, c.x)) - MARGIN, minf(a.y, minf(b.y, c.y)) - MARGIN, minf(a.z, minf(b.z, c.z)) - MARGIN)
		var hi := Vector3(maxf(a.x, maxf(b.x, c.x)) + MARGIN, maxf(a.y, maxf(b.y, c.y)) + MARGIN, maxf(a.z, maxf(b.z, c.z)) + MARGIN)
		for cx in range(int(floor(lo.x / CELL)), int(floor(hi.x / CELL)) + 1):
			for cy in range(int(floor(lo.y / CELL)), int(floor(hi.y / CELL)) + 1):
				for cz in range(int(floor(lo.z / CELL)), int(floor(hi.z / CELL)) + 1):
					var key := Vector3i(cx, cy, cz)
					if not cells.has(key):
						cells[key] = PackedInt32Array()
					var arr: PackedInt32Array = cells[key]
					arr.append(t)
					cells[key] = arr


func _cell_tris(p: Vector3) -> PackedInt32Array:
	var key := Vector3i(int(floor(p.x / CELL)), int(floor(p.y / CELL)), int(floor(p.z / CELL)))
	return cells.get(key, PackedInt32Array())


func _pt_tri(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	var ab := b - a
	var ac := c - a
	var ap := p - a
	var d1 := ab.dot(ap)
	var d2 := ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return p.distance_to(a)
	var bp := p - b
	var d3 := ab.dot(bp)
	var d4 := ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return p.distance_to(b)
	var vc := d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		return p.distance_to(a + ab * (d1 / (d1 - d3)))
	var cp := p - c
	var d5 := ab.dot(cp)
	var d6 := ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return p.distance_to(c)
	var vb := d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		return p.distance_to(a + ac * (d2 / (d2 - d6)))
	var va := d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		return p.distance_to(b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6))))
	var denom := 1.0 / (va + vb + vc)
	return p.distance_to(a + ab * (vb * denom) + ac * (vc * denom))


func _ray_tri(o: Vector3, d: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	var e1 := b - a
	var e2 := c - a
	var pv := d.cross(e2)
	var det := e1.dot(pv)
	if absf(det) < 1.0e-9:
		return -1.0
	var inv := 1.0 / det
	var tv := o - a
	var u := tv.dot(pv) * inv
	if u < 0.0 or u > 1.0:
		return -1.0
	var qv := tv.cross(e1)
	var v := d.dot(qv) * inv
	if v < 0.0 or u + v > 1.0:
		return -1.0
	return e2.dot(qv) * inv


## Odd-ray count out of six for one mesh's triangle range (5 or 6 = inside).
func _inside(p: Vector3, start: int, end: int) -> int:
	var dirs: Array = [Vector3(1, 0.013, 0.017).normalized(), Vector3(-1, 0.011, -0.019).normalized(), Vector3(0.015, 1, 0.012).normalized(), Vector3(-0.017, -1, 0.013).normalized(), Vector3(0.014, 0.011, 1).normalized(), Vector3(-0.012, 0.016, -1).normalized()]
	var odd := 0
	for dir in dirs:
		var n := 0
		var cand := PackedInt32Array()
		for k in 10:
			var at: Vector3 = p + dir * (0.25 * float(k) + 0.05)
			for t in _cell_tris(at):
				if t >= start and t < end:
					cand.append(t)
		for ti in cand:
			var tt := _ray_tri(p, dir, pool_tris[ti * 3], pool_tris[ti * 3 + 1], pool_tris[ti * 3 + 2])
			if tt > 0.001 and tt < 2.5:
				n += 1
		if n % 2 == 1:
			odd += 1
	return odd


func _walk_tris() -> PackedVector3Array:
	var out := PackedVector3Array()
	var walk: MeshInstance3D = null
	for want in ["Walkable", "Ground"]:
		for node in game.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi != null and mi.is_visible_in_tree() and str(mi.name) == want:
				walk = mi
				break
		if walk != null:
			break
	if walk == null or walk.mesh == null:
		return out
	var xf := walk.global_transform
	for s in walk.mesh.get_surface_count():
		var arrays: Array = walk.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if verts.is_empty():
			continue
		if arrays[Mesh.ARRAY_INDEX] != null:
			var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			for t in idx.size() / 3:
				out.append(xf * verts[idx[t * 3]])
				out.append(xf * verts[idx[t * 3 + 1]])
				out.append(xf * verts[idx[t * 3 + 2]])
		else:
			for t in verts.size() / 3:
				out.append(xf * verts[t * 3])
				out.append(xf * verts[t * 3 + 1])
				out.append(xf * verts[t * 3 + 2])
	return out


func _ground_at(walk: PackedVector3Array, x: float, z: float) -> float:
	var best := -1.0e9
	var p := Vector2(x, z)
	for t in walk.size() / 3:
		var a := walk[t * 3]
		var b := walk[t * 3 + 1]
		var c := walk[t * 3 + 2]
		var ab := Vector2(b.x - a.x, b.z - a.z)
		var ac := Vector2(c.x - a.x, c.z - a.z)
		var den := ab.x * ac.y - ab.y * ac.x
		if absf(den) < 1.0e-9:
			continue
		var ap := p - Vector2(a.x, a.z)
		var u := (ap.x * ac.y - ap.y * ac.x) / den
		var v := (ab.x * ap.y - ab.y * ap.x) / den
		if u >= -0.0001 and v >= -0.0001 and u + v <= 1.0001:
			var y := a.y + (b.y - a.y) * u + (c.y - a.y) * v
			if y > best:
				best = y
	return best


func _settle(space: PhysicsDirectSpaceState3D, rid: RID, feet: Vector3, yaw: float, pitch: float, sphere: SphereShape3D) -> Dictionary:
	var head := feet + Vector3(0.0, HEAD_H, 0.0)
	var offset: Vector3 = Basis(Vector3.RIGHT, clampf(pitch, -ORBIT_LIMIT, ORBIT_LIMIT)) * CAM_OFFSET
	var desired: Vector3 = head + Basis(Vector3.UP, yaw) * offset
	var cq := PhysicsShapeQueryParameters3D.new()
	cq.shape = sphere
	cq.collision_mask = 1 | 128
	cq.exclude = [rid]
	cq.transform = Transform3D(Basis(), head)
	# 627 fix: the explorer tests the start sphere first (a concave cast that
	# starts in contact reports no hit); if it overlaps, the arm is 0.
	var safe := 0.0
	if space.intersect_shape(cq, 1).is_empty():
		cq.motion = desired - head
		var cast: PackedFloat32Array = space.cast_motion(cq)
		safe = clampf(cast[0], 0.0, 1.0) if cast.size() > 0 else 1.0
	var target := head + (desired - head) * safe
	var gq := PhysicsRayQueryParameters3D.create(target + Vector3(0, 2.0, 0), target + Vector3(0, -12.0, 0), 1, [rid])
	var gh: Dictionary = space.intersect_ray(gq)
	if not gh.is_empty():
		target.y = maxf(target.y, (gh.position as Vector3).y + 0.35)
	return {"p": target, "head": head, "safe": safe}


func _nearest(p: Vector3) -> Dictionary:
	var best := 1.0e9
	var best_t := -1
	for t in _cell_tris(p):
		var d := _pt_tri(p, pool_tris[t * 3], pool_tris[t * 3 + 1], pool_tris[t * 3 + 2])
		if d < best:
			best = d
			best_t = t
	return {"d": best, "t": best_t}


func _range_of(mesh_rel: String) -> Array:
	for r in pool_ranges:
		if str(r[2]) == mesh_rel:
			return r
	return []


func _measure(cam: Vector3, head: Vector3) -> Dictionary:
	var out := {"inside": "", "behind": "", "behind_d": -1.0, "cam_min": 999.0, "head_min": 999.0}
	var cam_near := _nearest(cam)
	out.cam_min = cam_near.d
	if cam_near.t >= 0 and cam_near.d <= TOUCH:
		var owner_rel := pool_owner[cam_near.t]
		var rng := _range_of(owner_rel)
		if rng.size() == 3 and _inside(cam, int(rng[0]), int(rng[1])) >= 5:
			out.inside = owner_rel
	var head_near := _nearest(head)
	out.head_min = head_near.d
	# BEHIND: walk the segment cam -> head and test the pool triangles.
	var arm := cam.distance_to(head)
	if arm > 0.3:
		var dir := (head - cam) / arm
		var hit_t := 1.0e9
		var hit_owner := ""
		var seen := {}
		var s := 0.15
		while s < arm - 0.05:
			for t in _cell_tris(cam + dir * s):
				if seen.has(t):
					continue
				seen[t] = true
				var tt := _ray_tri(cam, dir, pool_tris[t * 3], pool_tris[t * 3 + 1], pool_tris[t * 3 + 2])
				if tt > 0.02 and tt < arm - 0.05 and tt < hit_t:
					hit_t = tt
					hit_owner = pool_owner[t]
			s += 0.25
		if hit_t < 1.0e8:
			out.behind = hit_owner
			out.behind_d = hit_t
	return out


var pool_occ := {}


func _has_occ(mi: MeshInstance3D) -> bool:
	for c in mi.get_children():
		var body := c as StaticBody3D
		if body != null and body.has_meta("camera_occluder") and body.collision_layer == 128:
			return true
	return false




func _sweep(place: String) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	_build_pool(place)
	var walk := _walk_tris()
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var rid: RID = game.explorer.get_rid()
	var sphere := SphereShape3D.new()
	sphere.radius = SPHERE_R
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.4
	var c: Vector3 = CENTRE[place]
	var res := {"spots": 0, "poses": 0, "blocked": 0, "behind": 0, "cam_inside": 0, "eye_inside": 0, "head": 0, "head_arm": 0.0}
	var behind_spots := {}
	var samples: Array = []
	var n := int(ceil(RADIUS / GRID))
	for ix in range(-n, n + 1):
		for iz in range(-n, n + 1):
			var x := c.x + float(ix) * GRID
			var z := c.z + float(iz) * GRID
			if Vector2(x - c.x, z - c.z).length() > RADIUS:
				continue
			var gy := _ground_at(walk, x, z)
			if gy < -1.0e8:
				continue
			var feet := Vector3(x, gy + 0.02, z)
			var sq := PhysicsShapeQueryParameters3D.new()
			sq.shape = capsule
			sq.collision_mask = 1
			sq.exclude = [rid]
			sq.transform = Transform3D(Basis(), feet + Vector3(0, 0.75, 0))
			if not space.intersect_shape(sq, 1).is_empty():
				continue
			res.spots += 1
			var spot_key := Vector3(x, gy, z).snapped(Vector3(0.05, 0.05, 0.05))
			for yi in YAWS:
				var yaw := TAU * float(yi) / float(YAWS)
				for pitch in PITCHES:
					var pose := _settle(space, rid, feet, yaw, pitch, sphere)
					res.poses += 1
					if float(pose.safe) < 0.999:
						res.blocked += 1
					var m := _measure(pose.p, pose.head)
					var arm := (pose.p as Vector3).distance_to(pose.head)
					if float(m.head_min) <= HEAD_TOUCH:
						res.head += 1
						res.head_arm = maxf(res.head_arm, arm)
					if not str(m.inside).is_empty():
						if float(m.head_min) <= TOUCH:
							res.eye_inside += 1
						else:
							res.cam_inside += 1
					if not str(m.behind).is_empty():
						res.behind += 1
						behind_spots[spot_key] = true
						if samples.size() < 6 and arm >= 4.4:
							samples.append("BEHIND spot=%s yaw=%.2f pitch=%.2f cam=%s arm=%.2f hit=%s at=%.2f" % [_v(feet), yaw, pitch, _v(pose.p), arm, str(m.behind), float(m.behind_d)])
	res.cam_min = 0.0
	for s in samples:
		print("D627 %s %s" % [place, s])
	print("D627 %s meshes=%d tris=%d spots=%d poses=%d blocked=%d behind=%d cam_inside=%d eye_inside=%d behind_spots=%d head_contact_poses=%d head_contact_max_arm=%.2f ms=%d" % [place, pool_meshes.size(), pool_owner.size(), res.spots, res.poses, res.blocked, res.behind, res.cam_inside, res.eye_inside, behind_spots.size(), res.head, res.head_arm, Time.get_ticks_msec() - t0])
	for r in pool_ranges:
		print("D627 %s POOL %s occ=%s tris=%d" % [place, str(r[2]), str(pool_occ.get(str(r[2]), false)), int(r[1]) - int(r[0])])
	_check(int(res.behind) == 0 and int(res.cam_inside) == 0, "627 %s: camera never inside or behind the object (behind=%d, cam_inside=%d, eye_inside=%d, head_contact_collapsed=%d, %d poses at %d spots)" % [place, res.behind, res.cam_inside, res.eye_inside, res.head, res.poses, res.spots])
	return res


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_control()
	await _seconds(0.6)
	_ensure_playing()
	await _frames(10)
	print("D627 world=%s island=%s" % [str(game.world.name), str(game.island.id)])
	for place in PLACES:
		_sweep(place)
	_complete()
