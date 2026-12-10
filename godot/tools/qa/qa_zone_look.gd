extends "res://tools/qa/qa_base.gd"

## Three questions, one run:
##   1. Is a world prop sitting proud at the bridge, the way the worn-path disc
##      sat at the spawn? List and hide every node within 3 m of the camera.
##   2. How far does the Meadow's look rig carry into the Grove? Three frames from
##      the arrival point, measured with the same ray mask. No restyling.
##   3. The bridge canopy step: leaves near the eye, the middle distance and the
##      sky, measured as three bands of one frame.
##
## Leaves have no collider. `storybook_scenery._build_trees()` draws every tree as
## a MultiMesh and adds only a trunk cylinder, so a physics ray passes through a
## leaf and reads "sky". The leaf test here is a segment test against each tree
## instance's own canopy box (the upper part of the tree AABB, trunk cut off), in
## the same 32x18 screen sample the ray mask uses. That is what the mask needed;
## the numbers below are not a guess.

const EYE := 1.45
const GRID := Vector2i(32, 18)
const NEAR_M := 6.0
const MID_M := 30.0
const RECT := Rect2(0.20, 0.88, 0.60, 0.10)

# [AABB canopy box in world space, tree node path]
var leaf_boxes: Array = []


func _scenario() -> void:
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	_check(explorer.active, "The world is playing (waited %d frames)" % waited)

	var bridge := Vector3(PondBridgeFrame.CENTRE.x, 0.0, PondBridgeFrame.CENTRE.z)
	if not ("--canopy-only" in OS.get_cmdline_user_args()):
		await _shot("bridge-near", bridge + Vector3(-9.0, 0.0, 5.0), bridge + Vector3(0.0, 0.9, 0.0))
		await _near_sweep("bridge")
	await _canopy_scan(bridge)
	if "--canopy-only" in OS.get_cmdline_user_args():
		return

	if await _travel("grove"):
		var at: Vector3 = explorer.global_position
		var forward := -explorer.global_transform.basis.z
		for i in 3:
			var yaw := (float(i) - 1.0) * 0.7
			var dir := forward.rotated(Vector3.UP, yaw)
			await _shot("grove-%d" % (i + 1), at, at + Vector3(dir.x, 0.0, dir.z) * 12.0 + Vector3(0, 0.6, 0))
	else:
		_check(false, "The probe reached the Grove")


# --- the bridge canopy ------------------------------------------------------


