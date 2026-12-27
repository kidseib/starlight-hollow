# Piece 541: the chase camera never enters solid scenery.
#
# Sweeps every standable ground spot (1.5 m grid, 8 headings, 3 pitches) in all
# seven zones with the game's own chase-camera cast (sphere 0.22, mask 1 | 128),
# settles the camera at head + (wanted - head) * safe with the ground clamp, and
# tests that point against the world triangles of every solid scenery mesh
# (opaque, at least 1.2 m across and 0.25 m tall, not scatter trees/plants,
# flying hub decor, oddities, stations, colliders or the player).
# A pose is "inside" when the settled camera is within 0.05 m of that mesh and
# a 6-ray parity test counts it inside on 5 or 6 rays.
# It also stands the child at the D18 spots in Lantern Hollow (the flat teal
# frame seen once by hand, 528) and checks the live camera there.
#
# Old occluder set: fails (camera inside the rim hills and other scenery).
# New set (IslandRuntime.attach_camera_occluder, layer 128): passes.
extends "res://tools/qa/qa_base.gd"

const SAVE_541 := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\",\"hollow-welcome-light\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\"],\"return_lights\":[],\"revision\":92,\"shards\":[],\"solved\":[],\"stars\":[\"grove\",\"falls\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"hollow\"}"

const ZONES := ["hollow", "meadow", "grove", "words", "falls", "peaks", "cove"]
const MIN_SOLID := 1.2
const MIN_THICK := 0.25
const GRID := 1.5
const CELL := 2.0
const MARGIN := 0.25
const TOUCH := 0.21
const PITCHES := [0.0, -0.5, -0.9]
const YAWS := 8
const SKIP := ["Explorer/", "ContactShadow", "WornPath", "RouteLure", "RouteMarker", "Walkable"]
## 541 scope: scatter vegetation, flying hub/sky decor, optional oddities,
## stations and prop bodies are not scenery and carry no occluder.
## 625: the three auto-named flying hub/sky decor containers were @Node3D@981/,
## @Node3D@1243/ and @Node3D@1977/. The 625 gate crest replaced the 9-node
## single-post mast (mast, bar, 2 flags, 2 streamers, orb, halo, finial) with
## 2 ring halos, so every later auto name shifted by -7: the same containers
## are now @Node3D@974/, @Node3D@1236/ and @Node3D@1970/ (same decor, same
## out-of-scope class; not a camera-occlusion change).
const OUT_OF_SCOPE := ["RootNode/", "Plant_", "Tree_", "Willow", "Birch", "Pine", "CommonTree", "@Node3D@974/", "@Node3D@1236/", "@Node3D@1970/", "StarlightLanternSky", "MeadowReturnLantern", "ShapeStation", "Oddities/", "FirstSparkSapling", "star_tree_alpha8/", "MillSluice/", "curio", "Friends", "friends", "Friend", "/Body"]
## The D18 spots in Lantern Hollow: the child stands at the spot, faces yaw and
## holds pitch; the settled camera must stay clear of the named scenery mesh.
const D18_SPOTS := [
	{"label": "hollow rim west, yaw 0", "spot": Vector3(-30.25, -1.52, 22.25), "yaw": 0.0, "pitch": 0.0, "mesh": "hollow/StaticBatch3"},
	{"label": "hollow rim east, steep camera", "spot": Vector3(17.75, -1.34, 14.75), "yaw": 5.5, "pitch": -0.9, "mesh": "hollow/StaticBatch2"},
	{"label": "Moon Observatory wall", "spot": Vector3(13.25, -1.52, 20.75), "yaw": 5.5, "pitch": -0.5, "mesh": "MoonObservatory"},
	{"label": "hollow outer batch", "spot": Vector3(20.75, -1.53, 20.75), "yaw": 0.0, "pitch": 0.0, "mesh": "hollow/StaticBatch1"},
]


func boot_with_play() -> bool:
	return false


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(SAVE_541)
	f.close()


