extends "res://tools/qa/qa_base.gd"

## Crown density from mesh triangles, no render.
##
## At the canopy stand it casts the same 32x18 ray grid the pixel probe uses and
## asks one question per ray: does it meet a leaf card or pass clean through?
##
## The crown's bounding volume is its silhouette, not its AABB: the leaf points
## of each tree are projected to the stand's view and their convex hull is the
## outline a child sees. The AABB also covers air beside the crown, which no card
## can fill and which made the first version of this probe read 0.76 before and
## after the fix. A ray is in a crown only when it passes inside that hull.
##
## Bands are the same ones the look pass used: near is the nearest crown within
## 6 m, middle is 6-30 m, sky is no crown inside 30 m. A hole is a ray through a
## crown that meets none of that crown's own cards, so the child sees through it.
## The crown's filled share is the share of the near+middle rays that hit.
##
## `--scratch=half` drops every other card before measuring, to prove the number
## moves with the card count: half the cards must open the crown up.

const GRID := Vector2i(32, 18)
const NEAR_M := 6.0
const MID_M := 30.0
const STAND := Vector3(-16.0, 0.0, 22.0)
const LOOK := Vector3(-17.0, 2.0, 26.0)
## New bar for a new probe, set between the full tree (hole 0.10, fill 0.85) and
## the half-card scratch (0.26, 0.70) so losing half the cards fails.
const NEAR_HOLE_MAX := 0.18
const FILL_MIN := 0.78

# [mesh-to-world inverse, crown box in mesh space, mesh-to-world, path,
#  [[verts, idx, surface name], ...]]
var trees: Array = []
var leaf_tris := 0
var compile_ms := 0


func _scenario() -> void:
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	_check(explorer.active, "The world is playing")
	# This probe judges first-person crown composition from a fixed eye pose; the
	# chase camera would overwrite that pose, so it asks for the first-person rig.
	if explorer.third_person:
		explorer.toggle_view()
		await _frames(3)
	_collect()
	_check(trees.size() > 0, "Trees found (%d)" % trees.size())
	_check(leaf_tris > 0, "Leaf triangles counted (%d)" % leaf_tris)
	if "--scratch=half" in OS.get_cmdline_user_args():
		_halve_cards()
	await _stand()
	var got := _measure("full")
	print("CROWN_TRIANGLES trees=%d leaf_tris=%d compile_ms=%d" % [trees.size(), leaf_tris, compile_ms])
	_check(int(got["near_rays"]) >= 60, "The near crown has rays to judge (%d)" % got["near_rays"])
	_check(int(got["mid_rays"]) >= 10, "The middle band has rays to judge (%d)" % got["mid_rays"])
	_check(float(got["near_hole"]) <= NEAR_HOLE_MAX, "Near crown hole share %.2f is at most %.2f" % [got["near_hole"], NEAR_HOLE_MAX])
	_check(float(got["fill"]) >= FILL_MIN, "Crown filled share %.2f is at least %.2f" % [got["fill"], FILL_MIN])
	_complete()


func _collect() -> void:
	trees.clear()
	leaf_tris = 0
	var start := Time.get_ticks_msec()
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null or not item.is_visible_in_tree():
			continue
		if not str(item.mesh.resource_path).contains("Tree"):
			continue
		var local := item.mesh.get_aabb()
		if local.size == Vector3.ZERO:
			continue
		var surfaces: Array = []
		for s in item.mesh.get_surface_count():
			var mat := item.mesh.surface_get_material(s)
			if mat is StandardMaterial3D:
				var c := (mat as StandardMaterial3D).albedo_color
				if c.g < c.r * 0.95:
					continue
			var arrays := item.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			if idx.is_empty():
				idx = PackedInt32Array(range(verts.size()))
			surfaces.append([verts, idx, str(item.mesh.surface_get_name(s))])
			leaf_tris += idx.size() / 3
		if surfaces.is_empty():
			continue
		var trim := local.size.y * 0.30
		var box := AABB(local.position + Vector3(0.0, trim, 0.0), local.size - Vector3(0.0, trim, 0.0))
		trees.append([item.global_transform.affine_inverse(), box, item.global_transform, str(item.get_path()), surfaces])
	compile_ms += Time.get_ticks_msec() - start


## Every other triangle, on a scratch copy. This is the "prove it can fail" arm:
## fewer cards must raise the hole share.
func _halve_cards() -> void:
	for entry in trees:
		var thin: Array = []
		for surface in entry[4]:
			var idx: PackedInt32Array = surface[1]
			var kept := PackedInt32Array()
			for t in idx.size() / 3:
				if t % 2 == 0:
					kept.append_array([idx[t * 3], idx[t * 3 + 1], idx[t * 3 + 2]])
			thin.append([surface[0], kept, surface[2]])
		entry[4] = thin
	leaf_tris = 0
	for entry in trees:
		for surface in entry[4]:
			leaf_tris += (surface[1] as PackedInt32Array).size() / 3
	print("CROWN_SCRATCH half leaf_tris=%d" % leaf_tris)