func _canopy_scan(bridge: Vector3) -> void:
	_collect_leaf_boxes()
	if leaf_boxes.is_empty():
		print("CANOPY no tree canopy boxes found; no leaf band is measurable")
		return
	# The straight bridge view first, for comparison with the old numbers.
	await _canopy_at("bridge-canopy", bridge + Vector3(-9.0, 0.0, 5.0), bridge + Vector3(0.0, 3.2, 0.0))
	var ranked: Array = []
	for entry in leaf_boxes:
		var centre: Vector3 = entry[4]
		var flat := Vector2(centre.x - bridge.x, centre.z - bridge.z).length()
		ranked.append([flat, centre, entry[3]])
	ranked.sort_custom(func(a, b): return a[0] < b[0])
	print("CANOPY_TREES near_bridge=%d" % ranked.size())
	var best_name := ""
	var best_leaves := 0.0
	var best_leaves_n := 0
	var best_mid := 0.0
	var best_sky := 0.0
	var best_stand := Vector3.ZERO
	var best_look := Vector3.ZERO
	var best_path := ""
	var tries := 0
	for i in mini(8, ranked.size()):
		var centre: Vector3 = ranked[i][1]
		var flat_from_bridge: float = ranked[i][0]
		if flat_from_bridge > 30.0:
			continue
		# Stand at the canopy's outer edge, facing its middle: a child who walks
		# under the tree looks up into leaves from here.
		var outward := Vector2(centre.x - bridge.x, centre.z - bridge.z)
		if outward.length() < 0.1:
			outward = Vector2(1.0, 0.0)
		outward = outward.normalized()
		# Far enough out to stand beside the canopy, not inside its own box: an
		# eye inside the box makes every ray a leaf and leaves no sky.
		var stand := Vector3(centre.x - outward.x * 4.2, 0.0, centre.z - outward.y * 4.2)
		var ground: float = game.island._ground_at(stand.x, stand.z)
		# Water and the deck are not a stand: keep to dry bank.
		if ground < -1.4:
			continue
		stand.y = ground
		var look := Vector3(centre.x, centre.y + 0.6, centre.z)
		var tag := "canopy-%d" % tries
		var got: Dictionary = await _canopy_at(tag, stand, look)
		tries += 1
		# A three-way split needs three populated bands: a frame that is 90%
		# one tree box has no middle and no sky to compare.
		var qualifies := int(got.get("leaves_n", 0)) >= 30 and int(got.get("mid_n", 0)) >= 30 and int(got.get("sky_n", 0)) >= 30
		print("CANOPY_STAND tag=%s stand=%s look=%s tree=%s bridge=%.1f m qualifies=%s" % [tag, str(stand.round()), str(look.round()), ranked[i][2], flat_from_bridge, str(qualifies)])
		if qualifies and int(got.get("leaves_n", 0)) > best_leaves_n:
			best_leaves_n = int(got.get("leaves_n", 0))
			best_leaves = float(got.get("leaves", 0.0))
			best_mid = float(got.get("mid", 0.0))
			best_sky = float(got.get("sky", 0.0))
			best_name = tag
			best_stand = stand
			best_look = look
			best_path = ranked[i][2]
		if tries >= 5:
			break
	if best_leaves_n == 0:
		print("CANOPY no stand put any tree canopy in the near %d m band; leaves stay unmeasured" % int(NEAR_M))
		return
	print("CANOPY_CHOSEN tag=%s stand=%s leaves=%.3f/%d (%.0f%%) mid=%.3f sky=%.3f" % [best_name, str(best_stand.round()), best_leaves, best_leaves_n, 100.0 * float(best_leaves_n) / float(GRID.x * GRID.y), best_mid, best_sky])
	# Return to the chosen stand before the hide check: the budget loop leaves
	# the camera at the last stand it tried.
	await _canopy_at(best_name + "-check", best_stand, best_look)
	# Name the tree, hide it, measure: if those pixels are leaves, the frame mean
	# must rise when the canopy goes and the sky shows through.
	await _canopy_hide(best_name + "-check", best_path)


func _canopy_hide(name: String, path: String) -> void:
	var node := root.get_node_or_null(path) as Node3D
	if node == null:
		print("CANOPY_HIDE name=%s path=%s node missing" % [name, path])
		return
	var before := _frame_mean()
	node.visible = false
	await _frames(8)
	for i in 8:
		await RenderingServer.frame_post_draw
	var after := _frame_mean()
	node.visible = true
	await _frames(4)
	print("CANOPY_HIDE name=%s path=%s frame=%.3f->%.3f delta=%+.3f" % [name, path, before, after, after - before])


func _frame_mean() -> float:
	var image: Image = root.get_texture().get_image()
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var count := 0
	for y in GRID.y:
		for x in GRID.x:
			var u := (float(x) + 0.5) / GRID.x
			var v := (float(y) + 0.5) / GRID.y
			var c := image.get_pixel(int(u * w) % w, int(v * h) % h)
			total += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			count += 1
	return total / maxf(float(count), 1.0)