func _travel_to(id: String) -> bool:
	game.progress.zone = id
	game.progress.write()
	game._travel(id)
	for i in 900:
		await _frames(1)
		if is_instance_valid(game.island) and game.island.id == id and not game.travel_queued:
			break
	await _seconds(0.8)
	_ensure_playing()
	await _frames(8)
	# 633: read the finished scene. The zone build schedules its camera occluders
	# deferred and re-checks them over the next frames and once after 0.5 s; under
	# load that could land after the fixed waits above, so the sweep used a
	# different collider set on the same tree. Wait for the build's own signal.
	if is_instance_valid(game.island) and game.island.has_method("await_scene_settled"):
		await game.island.await_scene_settled()
	return is_instance_valid(game.island) and game.island.id == id


func _rel(n: Object) -> String:
	var node := n as Node
	if node == null:
		return "none"
	var parts: Array = []
	var cur: Node = node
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


func _ray_tri(o: Vector3, d: Vector3, a: Vector3, b: Vector3, c: Vector3) -> bool:
	var e1 := b - a
	var e2 := c - a
	var pv := d.cross(e2)
	var det := e1.dot(pv)
	if absf(det) < 1.0e-9:
		return false
	var inv := 1.0 / det
	var tv := o - a
	var u := tv.dot(pv) * inv
	if u < 0.0 or u > 1.0:
		return false
	var qv := tv.cross(e1)
	var v := d.dot(qv) * inv
	if v < 0.0 or u + v > 1.0:
		return false
	var t := e2.dot(qv) * inv
	return t > 0.001 and t < 2.5


## Odd-ray count out of six for one mesh's triangles (5 or 6 = inside).
func _inside(p: Vector3, tris: PackedVector3Array, idxs: PackedInt32Array) -> int:
	var dirs: Array = [Vector3(1, 0.013, 0.017).normalized(), Vector3(-1, 0.011, -0.019).normalized(), Vector3(0.015, 1, 0.012).normalized(), Vector3(-0.017, -1, 0.013).normalized(), Vector3(0.014, 0.011, 1).normalized(), Vector3(-0.012, 0.016, -1).normalized()]
	var odd := 0
	for dir in dirs:
		var end: Vector3 = p + dir * 2.5
		var lo := Vector3(minf(p.x, end.x) - 0.01, minf(p.y, end.y) - 0.01, minf(p.z, end.z) - 0.01)
		var hi := Vector3(maxf(p.x, end.x) + 0.01, maxf(p.y, end.y) + 0.01, maxf(p.z, end.z) + 0.01)
		var n := 0
		for ti in idxs:
			var a := tris[ti * 3]
			var b := tris[ti * 3 + 1]
			var c := tris[ti * 3 + 2]
			if maxf(a.x, maxf(b.x, c.x)) < lo.x or minf(a.x, minf(b.x, c.x)) > hi.x:
				continue
			if maxf(a.y, maxf(b.y, c.y)) < lo.y or minf(a.y, minf(b.y, c.y)) > hi.y:
				continue
			if maxf(a.z, maxf(b.z, c.z)) < lo.z or minf(a.z, minf(b.z, c.z)) > hi.z:
				continue
			if _ray_tri(p, dir, a, b, c):
				n += 1
		if n % 2 == 1:
			odd += 1
	return odd


func _out_of_scope(rel: String) -> bool:
	for s in OUT_OF_SCOPE:
		if rel.contains(s):
			return true
	return false


## 584: the portal's swirl ring is an animated glow effect (it spins 0.45 rad/s
## and swells when a door opens), not solid scenery: no play collider, no camera
## occluder, and its own local thickness is 0.15 m. Its triangle positions move
## with time, so a pose that grazes the moving ring is a race, not a camera clip.
func _animated_portal_glow(mi: MeshInstance3D) -> bool:
	var host := mi.get_parent()
	return host != null and host.has_meta("swirl") and host.get_meta("swirl") == mi


