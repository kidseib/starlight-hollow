extends "res://tools/qa/qa_base.gd"

## Piece 356: checks the Cove read pass.
##   qa.ps1 -Out build/qa/356-cove-check -Scenario tools/qa/qa_356_cove_check.gd
## Verifies the new sea, rock shelves, sea rocks, strand line, rowboat, net
## poles and jetty; that none adds a collider, ZapTarget or light; that the
## lighthouse stays at (0, 14) and stays taller than every new prop; that every
## new object keeps clear of trails (1.4 m from the ribbon edge), pickups
## (outside the 1.45 m take circle), the sea-glass find (2.6 m touch), the
## portal trigger (2.35 m) and the other Cove objects; that the sea is clearly
## sea coloured; and that the main line, the sea-glass find and the dark lantern
## still work with real input.
##
## 360: the completion guard in qa_base.gd is universal (default false). This
## probe calls `_complete()` on the last line of `_scenario()`, so a runtime
## script error aborts the scenario, leaves the stamp false, records a FAIL and
## exits 1. A probe that ends early on purpose must call `_allow_early_exit()`.

const NEW_NODES := ["CoveSea", "CoveRockShelves", "CoveSeaRocks", "CoveStrandDriftwood", "CoveStrandWeed", "CoveStrandShells", "CoveRowboat", "CoveNetPoles", "CoveJetty"]
const MAX_RIBBON_HALF := 1.37
const TAKE_CIRCLE := 1.45
const FIND_TOUCH := 2.6
const PORTAL_TRIGGER := 2.35
const SEA_LEVEL := -1.5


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