## Every tree mesh instance, reduced to the upper canopy of its own box.
## The Meadow plants trees as GLB scene meshes (`meadow_world._plant_trees`),
## the Grove draws them as a MultiMesh; both carry the tree mesh's resource
## path, so the test keys on that and not on a node name.
##
## Each entry is [mesh-to-world inverse, canopy box in mesh space, mesh-to-world,
## node path, world centre]. The box stays in mesh space so a turned tree is not
## boxed by a loose world-aligned cube: that loose cube reports leaves over sky.
func _collect_leaf_boxes() -> void:
	leaf_boxes.clear()
	var nodes := 0
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null or not item.is_visible_in_tree():
			continue
		if not str(item.mesh.resource_path).contains("Tree"):
			continue
		_add_leaf(item.global_transform, item.mesh, str(item.get_path()))
		nodes += 1
	for node: Node in root.find_children("*", "MultiMeshInstance3D", true, false):
		var item := node as MultiMeshInstance3D
		if item == null or item.multimesh == null or item.multimesh.mesh == null:
			continue
		if not item.is_visible_in_tree():
			continue
		if not str(item.multimesh.mesh.resource_path).contains("Tree"):
			continue
		for i in item.multimesh.instance_count:
			_add_leaf(item.global_transform * item.multimesh.get_instance_transform(i), item.multimesh.mesh, str(item.get_path()))
		nodes += 1
	print("CANOPY_LEAVES nodes=%d boxes=%d" % [nodes, leaf_boxes.size()])
	for entry in leaf_boxes.slice(0, 4):
		var world_centre: Vector3 = entry[4]
		var xf: Transform3D = entry[2]
		var box: AABB = entry[1]
		print("CANOPY_BOX path=%s centre=%s size=%s" % [entry[3], str(world_centre.round()), str((xf * box).size.round())])


func _add_leaf(xf: Transform3D, mesh: Mesh, path: String) -> void:
	var local := mesh.get_aabb()
	if local.size == Vector3.ZERO:
		return
	var world: AABB = xf * local
	if maxf(world.size.x, maxf(world.size.y, world.size.z)) < 2.5:
		return
	# Trim the trunk: the tree's long axis is its up axis in mesh space.
	var up := 1
	if local.size.z > local.size.y:
		up = 2
	var trim := local.size[up] * 0.30
	var pos := local.position
	var size := local.size
	if up == 1:
		pos.y += trim
		size.y -= trim
	else:
		pos.z += trim
		size.z -= trim
	leaf_boxes.append([xf.affine_inverse(), AABB(pos, size), xf, path, world.get_center()])


func _canopy_at(name: String, stand: Vector3, look: Vector3) -> Dictionary:
	var ground: float = game.island._ground_at(stand.x, stand.z)
	explorer.global_position = Vector3(stand.x, ground + 0.05, stand.z)
	explorer.velocity = Vector3.ZERO
	_aim_at(look)
	explorer.camera.global_position = Vector3(stand.x, ground + EYE, stand.z)
	explorer.camera.look_at(look, Vector3.UP)
	explorer.camera.make_current()
	await _frames(20)
	for i in 10:
		await RenderingServer.frame_post_draw
	_ensure_playing()
	for i in 3:
		await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	image.save_png(out_dir.path_join(name + ".png"))
	return _canopy_mask(name, image)