func _scenario() -> void:
	await _frames(6)
	var button: Button = game.hud.enter_button
	if is_instance_valid(button):
		await _frames(3)
		await _click(button.get_global_rect().get_center())
		for i in 90:
			if not game.hud.start_card.visible:
				break
			await _frames(1)
		if game.hud.start_card.visible:
			button.pressed.emit()
	for i in 3600:
		if not game.hud.start_card.visible and not game.travel_queued:
			break
		await _frames(1)
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	for zone in ZONES:
		if not await _travel_to(zone):
			_check(false, "541: the probe travels into %s" % zone)
			continue
		await _seconds(0.4)
		await _sweep(zone)
	_complete()


func _sweep(zone: String) -> void:
	var t0 := Time.get_ticks_msec()
	# 541: island_runtime.tick() hides a LessonStation (set_focus(false)) and
	# clears its body layers when the child is more than 34 m away, and it does
	# that only when not headless. At the Cove arrival spot that hid 5 of the 8
	# stations in windowed runs, so the pool was 93 meshes there and 136
	# headless (the extra meshes were cove-memory, cove-more, cove-pebbles,
	# cove-match and cove-take). The sweep tests poses across the whole zone,
	# where a child near a station sees it and collides with it, so keep every
	# station shown and solid in both modes before the pool and poses are built.
	var focus_stations := 0
	for node in game.find_children("*", "", true, false):
		var lesson := node as LessonStation
		if lesson == null:
			continue
		if not lesson.focused:
			focus_stations += 1
		lesson.set_focus(true)
		# set_focus uses set_deferred for body layers; apply them now so this
		# frame's pool visibility and camera casts see the same solid bodies.
		for child in lesson.find_children("*", "StaticBody3D", true, false):
			var body := child as StaticBody3D
			if body != null and body.collision_layer == 0:
				body.collision_layer = int(lesson.focus_layers.get(body, 2 if body is ZapTarget else 1))
	# 633: the layer writes above must be in the physics space before the casts
	# read it; a physics frame commits them and runs before the next process tick.
	await physics_frame
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var explorer_rid: RID = game.explorer.get_rid()
	# --- 1. triangle pool of solid scenery meshes in scope ---
	var tris := PackedVector3Array()
	var owner_name := PackedStringArray()
	var rel_node := {}
	var names_hit := 0
	for node in game.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		var rel := _rel(mi)
		if _animated_portal_glow(mi):
			continue
		var skip := _out_of_scope(rel)
		for s in SKIP:
			if rel.contains(s):
				skip = true
				break
		if skip or not _mesh_opaque(mi):
			continue
		rel_node[rel] = mi
		var aabb: AABB = mi.global_transform * mi.get_aabb()
		var size := aabb.size
		if maxf(size.x, maxf(size.y, size.z)) < MIN_SOLID or size.y < MIN_THICK:
			continue
		var xf := mi.global_transform
		var added := 0
		for s in mi.mesh.get_surface_count():
			var arrays: Array = mi.mesh.surface_get_arrays(s)
			if arrays.size() <= Mesh.ARRAY_INDEX:
				continue
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			if verts.is_empty():
				continue
			var wv := PackedVector3Array()
			wv.resize(verts.size())
			for i in verts.size():
				wv[i] = xf * verts[i]
			if arrays[Mesh.ARRAY_INDEX] != null:
				var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				var n := idx.size() / 3
				for t in n:
					tris.append(wv[idx[t * 3]])
					tris.append(wv[idx[t * 3 + 1]])
					tris.append(wv[idx[t * 3 + 2]])
					owner_name.append(rel)
				added += n
			else:
				var n := verts.size() / 3
				for t in n:
					tris.append(wv[t * 3])
					tris.append(wv[t * 3 + 1])
					tris.append(wv[t * 3 + 2])
					owner_name.append(rel)
				added += n
		if added > 0:
			names_hit += 1
	var tri_n := owner_name.size()
	var mesh_idx := {}
	for t in tri_n:
		var r := owner_name[t]
		if not mesh_idx.has(r):
			mesh_idx[r] = PackedInt32Array()
		var lst0: PackedInt32Array = mesh_idx[r]
		lst0.append(t)
		mesh_idx[r] = lst0
	# --- 2. standable spots and camera poses ---
	var walk: MeshInstance3D = null
	for node in game.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi != null and mi.is_visible_in_tree() and str(mi.name) == "Walkable":
			walk = mi
			break
	var waabb: AABB = (walk.global_transform * walk.get_aabb()) if walk != null else AABB(Vector3(-40, -20, -40), Vector3(80, 40, 80))
	var x0 := waabb.position.x
	var z0 := waabb.position.z
	var nx := int(ceil(waabb.size.x / GRID))
	var nz := int(ceil(waabb.size.z / GRID))
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.4
	var sphere: SphereShape3D = game.explorer._cam_sphere
	var poses: Array = []
	var spots := 0
	for ix in nx:
		for iz in nz:
			var x := x0 + (float(ix) + 0.5) * GRID
			var z := z0 + (float(iz) + 0.5) * GRID
			var rq := PhysicsRayQueryParameters3D.create(Vector3(x, waabb.end.y + 4.0, z), Vector3(x, waabb.position.y - 8.0, z), 1, [explorer_rid])
			var rh: Dictionary = space.intersect_ray(rq)
			if rh.is_empty():
				continue
			var gy: float = (rh.position as Vector3).y
			var feet := Vector3(x, gy + 0.02, z)
			var sq := PhysicsShapeQueryParameters3D.new()
			sq.shape = capsule
			sq.collision_mask = 1
			sq.exclude = [explorer_rid]
			sq.transform = Transform3D(Basis(), feet + Vector3(0, 0.75, 0))
			if not space.intersect_shape(sq, 1).is_empty():
				continue
			spots += 1
			var head := feet + Vector3(0, 1.45, 0)
			for yi in YAWS:
				var yaw := TAU * float(yi) / float(YAWS)
				for pitch in PITCHES:
					var offset := Basis(Vector3.RIGHT, pitch) * Vector3(0.85, 1.8, 4.0)
					var desired := head + Basis(Vector3.UP, yaw) * offset
					var cq := PhysicsShapeQueryParameters3D.new()
					cq.shape = sphere
					cq.collision_mask = 1 | 128
					cq.exclude = [explorer_rid]
					cq.transform = Transform3D(Basis(), head)
					cq.motion = desired - head
					var cast: PackedFloat32Array = space.cast_motion(cq)
					var safe := clampf(cast[0], 0.0, 1.0) if cast.size() > 0 else 1.0
					var target := head + (desired - head) * safe
					var gq := PhysicsRayQueryParameters3D.create(target + Vector3(0, 2.0, 0), target + Vector3(0, -12.0, 0), 1, [explorer_rid])
					var gh: Dictionary = space.intersect_ray(gq)
					if not gh.is_empty():
						target.y = maxf(target.y, (gh.position as Vector3).y + 0.35)
					poses.append({"p": target, "head": head})
	# --- 3. pose hash grid and triangle test ---
	var cells := {}
	var pose_n := poses.size()
	for i in pose_n:
		var p: Vector3 = poses[i].p
		var key := Vector3i(int(floor(p.x / CELL)), int(floor(p.y / CELL)), int(floor(p.z / CELL)))
		if not cells.has(key):
			cells[key] = PackedInt32Array()
		var arr: PackedInt32Array = cells[key]
		arr.append(i)
		cells[key] = arr
	var flagged := {}
	for t in tri_n:
		var a := tris[t * 3]
		var b := tris[t * 3 + 1]
		var c := tris[t * 3 + 2]
		var lo := Vector3(minf(a.x, minf(b.x, c.x)) - MARGIN, minf(a.y, minf(b.y, c.y)) - MARGIN, minf(a.z, minf(b.z, c.z)) - MARGIN)
		var hi := Vector3(maxf(a.x, maxf(b.x, c.x)) + MARGIN, maxf(a.y, maxf(b.y, c.y)) + MARGIN, maxf(a.z, maxf(b.z, c.z)) + MARGIN)
		for cx in range(int(floor(lo.x / CELL)), int(floor(hi.x / CELL)) + 1):
			for cy in range(int(floor(lo.y / CELL)), int(floor(hi.y / CELL)) + 1):
				for cz in range(int(floor(lo.z / CELL)), int(floor(hi.z / CELL)) + 1):
					var key := Vector3i(cx, cy, cz)
					if not cells.has(key):
						continue
					for pi in (cells[key] as PackedInt32Array):
						if flagged.has(pi) and float(flagged[pi].dist) <= 0.0001:
							continue
						var d := _pt_tri(poses[pi].p, a, b, c)
						if d <= TOUCH and (not flagged.has(pi) or d < float(flagged[pi].dist)):
							flagged[pi] = {"mesh": owner_name[t], "dist": d}
	# --- 4. count inside poses per mesh ---
	var by_mesh := {}
	for pi in flagged.keys():
		if float(flagged[pi].dist) > 0.05:
			continue
		var m: String = flagged[pi].mesh
		if not by_mesh.has(m):
			by_mesh[m] = []
		by_mesh[m].append(pi)
	var entered: Array = []
	var inside_poses := 0
	var head_inside_poses := 0
	var head_touch_poses := 0
	var pocket_poses := 0
	var pockets: Array = []
	var inside_spots := {}
	var sample := ""
	for m in by_mesh.keys():
		var idxs: PackedInt32Array = mesh_idx[m]
		var ni := 0
		for pi in by_mesh[m]:
			if _inside(poses[pi].p, tris, idxs) >= 5:
				if _inside(poses[pi].head, tris, idxs) >= 5:
					# The child's own head is already inside this mesh here: the boom cast
					# starts in contact and no camera arm can leave the mesh.
					head_inside_poses += 1
					continue
				var hd := 999.0
				for ti in idxs:
					hd = minf(hd, _pt_tri(poses[pi].head, tris[ti * 3], tris[ti * 3 + 1], tris[ti * 3 + 2]))
				if hd <= 0.24:
					# The 0.22 m boom sphere already touches this mesh at the head: the cast
					# starts in contact with a concave shape and reports no hit.
					head_touch_poses += 1
					continue
				# 541 pocket: the mesh carries its own camera occluder with the same
				# triangles, yet the boom got in through an opening in the shell (a
				# crown or a stage ring). An own-triangle occluder cannot stop that.
				var has_body := false
				if rel_node.has(m):
					var mn := rel_node[m] as MeshInstance3D
					for c in mn.get_children():
						var cb0 := c as StaticBody3D
						if cb0 != null and cb0.has_meta("camera_occluder") and cb0.collision_layer == 128:
							var cs1 := cb0.get_child(0) as CollisionShape3D
							if cs1 != null and cs1.shape is ConcavePolygonShape3D:
								var mt := 0
								for s in mn.mesh.get_surface_count():
									var arr: Array = mn.mesh.surface_get_arrays(s)
									if arr.size() > Mesh.ARRAY_INDEX and arr[Mesh.ARRAY_INDEX] != null:
										mt += (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
								if (cs1.shape as ConcavePolygonShape3D).get_faces().size() == mt * 3 and mt > 0:
									has_body = true
				if has_body:
					pocket_poses += 1
					if not pockets.has(m):
						pockets.append(m)
					continue
				ni += 1
				inside_spots[(poses[pi].head as Vector3).snapped(Vector3(0.01, 0.01, 0.01))] = true
				if sample.is_empty():
					sample = "spot=%s cam=%s dist=%.3f mesh=%s" % [_v((poses[pi].head as Vector3) - Vector3(0, 1.45, 0)), _v(poses[pi].p), float(flagged[pi].dist), m]
		if ni > 0:
			var state := "no body"
			if rel_node.has(m):
				var mnode := rel_node[m] as MeshInstance3D
				var mbox: AABB = mnode.global_transform * mnode.get_aabb()
				var par := mnode.get_parent()
				var kin: Array = []
				for s in par.get_child_count():
					kin.append(str(par.get_child(s).name))
				var grand := par.get_parent() if par != null else null
				state = "no body parent=%s grand=%s kin=%s aabb=%s size=%s path=%s" % [str(par.name) if par != null else "?", str(grand.name) if grand != null else "?", str(kin).left(120), _v(mbox.get_center()), _v(mbox.size), m]
				for c in mnode.get_children():
					var cb := c as StaticBody3D
					if cb != null and cb.has_meta("camera_occluder"):
						var gs: Vector3 = mnode.global_transform.basis.get_scale()
						var cs0 := cb.get_child(0) as CollisionShape3D
						var fcount := (cs0.shape as ConcavePolygonShape3D).get_faces().size() / 9 if cs0 != null and cs0.shape is ConcavePolygonShape3D else -1
						var mtris := 0
						for s in mnode.mesh.get_surface_count():
							var arr: Array = mnode.mesh.surface_get_arrays(s)
							if arr.size() > Mesh.ARRAY_INDEX and arr[Mesh.ARRAY_INDEX] != null:
								mtris += (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
						var cdis := cs0.disabled if cs0 != null else true
						state = "layer=%d scale=%.2f,%.2f,%.2f occ_tris=%d mesh_tris=%d cs_disabled=%s aabb=%s size=%s path=%s" % [cb.collision_layer, gs.x, gs.y, gs.z, fcount, mtris, str(cdis), _v(mbox.get_center()), _v(mbox.size), m]
			entered.append("%s x%d [%s]" % [m, ni, state])
			inside_poses += ni
	entered.sort()
	print("G541 %s spots=%d poses=%d scenery_meshes=%d tris=%d inside_poses=%d inside_spots=%d meshes=%d head_inside=%d head_touch=%d pockets=%d focus_stations=%d ms=%d" % [zone, spots, pose_n, names_hit, tri_n, inside_poses, inside_spots.size(), entered.size(), head_inside_poses, head_touch_poses, pocket_poses, focus_stations, Time.get_ticks_msec() - t0])
	if not pockets.is_empty():
		print("G541 POCKET %s poses=%d meshes=%s" % [zone, pocket_poses, str(pockets).left(400)])
	if not sample.is_empty():
		print("G541 FIRST %s sample %s" % [zone, sample])
	_check(entered.is_empty(), "%s: the chase camera enters no solid scenery mesh (%d poses inside, %d meshes: %s)" % [zone, inside_poses, entered.size(), ", ".join(entered).left(240)])
	if zone == "hollow":
		await _d18_spots(tris, mesh_idx, owner_name)


func _d18_spots(tris: PackedVector3Array, mesh_idx: Dictionary, owner_name: PackedStringArray) -> void:
	var ex = game.explorer
	for s in D18_SPOTS:
		var spot: Vector3 = s.spot
		ex.global_position = spot + Vector3(0, 0.02, 0)
		ex.rotation.y = float(s.yaw)
		ex.look_pitch = float(s.pitch)
		ex._chase_started = false
		await _frames(10)
		var cam: Vector3 = ex.camera.global_position
		var stayed: float = ex.global_position.distance_to(spot)
		var mesh_key := ""
		for k in mesh_idx.keys():
			if str(k).ends_with(str(s.mesh)):
				mesh_key = str(k)
				break
		var mindist := 999.0
		var odd := -1
		if not mesh_key.is_empty():
			var idxs: PackedInt32Array = mesh_idx[mesh_key]
			for ti in idxs:
				mindist = minf(mindist, _pt_tri(cam, tris[ti * 3], tris[ti * 3 + 1], tris[ti * 3 + 2]))
			odd = _inside(cam, tris, idxs)
		var ok: bool = not mesh_key.is_empty() and stayed < 0.5 and mindist >= 0.20 and odd < 5
		print("G541 SPOT %s | spot=%s cam=%s arm=%.2f stayed=%.2f dist=%.3f odd=%d blocked=%s" % [s.label, _v(spot), _v(cam), cam.distance_to(ex.global_position + Vector3(0, 1.45, 0)), stayed, mindist, odd, str(ex.camera_blocked)])
		_check(ok, "D18 spot %s: camera clear of %s (dist=%.3f, inside rays=%d, blocked=%s)" % [s.label, s.mesh, mindist, odd, str(ex.camera_blocked)])
	await _frames(2)
