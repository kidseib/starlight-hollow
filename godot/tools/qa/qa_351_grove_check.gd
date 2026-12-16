extends "res://tools/qa/qa_base.gd"

## Piece 351: checks the Grove read pass.
##   qa.ps1 -Out build/qa/351-grove-check -Scenario tools/qa/qa_351_grove_check.gd
## Verifies the new storybook shrine, the grove-only storycaps, the re-toned
## edge stones, the removed repeated scatter, and that no pickup, story item,
## portal or walk route was moved or blocked.

const EXPECT_BASES := {
	0: Vector3(-10.72692, 0.745082, 27.54461),
	18: Vector3(-7.803858, 0.75619, 22.31025),
	32: Vector3(3.836512, 1.551199, 12.8946),
	33: Vector3(5.116053, 0.766524, 24.42855),
	35: Vector3(-1.064918, 0.800193, 20.17796),
	36: Vector3(-6.829988, 0.799418, 10.18337),
}


func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 0.0001:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _path_points(def: Dictionary) -> Array[Vector2]:
	var spawn_arr: Array = def.get("spawn", [0, 0, 0])
	var spawn := Vector2(float(spawn_arr[0]), float(spawn_arr[2]))
	var stops: Array[Vector2] = []
	var lm: Dictionary = def.get("landmark", {})
	if lm.has("at"):
		stops.append(Vector2(float(lm.at[0]), float(lm.at[2])))
	for spec: Dictionary in def.get("stations", []):
		if spec.has("at"):
			stops.append(Vector2(float(spec.at[0]), float(spec.at[2])))
	var segs := []
	if not stops.is_empty():
		segs.append([spawn, stops[0]])
		for i in range(1, stops.size()):
			segs.append([stops[0], stops[i]])
	for spec: Dictionary in def.get("portals", []):
		if spec.has("at"):
			segs.append([spawn, Vector2(float(spec.at[0]), float(spec.at[2]))])
	for trail: Array in def.get("trails", []):
		segs.append([spawn, Vector2(float(trail[0]), float(trail[1]))])
	var pts: Array[Vector2] = []
	for seg in segs:
		var from: Vector2 = seg[0]
		var to: Vector2 = seg[1]
		var span := from.distance_to(to)
		if span < 3.0:
			continue
		var direction := (to - from) / span
		var normal := Vector2(-direction.y, direction.x)
		var bow := sin(float(abs(hash(Vector2i(from.round()))) % 1000) * 0.0063) * minf(span * 0.12, 2.6)
		for i in 65:
			var t := float(i) / 64.0
			pts.append(from.lerp(to, t) + normal * bow * sin(t * PI))
	return pts


func _is_terrain(collider: Object) -> bool:
	var node := collider as Node
	while node != null:
		var n := String(node.name)
		if n.contains("Walkable") or n.contains("WalkSurface") or n.contains("GroundCollision"):
			return true
		node = node.get_parent()
	return false


func _blockers(space: PhysicsDirectSpaceState3D, at: Vector2, gy: float, radius: float, heights: Array) -> Array[String]:
	var out: Array[String] = []
	for h in heights:
		var q := PhysicsShapeQueryParameters3D.new()
		var sh := SphereShape3D.new()
		sh.radius = radius
		q.shape = sh
		q.transform = Transform3D(Basis.IDENTITY, Vector3(at.x, gy + float(h), at.y))
		q.collision_mask = 1
		for hit in space.intersect_shape(q, 24):
			var col: Object = hit.get("collider")
			if col == null or _is_terrain(col):
				continue
			var node := col as Node
			var label := String(node.get_parent().name) + "/" + String(node.name)
			if not out.has(label):
				out.append(label)
	return out