## Three bands, one screen sample: leaves (a tree canopy box before anything
## else, within 6 m), middle (whatever is hit from 6 m to 30 m) and sky (no hit
## inside 30 m). The leaf node is named so the value is not a guess.
func _canopy_mask(name: String, image: Image) -> Dictionary:
	var camera: Camera3D = explorer.camera
	var view := camera.get_viewport().get_visible_rect().size
	var space := explorer.get_world_3d().direct_space_state
	var w := image.get_width()
	var h := image.get_height()
	var sums := {"leaves": 0.0, "near": 0.0, "mid": 0.0, "sky": 0.0}
	var counts := {"leaves": 0, "near": 0, "mid": 0, "sky": 0}
	var leaf_paths := {}
	var leaf_gaps: Array[float] = []
	# Only tree boxes near the eye can win a ray: prune so a frame stays cheap.
	var eye := camera.global_position
	var local_boxes: Array = []
	for entry in leaf_boxes:
		var centre: Vector3 = entry[4]
		if centre.distance_to(eye) <= 50.0:
			local_boxes.append(entry)
	for y in GRID.y:
		for x in GRID.x:
			var uv := Vector2((float(x) + 0.5) / GRID.x, (float(y) + 0.5) / GRID.y)
			var origin := camera.project_ray_origin(uv * view)
			var dir := camera.project_ray_normal(uv * view)
			var far := origin + dir * 400.0
			# Terrain is layer 4, props layer 1; ask for both.
			var query := PhysicsRayQueryParameters3D.create(origin, far, 1 | 4)
			query.exclude = [explorer.get_rid()]
			var hit := space.intersect_ray(query)
			var phys := 401.0
			if not hit.is_empty():
				phys = origin.distance_to(hit["position"])
			# A leaf is a canopy box the segment reaches before the physics hit.
			var leaf_gap := 1.0e9
			var leaf_path := ""
			for entry in local_boxes:
				var inv: Transform3D = entry[0]
				var box: AABB = entry[1]
				if box.has_point(inv * origin):
					continue
				# An eye inside a box would read every ray as a leaf.
				var local_hit: Variant = box.intersects_segment(inv * origin, inv * far)
				if local_hit == null:
					continue
				var xf: Transform3D = entry[2]
				var local_point: Vector3 = local_hit
				var point := xf * local_point
				var gap: float = origin.distance_to(point)
				if gap < leaf_gap:
					leaf_gap = gap
					leaf_path = entry[3]
			var kind := "sky"
			if leaf_gap < phys and leaf_gap <= MID_M:
				kind = "leaves" if leaf_gap <= NEAR_M else "mid"
				if leaf_gap <= NEAR_M:
					leaf_paths[leaf_path] = int(leaf_paths.get(leaf_path, 0)) + 1
					if leaf_gaps.size() < 3:
						leaf_gaps.append(leaf_gap)
			elif phys <= NEAR_M:
				kind = "near"
			elif phys <= MID_M:
				kind = "mid"
			var c := image.get_pixelv(Vector2i(clampi(int(uv.x * w), 0, w - 1), clampi(int(uv.y * h), 0, h - 1)))
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			sums[kind] += lum
			counts[kind] += 1
	var out := {}
	for kind: String in ["leaves", "near", "mid", "sky"]:
		out[kind] = sums[kind] / maxf(float(counts[kind]), 1.0)
		out[kind + "_n"] = counts[kind]
	var line := ""
	for kind: String in ["leaves", "near", "mid", "sky"]:
		line += "%s=%.3f/%d " % [kind, out[kind], out[kind + "_n"]]
	print("CANOPY name=%s %s" % [name, line])
	for path: String in leaf_paths:
		print("CANOPY_LEAF name=%s path=%s rays=%d" % [name, path, int(leaf_paths[path])])
	if not leaf_gaps.is_empty():
		print("CANOPY_GAP name=%s nearest_leaf=%.2f m" % [name, leaf_gaps[0]])
	return out


# --- the existing bridge and grove evidence ---------------------------------


func _shot(name: String, stand: Vector3, look: Vector3) -> void:
	var ground: float = game.island._ground_at(stand.x, stand.z)
	explorer.global_position = Vector3(stand.x, ground + 0.05, stand.z)
	explorer.velocity = Vector3.ZERO
	_aim_at(look)
	explorer.camera.global_position = Vector3(stand.x, ground + EYE, stand.z)
	explorer.camera.look_at(look, Vector3.UP)
	explorer.camera.make_current()
	await _frames(20)
	for i in 10:
		await RenderingServer.frame_post_draw
	_ensure_playing()
	for i in 3:
		await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	image.save_png(out_dir.path_join(name + ".png"))
	_mask(name, image)