func _mesh_nodes(root: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if root is MeshInstance3D:
		out.append(root as MeshInstance3D)
	for node in root.find_children("*", "MeshInstance3D", true, false):
		out.append(node as MeshInstance3D)
	return out


## 358: every geometry node under the new art, including MultiMeshInstance3D.
## `_mesh_nodes()` returns only MeshInstance3D (the six MultiMeshes in the coast
## pass are not MeshInstance3D), so the old shadow check was vacuous for them.
## Both MeshInstance3D and MultiMeshInstance3D inherit GeometryInstance3D, which
## is where cast_shadow lives.
func _geometry_nodes(root: Node) -> Array[GeometryInstance3D]:
	var out: Array[GeometryInstance3D] = []
	if root is GeometryInstance3D:
		out.append(root as GeometryInstance3D)
	for node in root.find_children("*", "GeometryInstance3D", true, false):
		out.append(node as GeometryInstance3D)
	return out


func _footprint(aabb: AABB, xf: Transform3D) -> float:
	var sc := xf.basis.get_scale()
	return 0.5 * maxf(aabb.size.x, aabb.size.z) * maxf(absf(sc.x), absf(sc.z))


func _top_of(aabb: AABB, xf: Transform3D) -> float:
	var sc := xf.basis.get_scale()
	return xf.origin.y + (aabb.position.y + aabb.size.y) * absf(sc.y)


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
	if not await _go("cove"):
		_check(false, "the probe reaches the Cove")
		return
	await _seconds(1.2)
	var island = game.island
	var def: Dictionary = island.definition
	var path_pts := _path_points(def)

	# 1. New nodes exist and add no collider, ZapTarget, light or particle node.
	var shadow_geom := 0
	var shadow_mesh := 0
	var shadow_mm := 0
	var shadow_all_off := true
	for node_name: String in NEW_NODES:
		var node := island.find_child(node_name, true, false) as Node3D
		_check(node != null, node_name + " exists")
		if node == null:
			continue
		if node_name == "CoveJetty":
			# 652: the jetty is the one coast prop the child walks on. Its walk
			# collider is exactly one StaticBody3D (layer 1) with one box shape
			# for the deck; its only other body is the camera occluder (layer
			# 128, camera only), which was already there. Nothing else.
			var deck_ok := false
			var other_ok := true
			for body in node.find_children("*", "CollisionObject3D", true, false):
				if body.name == "CoveJettyDeck" and body is StaticBody3D and body.collision_layer == 1:
					var shapes := body.find_children("*", "CollisionShape3D", true, false)
					deck_ok = shapes.size() == 1 and (shapes[0] as CollisionShape3D).shape is BoxShape3D
				elif body.has_meta("camera_occluder") and body.collision_layer == 128:
					pass
				else:
					other_ok = false
			_check(deck_ok and other_ok, node_name + " carries one deck collider and no other collision body")
		else:
			_check(node.find_children("*", "CollisionObject3D", true, false).is_empty(), node_name + " adds no collision body")
		_check(node.find_children("*", "ZapTarget", true, false).is_empty(), node_name + " adds no ZapTarget")
		_check(node.find_children("*", "Light3D", true, false).is_empty(), node_name + " adds no light")
		_check(node.find_children("*", "CPUParticles3D", true, false).is_empty() and node.find_children("*", "GPUParticles3D", true, false).is_empty(), node_name + " adds no particles")
		var geom := _geometry_nodes(node)
		var shadows_off := not geom.is_empty()
		for item in geom:
			shadow_geom += 1
			if item is MultiMeshInstance3D:
				shadow_mm += 1
			elif item is MeshInstance3D:
				shadow_mesh += 1
			if item.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				shadows_off = false
				shadow_all_off = false
		_check(shadows_off, node_name + " casts no shadow (geometry nodes %d)" % geom.size())
	print("COVE356_SHADOW geometry_nodes=%d mesh_nodes=%d multimesh_nodes=%d all_shadow_off=%s" % [
		shadow_geom, shadow_mesh, shadow_mm, str(shadow_all_off),
	])

	# 2. The sea: one surface, vertex colours, sea-coloured bands, below the plateau.
	var sea := island.find_child("CoveSea", true, false) as Node3D
	_check(sea != null, "CoveSea exists")
	if sea != null:
		var sea_meshes := _mesh_nodes(sea)
		_check(sea_meshes.size() == 1, "CoveSea is one mesh node (%d)" % sea_meshes.size())
		if sea_meshes.size() > 0:
			var sea_mesh: Mesh = sea_meshes[0].mesh
			_check(sea_mesh.get_surface_count() == 1, "CoveSea has one surface (%d)" % sea_mesh.get_surface_count())
			var arrays := sea_mesh.surface_get_arrays(0)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			_check(cols.size() == verts.size() and cols.size() > 0, "CoveSea carries vertex colours (%d of %d)" % [cols.size(), verts.size()])
			var max_r := 0.0
			var foam := false
			var shallow := false
			var deep := false
			for i in verts.size():
				var r := Vector2(verts[i].x, verts[i].z).length()
				max_r = maxf(max_r, r)
				if i >= cols.size():
					continue
				var c := cols[i]
				if c.r > 0.30 and c.g - c.r > 0.25 and c.b - c.r > 0.20:
					foam = true
				if c.g - c.r > 0.35 and c.b - c.r > 0.35 and c.g > 0.50:
					shallow = true
				if c.b > c.g + 0.08 and c.g > c.r + 0.04 and c.b > 0.20:
					deep = true
			_check(max_r > 240.0, "CoveSea reaches the horizon (radius %.1f m)" % max_r)
			_check(foam, "CoveSea has a pale foam band at the shore")
			_check(shallow, "CoveSea has a bright shallow turquoise band (clearly sea, not sky)")
			_check(deep, "CoveSea deepens to blue at the horizon")
			_check(absf(sea.global_position.y - SEA_LEVEL) < 0.01, "CoveSea sits at y=%.2f" % sea.global_position.y)
			_check(sea.global_position.y < 0.0, "CoveSea is below the plateau")

	# 3. The lighthouse stays at (0, 14) and stays the tallest thing.
	var lighthouse := island.find_child("CoveLighthouse", true, false) as Node3D
	_check(lighthouse != null, "CoveLighthouse exists")
	var lighthouse_top := -INF
	if lighthouse != null:
		_check(Vector2(lighthouse.global_position.x, lighthouse.global_position.z).distance_to(Vector2(0.0, 14.0)) < 0.05,
			"lighthouse stays at (0, 14) (%.2f, %.2f)" % [lighthouse.global_position.x, lighthouse.global_position.z])
		var lighthouse_ground := float(island._terrain_height(0.0, 14.0))
		_check(absf(lighthouse.global_position.y - lighthouse_ground) < 0.12,
			"lighthouse foot stays on the ground (y %.2f vs %.2f)" % [lighthouse.global_position.y, lighthouse_ground])
		for item in _mesh_nodes(lighthouse):
			var aabb := item.get_aabb()
			var top := (item.global_transform * Vector3(aabb.position.x + aabb.size.x * 0.5, aabb.position.y + aabb.size.y, aabb.position.z + aabb.size.z * 0.5)).y
			lighthouse_top = maxf(lighthouse_top, top)
		_check(lighthouse_top > 7.0 and lighthouse_top - lighthouse.global_position.y > 6.0,
			"lighthouse top is %.2f m above sea datum and %.2f m above its foot" % [lighthouse_top, lighthouse_top - lighthouse.global_position.y])

	# 4. Collect every new object instance with its footprint radius and top.
	var objects: Array = []
	for node_name: String in ["CoveRockShelves", "CoveSeaRocks", "CoveStrandDriftwood", "CoveStrandWeed", "CoveStrandShells", "CoveNetPoles"]:
		var node := island.find_child(node_name, true, false) as MultiMeshInstance3D
		if node == null or node.multimesh == null:
			continue
		var mm: MultiMesh = node.multimesh
		var aabb := mm.mesh.get_aabb()
		for i in mm.instance_count:
			var xf := mm.get_instance_transform(i)
			objects.append({
				"name": node_name, "pos": xf.origin, "radius": _footprint(aabb, xf), "top": _top_of(aabb, xf),
			})
	for node_name: String in ["CoveRowboat", "CoveJetty"]:
		var node := island.find_child(node_name, true, false) as Node3D
		if node == null:
			continue
		for item in _mesh_nodes(node):
			var aabb := item.get_aabb()
			var xf := item.global_transform
			objects.append({
				"name": node_name, "pos": node.global_position, "radius": _footprint(aabb, xf), "top": _top_of(aabb, xf),
			})
	var max_new_top := -INF
	for obj in objects:
		max_new_top = maxf(max_new_top, float(obj.top))
	_check(lighthouse_top > max_new_top + 2.0, "lighthouse (top %.2f) stays taller than every new prop (new top %.2f)" % [lighthouse_top, max_new_top])

	# 5. Clearances: trails, pickups, find, portal, other Cove objects.
	var pickups: Array = []
	for spec in def.get("sparkles", []):
		if spec is Array:
			pickups.append([Vector2(float(spec[0]), float(spec[2])), "sparkle"])
	for spec: Dictionary in def.get("secrets", []):
		if spec.has("at"):
			pickups.append([Vector2(float(spec.at[0]), float(spec.at[2])), "secret"])
	if def.has("shard"):
		var sh: Array = def.shard
		pickups.append([Vector2(float(sh[0]), float(sh[2])), "shard"])
	for item in island.curios:
		var model := item.get("model") as Node3D
		if model != null:
			pickups.append([Vector2(model.global_position.x, model.global_position.z), "curio"])
	var find: FoundSecret = null
	for item in island.finds:
		if item is FoundSecret:
			find = item as FoundSecret
			break
	_check(find != null, "the sea-glass find exists")
	var find_at := Vector2(14.0, 6.0)
	if find != null:
		var fc := find.centre()
		_check(Vector2(fc.x - find_at.x, fc.z - find_at.y).length() < 0.05, "sea-glass find stays at (14, 6) (%.2f, %.2f)" % [fc.x, fc.z])
		_check(not find.taken, "sea-glass find starts untaken")
	var portal_at := Vector2(0.0, 46.0)
	for spec: Dictionary in def.get("portals", []):
		if spec.has("at"):
			portal_at = Vector2(float(spec.at[0]), float(spec.at[2]))
	var others: Array = []
	for spec: Dictionary in def.get("friends", []):
		if spec.has("at"):
			others.append([Vector2(float(spec.at[0]), float(spec.at[2])), "friend"])
	for spec: Dictionary in def.get("stations", []):
		if spec.has("at"):
			others.append([Vector2(float(spec.at[0]), float(spec.at[2])), "station"])
	for spec: Dictionary in def.get("puzzles", []):
		if spec.has("at"):
			others.append([Vector2(float(spec.at[0]), float(spec.at[2])), "puzzle"])
	var lm: Dictionary = def.get("landmark", {})
	if lm.has("at"):
		others.append([Vector2(float(lm.at[0]), float(lm.at[2])), "landmark"])
	if is_instance_valid(island.zone_lantern):
		others.append([Vector2(island.zone_lantern.global_position.x, island.zone_lantern.global_position.z), "lantern"])
	if is_instance_valid(island.beachcomber):
		others.append([Vector2(island.beachcomber.global_position.x, island.beachcomber.global_position.z), "beachcomber"])

	var min_trail := 99.0
	var min_trail_name := ""
	var min_pick := 99.0
	var min_pick_name := ""
	var min_find := 99.0
	var min_find_name := ""
	var min_portal := 99.0
	var min_portal_name := ""
	var min_other := 99.0
	var min_other_name := ""
	for obj in objects:
		var at := Vector2(obj.pos.x, obj.pos.z)
		var radius: float = obj.radius
		var name: String = obj.name
		var trail_gap := 99.0
		for pp in path_pts:
			trail_gap = minf(trail_gap, pp.distance_to(at))
		trail_gap -= MAX_RIBBON_HALF + radius
		if trail_gap < min_trail:
			min_trail = trail_gap
			min_trail_name = name
		for pick in pickups:
			var gap: float = (pick[0] as Vector2).distance_to(at) - radius
			if gap < min_pick:
				min_pick = gap
				min_pick_name = "%s/%s" % [name, String(pick[1])]
		if find != null:
			var fgap := Vector2(find.centre().x, find.centre().z).distance_to(at) - radius
			if fgap < min_find:
				min_find = fgap
				min_find_name = name
		var pgap := portal_at.distance_to(at) - radius
		if pgap < min_portal:
			min_portal = pgap
			min_portal_name = name
		for other in others:
			var ogap: float = (other[0] as Vector2).distance_to(at) - radius
			if ogap < min_other:
				min_other = ogap
				min_other_name = "%s/%s" % [name, String(other[1])]
	print("COVE356_CHECK objects=%d min_trail=%.2f(%s) min_pick=%.2f(%s) min_find=%.2f(%s) min_portal=%.2f(%s) min_other=%.2f(%s)" % [
		objects.size(), min_trail, min_trail_name, min_pick, min_pick_name, min_find, min_find_name,
		min_portal, min_portal_name, min_other, min_other_name,
	])
	_check(min_trail >= 1.4, "every new object keeps %.2f m from the trail ribbon edge (needs 1.4, %s)" % [min_trail, min_trail_name])
	_check(min_pick >= TAKE_CIRCLE, "every new object stays %.2f m outside the take circle (needs 1.45, %s)" % [min_pick, min_pick_name])
	_check(min_find >= FIND_TOUCH, "every new object stays %.2f m from the sea-glass find (needs 2.6, %s)" % [min_find, min_find_name])
	_check(min_portal >= PORTAL_TRIGGER, "every new object stays %.2f m from the portal trigger (needs 2.35, %s)" % [min_portal, min_portal_name])
	_check(min_other >= 1.5, "every new object stays %.2f m from the other Cove objects (needs 1.5, %s)" % [min_other, min_other_name])

	# 6. Story lines unchanged and still six or fewer.
	var story_lines := 0
	var story: Dictionary = def.get("story", {})
	for key in ["intro", "outro"]:
		if story.has(key):
			story_lines += 1
	if lm.has("wonder"):
		story_lines += 1
	_check(story_lines <= 6, "Cove story lines stay at %d (six or fewer)" % story_lines)
	_check(String(story.get("intro", ["", ""])[0]) == "story-cove-arrive" and String(story.get("outro", ["", ""])[0]) == "story-cove-complete",
		"Cove intro and outro lines are unchanged")

	# 7. Real-input walk: main line to the lighthouse, the sea-glass find, the dark lantern.
	_ensure_playing()
	explorer.third_person = true
	var spawn_ground := float(island._ground_at(0.0, 32.0))
	explorer.global_position = Vector3(0.0, spawn_ground + 0.12, 32.0)
	explorer.velocity = Vector3.ZERO
	await _frames(6)
	var reached_lighthouse := await _walk_to(Vector3(0.0, float(island._ground_at(0.0, 17.0)), 17.0), 1.4, 20.0)
	_check(reached_lighthouse, "the child walks the main line to the lighthouse (at %.1f, %.1f)" % [explorer.global_position.x, explorer.global_position.z])
	var find_ground := float(island._ground_at(14.0, 7.5))
	var reached_find := await _walk_to(Vector3(14.0, find_ground, 7.5), 0.45, 25.0)
	_check(reached_find, "the child walks to the sea-glass find (at %.1f, %.1f)" % [explorer.global_position.x, explorer.global_position.z])
	if find != null:
		var gap := find.flat_gap()
		_check(gap <= FoundSecret.REACH, "the sea-glass find is in reach (%.2f m, needs %.2f)" % [gap, FoundSecret.REACH])
		_check(find.prompt_text() != "", "the sea-glass find shows its prompt")
		_key(KEY_E, true)
		await _seconds(1.1)
		_key(KEY_E, false)
		await _frames(6)
		_check(find.taken, "holding the hand takes the sea-glass find")
	var lantern: ZoneLantern = island.zone_lantern
	_check(lantern != null, "the Cove dark lantern exists")
	if lantern != null:
		_check(Vector2(lantern.point().x, lantern.point().z).distance_to(Vector2(0.0, 36.0)) < 0.05, "the dark lantern stays at (0, 36)")
		_check(not lantern.is_lit, "the dark lantern starts dark")
		var back_ground := float(island._ground_at(0.0, 24.0))
		await _walk_to(Vector3(0.0, back_ground, 24.0), 1.4, 25.0)
		var lantern_ground := float(island._ground_at(0.0, 34.5))
		await _walk_to(Vector3(0.0, lantern_ground, 34.5), 1.0, 20.0)
		# 589: since 491 the third-person shot follows the chase camera centre ray;
		# aim the shot the way the game aims it, not the old head ray.
		_aim_shot_at(lantern.global_position + Vector3(0.0, 1.72, 0.0))
		await _frames(10)
		_key(KEY_E, true)
		await _seconds(1.5)
		_key(KEY_E, false)
		await _frames(6)
		_check(lantern.is_lit, "holding the hand lights the dark lantern")
	_check(true, "Cove read check done")
	_complete()