func _mesh_nodes(root: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if root is MeshInstance3D:
		out.append(root as MeshInstance3D)
	for node in root.find_children("*", "MeshInstance3D", true, false):
		out.append(node as MeshInstance3D)
	return out


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.5)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	if not await _go("grove"):
		_check(false, "the probe reaches the Grove")
		return
	await _seconds(1.2)
	var island = game.island
	var def: Dictionary = island.definition
	var space: PhysicsDirectSpaceState3D = island.get_world_3d().direct_space_state

	# 1. The new landmark.
	var shrine := island.find_child("GroveStorybookShrine", true, false) as Node3D
	_check(shrine != null, "GroveStorybookShrine exists")
	var shrine_meshes: Array[MeshInstance3D] = []
	if shrine != null:
		shrine_meshes = _mesh_nodes(shrine)
	_check(shrine_meshes.size() == 1, "shrine is one mesh node (%d)" % shrine_meshes.size())
	if shrine_meshes.size() > 0:
		var sm: MeshInstance3D = shrine_meshes[0]
		var surfaces := sm.mesh.get_surface_count()
		_check(surfaces == 1, "shrine has one surface for one draw (%d)" % surfaces)
		var aabb := sm.get_aabb()
		var top := sm.global_transform * Vector3(aabb.position.x + aabb.size.x * 0.5, aabb.position.y + aabb.size.y, aabb.position.z + aabb.size.z * 0.5)
		var height := top.y - shrine.global_position.y
		_check(height > 8.0, "shrine top is %.2f m above its foot" % height)
		print("GROVE351_CHECK shrine_mesh=%s surfaces=%d height=%.2f scale=%.2f casts_shadow=%d" % [
			sm.name, surfaces, height, shrine.scale.x, int(sm.cast_shadow)])
	if shrine != null:
		_check(shrine.find_children("*", "CollisionObject3D", true, false).is_empty(), "shrine adds no collision body")
		_check(shrine.find_children("*", "ZapTarget", true, false).is_empty(), "shrine adds no ZapTarget")
		var spawn := AdventureContent.vec(def.spawn)
		var toward := spawn - shrine.global_position
		toward.y = 0.0
		var front := Vector3(sin(shrine.rotation.y), 0.0, cos(shrine.rotation.y))
		_check(front.dot(toward.normalized()) > 0.99, "shrine pages face the arrival (dot %.3f)" % front.dot(toward.normalized()))
		_check(absf(shrine.scale.x - 1.28) < 0.01, "shrine scale is 1.28")

	# 2. The storycap family.
	var caps := island.find_child("GroveStorycaps", true, false) as MultiMeshInstance3D
	_check(caps != null, "GroveStorycaps exists")
	if caps != null:
		var mm := caps.multimesh
		_check(mm != null and mm.instance_count == 11, "storycaps has 11 instances (%d)" % (mm.instance_count if mm != null else -1))
		_check(mm != null and mm.mesh != null and mm.mesh.get_surface_count() == 1, "storycap multi has one surface")
		_check(caps.find_children("*", "CollisionObject3D", true, false).is_empty(), "storycaps add no collision body")
		_check(caps.find_children("*", "ZapTarget", true, false).is_empty(), "storycaps add no ZapTarget")

	# 3. Re-toned edge stones and removed repeated scatter.
	var edges := island.find_child("GroveEdges", true, false) as MultiMeshInstance3D
	_check(edges != null and edges.multimesh.instance_count == 18, "GroveEdges still has 18 stones")
	if edges != null:
		var stone := edges.material_override as StandardMaterial3D
		var c := stone.albedo_color if stone != null else Color.WHITE
		_check(c.r < 0.32 and c.g > c.r + 0.08 and c.g > c.b, "GroveEdges are deep mossy green stone (%.2f, %.2f, %.2f)" % [c.r, c.g, c.b])
	var scenery: Node = null
	for child in island.get_children():
		if child.get_script() != null and String(child.get_script().resource_path).ends_with("storybook_scenery.gd"):
			scenery = child
	_check(scenery != null, "StorybookScenery exists")
	if scenery != null:
		var tiny_mush := 0
		var petals := 0
		for child in scenery.get_children():
			if child is MultiMeshInstance3D:
				var m: MultiMesh = (child as MultiMeshInstance3D).multimesh
				if m == null:
					continue
				if m.mesh is CylinderMesh and m.instance_count == 22:
					tiny_mush += 1
				if m.mesh is PlaneMesh:
					petals += 1
		_check(tiny_mush == 0, "Grove has no tiny repeated mushroom layers (%d)" % tiny_mush)
		_check(petals == 0, "Grove has no repeated petal layer (%d)" % petals)

	# 4. Pickups, story items and portals are where they were.
	var fun = island.fun_pass
	_check(fun != null, "FunPass exists")
	if fun != null:
		_check(fun.pickups.size() == 40, "Grove still has 40 fun pickups (%d)" % fun.pickups.size())
		var worst_shift := 0.0
		for idx: int in EXPECT_BASES:
			if idx < fun.pickups.size():
				var base: Vector3 = fun.pickups[idx].base
				var want: Vector3 = EXPECT_BASES[idx]
				worst_shift = maxf(worst_shift, Vector2(base.x - want.x, base.z - want.z).length())
		_check(worst_shift < 0.05, "sample pickup bases unchanged (worst %.3f m)" % worst_shift)
	var quest = island.quest
	_check(quest != null and quest.item_nodes.size() == 3 and String(quest.kind) == "letters",
		"Grove letters quest still has 3 items (%d, kind %s)" % [quest.item_nodes.size() if quest != null else -1, String(quest.kind) if quest != null else ""])
	_check(island.portals.size() == (def.portals as Array).size(), "portal count unchanged (%d)" % island.portals.size())

	# 5. Clearance: trail ribbon, pickups, static colliders.
	var pickups: Array[Vector3] = []
	if fun != null:
		for item in fun.pickups:
			pickups.append((item.node as Node3D).global_position)
	var path_pts := _path_points(def)
	var min_pick := 99.0
	for p in pickups:
		if shrine != null:
			min_pick = minf(min_pick, Vector2(p.x - shrine.global_position.x, p.z - shrine.global_position.z).length())
	var min_path := 99.0
	if shrine != null:
		for pp in path_pts:
			min_path = minf(min_path, pp.distance_to(Vector2(shrine.global_position.x, shrine.global_position.z)))
	var base_radius := 2.05 * 1.28
	var shrine_blockers := []
	if shrine != null:
		shrine_blockers = _blockers(space, Vector2(shrine.global_position.x, shrine.global_position.z),
			float(island._ground_at(shrine.global_position.x, shrine.global_position.z)), 2.62, [0.7, 1.4, 2.2, 3.2, 4.4, 5.6])
	_check(min_pick >= base_radius + 2.0, "shrine is %.2f m from the nearest pickup (needs %.2f)" % [min_pick, base_radius + 2.0])
	_check(min_path >= base_radius + 2.0, "shrine is %.2f m from the nearest trail centre (needs %.2f)" % [min_path, base_radius + 2.0])
	_check(shrine_blockers.is_empty(), "no non-terrain collider under the shrine dais (%s)" % str(shrine_blockers))
	var watcher_min := 99.0
	if shrine != null and island.get("watchers") != null:
		for w in island.watchers:
			if w is Node3D:
				watcher_min = minf(watcher_min, Vector2((w as Node3D).global_position.x - shrine.global_position.x, (w as Node3D).global_position.z - shrine.global_position.z).length())
	_check(watcher_min >= 3.2, "shrine is %.2f m from the nearest watcher stone (needs 3.2)" % watcher_min)

	var cap_pick := 99.0
	var cap_path := 99.0
	var cap_blocked := 0
	var cap_nearest := 0
	if caps != null:
		for i in caps.multimesh.instance_count:
			var p := caps.multimesh.get_instance_transform(i).origin
			var at2 := Vector2(p.x, p.z)
			var gy := float(island._ground_at(p.x, p.z))
			var this_pick := 99.0
			for pick in pickups:
				var d := Vector2(pick.x - p.x, pick.z - p.z).length()
				this_pick = minf(this_pick, d)
				if d < cap_pick:
					cap_pick = d
					cap_nearest = i
			var this_path := 99.0
			var near_pt := Vector2.ZERO
			for pp in path_pts:
				var pd := pp.distance_to(at2)
				if pd < this_path:
					this_path = pd
					near_pt = pp
			cap_path = minf(cap_path, this_path)
			var dais := Vector2(p.x - (-5.0), p.z - 1.0).length()
			var hits := _blockers(space, at2, gy, 0.60, [0.4, 0.9, 1.5])
			if not hits.is_empty():
				cap_blocked += 1
				print("GROVE351_CHECK cap_blocked i=%d at=(%.1f,%.1f) hits=%s" % [i, p.x, p.z, str(hits)])
			print("GROVE351_CAP i=%d at=(%.2f,%.2f) scale=%.2f pick=%.2f path=%.2f near=(%.2f,%.2f) dais=%.2f" % [
				i, p.x, p.z, caps.multimesh.get_instance_transform(i).basis.get_scale().x, this_pick, this_path, near_pt.x, near_pt.y, dais])
	print("GROVE351_CHECK clearances shrine_pick=%.2f shrine_path=%.2f watcher=%.2f cap_pick=%.2f(i=%d) cap_path=%.2f cap_blocked=%d" % [
		min_pick, min_path, watcher_min, cap_pick, cap_nearest, cap_path, cap_blocked])
	_check(cap_pick >= 2.2, "storycaps stay %.2f m from the nearest pickup (needs 2.2)" % cap_pick)
	_check(cap_path >= 2.2, "storycaps stay %.2f m from the nearest trail centre (needs 2.2)" % cap_path)
	_check(cap_blocked == 0, "no storycap overlaps a non-terrain collider (%d)" % cap_blocked)

	# 6. The landmark is in the first main-line frame and in the centre-path frame.
	explorer.third_person = true
	if shrine != null:
		var gy_shrine := float(island._ground_at(shrine.global_position.x, shrine.global_position.z))
		var book_mid := Vector3(shrine.global_position.x, gy_shrine + 3.4 * 1.28, shrine.global_position.z)
		var quill_top := Vector3(shrine.global_position.x, gy_shrine + 8.2 * 1.28, shrine.global_position.z)
		var main_ground := float(island._ground_at(0.0, 30.0))
		explorer.set_active(true)
		explorer.global_position = Vector3(0.0, main_ground + 0.12, 30.0)
		explorer.velocity = Vector3.ZERO
		_aim_at(Vector3(0.0, float(island._ground_at(0.0, 0.0)) + 2.4, 0.0))
		await _seconds(0.5)
		explorer.camera.make_current()
		await _frames(6)
		var main_book: bool = explorer.camera.is_position_in_frustum(book_mid)
		var main_quill: bool = explorer.camera.is_position_in_frustum(quill_top)
		_check(main_book, "shrine book is in the arrival main-line frame")
		_check(main_quill, "shrine quill top is in the arrival main-line frame")
		print("GROVE351_CHECK frustum_main book=%s quill_top=%s" % [str(main_book), str(main_quill)])
		var approach_ground := float(island._ground_at(2.8, 11.0))
		explorer.global_position = Vector3(2.8, approach_ground + 0.12, 11.0)
		explorer.velocity = Vector3.ZERO
		_aim_at(Vector3(shrine.global_position.x, gy_shrine + 3.4, shrine.global_position.z))
		await _seconds(0.5)
		explorer.camera.make_current()
		await _frames(6)
		var approach_book: bool = explorer.camera.is_position_in_frustum(book_mid)
		var shaft_point := Vector3(shrine.global_position.x, gy_shrine + 6.6 * 1.28, shrine.global_position.z)
		var approach_shaft: bool = explorer.camera.is_position_in_frustum(shaft_point)
		var approach_quill: bool = explorer.camera.is_position_in_frustum(quill_top)
		var ndc_top: Vector2 = explorer.camera.unproject_position(quill_top)
		_check(approach_book, "shrine book is in the centre-path frame")
		_check(approach_shaft, "shrine upper quill shaft is in the centre-path frame")
		print("GROVE351_CHECK frustum_approach book=%s upper_shaft=%s quill_top_in=%s quill_top_screen=(%.1f,%.1f) viewport=(%.0f,%.0f)" % [
			str(approach_book), str(approach_shaft), str(approach_quill), ndc_top.x, ndc_top.y,
			root.get_visible_rect().size.x, root.get_visible_rect().size.y])
	_check(true, "Grove read check done")