func _stand() -> void:
	var ground: float = game.island._ground_at(STAND.x, STAND.z)
	explorer.global_position = Vector3(STAND.x, ground + 0.05, STAND.z)
	explorer.velocity = Vector3.ZERO
	_aim_at(LOOK)
	await _frames(6)
	explorer.camera.global_position = Vector3(STAND.x, ground + 1.45, STAND.z)
	# The first-person rig rewrites the camera pitch from look_pitch each frame;
	# set it here so the stand's aim survives the next physics step.
	var to := LOOK - explorer.camera.global_position
	explorer.look_pitch = atan2(to.y, Vector2(to.x, to.z).length())
	explorer.camera_lead_yaw = 0.0
	explorer.camera.look_at(LOOK, Vector3.UP)
	explorer.camera.make_current()
	await _frames(6)


func _measure(tag: String) -> Dictionary:
	var camera: Camera3D = explorer.camera
	var view := camera.get_viewport().get_visible_rect().size
	var hull_ms := Time.get_ticks_msec()
	var hulls: Array = []
	for entry in trees:
		var xf: Transform3D = entry[2]
		var centre: Vector3 = xf * (entry[1] as AABB).get_center()
		var depth := camera.global_position.distance_to(centre)
		if depth > MID_M:
			# Past 30 m a crown is sky in this mask, not a middle crown.
			continue
		var points := PackedVector2Array()
		for surface in entry[4]:
			var verts: PackedVector3Array = surface[0]
			for i in range(0, verts.size(), 2):
				var world: Vector3 = xf * verts[i]
				if camera.is_position_behind(world):
					continue
				points.append(camera.unproject_position(world) / view)
		if points.size() < 8:
			continue
		var hull := Geometry2D.convex_hull(points)
		if hull.size() >= 3:
			hulls.append([hull, depth, entry])
	hull_ms = Time.get_ticks_msec() - hull_ms
	var near := {"rays": 0, "hit": 0}
	var mid := {"rays": 0, "hit": 0}
	var sky := {"rays": 0, "hit": 0}
	var filled := 0
	var crown_rays := 0
	for y in GRID.y:
		for x in GRID.x:
			var uv := Vector2((float(x) + 0.5) / GRID.x, (float(y) + 0.5) / GRID.y)
			var owner: Array = []
			var depth := INF
			for h in hulls:
				if float(h[1]) >= depth:
					continue
				if Geometry2D.is_point_in_polygon(uv, h[0]):
					depth = float(h[1])
					owner = h[2]
			var band: Dictionary = sky
			if not owner.is_empty():
				band = near if depth <= NEAR_M else mid
			else:
				band = sky
			band["rays"] += 1
			var hit := false
			if not owner.is_empty():
				var origin := camera.project_ray_origin(uv * view)
				var dir := camera.project_ray_normal(uv * view)
				hit = _leaf_hit(origin, dir, owner) <= MID_M
			if hit:
				band["hit"] += 1
			if band != sky:
				crown_rays += 1
				filled += 1 if hit else 0
	var out := {
		"near_rays": near["rays"], "near_hit": near["hit"],
		"mid_rays": mid["rays"], "mid_hit": mid["hit"],
		"sky_rays": sky["rays"], "sky_hit": sky["hit"],
		"near_hole": 1.0 - float(near["hit"]) / maxf(float(near["rays"]), 1.0),
		"mid_hole": 1.0 - float(mid["hit"]) / maxf(float(mid["rays"]), 1.0),
		"fill": float(filled) / maxf(float(crown_rays), 1.0),
	}
	print("CROWN_STAND %s eye=%.2f rays=%d hulls=%d hull_ms=%d" % [tag, camera.global_position.y, GRID.x * GRID.y, hulls.size(), hull_ms])
	print("CROWN_BAND near rays=%d hit=%d hole=%.2f" % [out["near_rays"], out["near_hit"], out["near_hole"]])
	print("CROWN_BAND mid  rays=%d hit=%d hole=%.2f" % [out["mid_rays"], out["mid_hit"], out["mid_hole"]])
	print("CROWN_BAND sky  rays=%d" % out["sky_rays"])
	print("CROWN_FILL filled=%d of=%d share=%.2f" % [filled, crown_rays, out["fill"]])
	return out


## Nearest leaf triangle on one tree along the ray, in world metres.
func _leaf_hit(origin: Vector3, dir: Vector3, entry: Array) -> float:
	var inv: Transform3D = entry[0]
	var lo := inv * origin
	var ld := inv.basis * dir
	var best := INF
	for surface in entry[4]:
		var verts: PackedVector3Array = surface[0]
		var idx: PackedInt32Array = surface[1]
		for t in idx.size() / 3:
			var a := verts[idx[t * 3]]
			var b := verts[idx[t * 3 + 1]]
			var c := verts[idx[t * 3 + 2]]
			var e1 := b - a
			var e2 := c - a
			var p := ld.cross(e2)
			var det := e1.dot(p)
			if absf(det) < 1.0e-9:
				continue
			var inv_det := 1.0 / det
			var tv := lo - a
			var u := tv.dot(p) * inv_det
			if u < 0.0 or u > 1.0:
				continue
			var q := tv.cross(e1)
			var v := ld.dot(q) * inv_det
			if v < 0.0 or u + v > 1.0:
				continue
			var dist := e2.dot(q) * inv_det
			if dist > 0.01 and dist < best:
				best = dist
	return best