func _mask(name: String, image: Image) -> void:
	var camera: Camera3D = explorer.camera
	var view := camera.get_viewport().get_visible_rect().size
	var w := image.get_width()
	var h := image.get_height()
	var groups := {}
	for y in GRID.y:
		for x in GRID.x:
			var uv := Vector2((float(x) + 0.5) / GRID.x, (float(y) + 0.5) / GRID.y)
			var origin := camera.project_ray_origin(uv * view)
			var dir := camera.project_ray_normal(uv * view)
			# Island terrain bodies sit on layer 4 (`island_runtime.gd`), so a
			# layer-1-only query reports every island floor as scenery. Ask for
			# both, and classify the terrain by its layer, not by its name.
			var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * 400.0, 1 | 4)
			query.exclude = [explorer.get_rid()]
			var hit := explorer.get_world_3d().direct_space_state.intersect_ray(query)
			var kind := "sky"
			if not hit.is_empty():
				var collider := hit["collider"] as Node
				var path := str(collider.get_path()) if collider != null else ""
				var body := collider as CollisionObject3D
				var on_terrain := body != null and (body.collision_layer & 4) != 0
				var distance: float = origin.distance_to(hit["position"])
				if on_terrain or path.contains("Ground") or path.contains("terrain"):
					kind = "near" if distance <= NEAR_M else "far"
				else:
					kind = "scenery"
			var c := image.get_pixelv(Vector2i(clampi(int(uv.x * w), 0, w - 1), clampi(int(uv.y * h), 0, h - 1)))
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			if not groups.has(kind):
				groups[kind] = [0.0, 0]
			groups[kind][0] += lum
			groups[kind][1] += 1
	var line := ""
	for kind: String in ["near", "far", "sky", "scenery"]:
		line += "%s=%.3f/%d " % [kind, groups[kind][0] / maxf(groups[kind][1], 1), groups[kind][1]] if groups.has(kind) else "%s=none/0 " % kind
	var near_mean: float = (groups["near"][0] / groups["near"][1]) if groups.has("near") else 0.0
	var sky_mean: float = (groups["sky"][0] / groups["sky"][1]) if groups.has("sky") else 0.0
	print("ZONE name=%s %s near_sky=%.2f file=%s" % [name, line, near_mean / maxf(sky_mean, 0.001), name + ".png"])


## Every node within 3 m of the camera, hidden one at a time, with the near mean.
func _near_sweep(tag: String) -> void:
	var eye: Vector3 = explorer.camera.global_position
	var pool: Array[Node3D] = []
	for node: Node in root.find_children("*", "Node3D", true, false):
		var item := node as Node3D
		if item == null or not item.is_visible_in_tree():
			continue
		if item.global_position.distance_to(eye) > 3.0:
			continue
		pool.append(item)
		print("ZONE_NEAR %s path=%s class=%s distance=%.2f" % [tag, str(item.get_path()), item.get_class(), item.global_position.distance_to(eye)])
	print("ZONE_NEAR %s count=%d" % [tag, pool.size()])
	for i in pool.size():
		var was := pool[i].visible
		pool[i].visible = false
		await _frames(6)
		for j in 10:
			await RenderingServer.frame_post_draw
		var image: Image = root.get_texture().get_image()
		var value := _region(image, RECT)
		print("ZONE_HIDE %s %d %s %s near=%.3f" % [tag, i, pool[i].get_class(), pool[i].name, value])
		pool[i].visible = was


func _region(image: Image, rect: Rect2) -> float:
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var count := 0
	for y in 10:
		for x in 12:
			var u := rect.position.x + rect.size.x * (float(x) + 0.5) / 12.0
			var v := rect.position.y + rect.size.y * (float(y) + 0.5) / 10.0
			var c := image.get_pixel(int(u * w) % w, int(v * h) % h)
			total += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			count += 1
	return total / maxf(count, 1)


func _travel(zone: String) -> bool:
	if game.island.id == zone:
		return true
	game.island.portal_reached.emit(zone)
	for i in 600:
		if game.island.id == zone:
			await _frames(90)
			return true
		await physics_frame
	return false
