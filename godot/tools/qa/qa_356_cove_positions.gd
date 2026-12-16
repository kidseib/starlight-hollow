extends "res://tools/qa/qa_base.gd"

## Piece 356: prints the Cove's shared-stream scenery positions and every Cove
## pickup, find, secret, curio, shard, portal, lantern, station, friend and
## beachcomber position so the clean pre-356 tree (f2750c8) and the 356 tree can
## be diffed line for line. Covers the tree colliders, both ridge rings, all 56
## cloud puffs, the shared random generator state, and the Cove's own objects.
##
##   qa.ps1 -Out build/qa/356-positions-before -Scenario tools/qa/qa_356_cove_positions.gd
##   qa.ps1 -Out build/qa/356-positions-after  -Scenario tools/qa/qa_356_cove_positions.gd
##
## 358: section 4 iterates the `island.secrets` Dictionary by sorted key (it used
## to index it as an array and crash at line 121). The probe also overrides
## `_scenario_completed()`: a script error that aborts the scenario leaves the
## completion flag false, and qa_base's runner records a FAIL and exits 1.

var _completed := false


func _scenario_completed() -> bool:
	return _completed


func _scenery(island: Node) -> Node:
	for child in island.get_children():
		if child.get_script() != null and String(child.get_script().resource_path).ends_with("storybook_scenery.gd"):
			return child
	return null


func _vec(v: Vector3) -> String:
	return "%.4f,%.4f,%.4f" % [v.x, v.y, v.z]


func _tree_sort(a: Dictionary, b: Dictionary) -> bool:
	var pa: Vector3 = a.pos
	var pb: Vector3 = b.pos
	if absf(pa.x - pb.x) > 0.00005:
		return pa.x < pb.x
	if absf(pa.z - pb.z) > 0.00005:
		return pa.z < pb.z
	return pa.y < pb.y


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	if not await _go("cove"):
		_check(false, "the probe reaches the Cove")
		return
	await _seconds(1.2)
	var island = game.island
	var def: Dictionary = island.definition
	var scenery := _scenery(island)
	_check(scenery != null, "StorybookScenery exists")
	if scenery == null:
		return
	print("POS356_ZONE zone=%s children=%d rng_state=%d" % [String(island.id), scenery.get_child_count(), scenery.rng.state])
	var layer_index := 0
	for child in scenery.get_children():
		var detail := ""
		if child is MultiMeshInstance3D:
			var mm0: MultiMesh = (child as MultiMeshInstance3D).multimesh
			if mm0 != null:
				detail = "instances=%d" % mm0.instance_count
		print("POS356_LAYER i=%d class=%s name=%s %s" % [layer_index, child.get_class(), String(child.name), detail])
		layer_index += 1

	# 1. Tree colliders: StaticBody3D under the scenery with a cylinder shape.
	var trees: Array = []
	for child in scenery.get_children():
		if child is StaticBody3D:
			for sub in child.get_children():
				if sub is CollisionShape3D and sub.shape is CylinderShape3D:
					var cyl: CylinderShape3D = sub.shape
					trees.append({"pos": (child as Node3D).position, "r": cyl.radius, "h": cyl.height})
	trees.sort_custom(_tree_sort)
	print("POS356_TREES count=%d" % trees.size())
	for i in trees.size():
		var t: Dictionary = trees[i]
		print("POS356_TREE i=%d pos=%s r=%.4f h=%.4f" % [i, _vec(t.pos), float(t.r), float(t.h)])

	# 2. Both ridge rings use the haze ShaderMaterial.
	var rings: Array = []
	for child in scenery.get_children():
		if child is MultiMeshInstance3D and child.material_override is ShaderMaterial:
			rings.append(child)
	print("POS356_RINGS count=%d" % rings.size())
	for ri in rings.size():
		var ring_node: MultiMeshInstance3D = rings[ri]
		var ring_mm: MultiMesh = ring_node.multimesh
		print("POS356_RING i=%d instances=%d" % [ri, ring_mm.instance_count])
		for k in ring_mm.instance_count:
			var xf := ring_mm.get_instance_transform(k)
			var c := ring_mm.get_instance_color(k)
			print("POS356_RING_INSTANCE ring=%d i=%d pos=%s scale=%s color=%.4f,%.4f,%.4f" % [
				ri, k, _vec(xf.origin), _vec(xf.basis.get_scale()), c.r, c.g, c.b,
			])

	# 3. Cloud layer: the 56-instance MultiMesh on the 12-segment sphere.
	var clouds: MultiMeshInstance3D = null
	for child in scenery.get_children():
		if child is MultiMeshInstance3D:
			var m: MultiMesh = child.multimesh
			if m != null and m.instance_count == 56 and m.mesh is SphereMesh and (m.mesh as SphereMesh).radial_segments == 12:
				clouds = child
				break
	_check(clouds != null, "the 56-puff cloud layer exists")
	if clouds != null:
		var cm: MultiMesh = clouds.multimesh
		print("POS356_CLOUDS count=%d" % cm.instance_count)
		for k in cm.instance_count:
			var xf2 := cm.get_instance_transform(k)
			print("POS356_CLOUD i=%d pos=%s scale=%s" % [k, _vec(xf2.origin), _vec(xf2.basis.get_scale())])

	# 4. Cove objects: sparkles, secrets, find, curios, shard, portal, lantern,
	#    stations, puzzles, friends, beachcomber.
	var fun = island.fun_pass
	# The Cove has no FunPass stream (it is null here, as the 357 audit probe
	# showed), so print the pickups only when the mesh stream exists.
	if fun != null:
		print("POS356_PICKUPS count=%d" % fun.pickups.size())
		for i in fun.pickups.size():
			var base: Vector3 = fun.pickups[i].base
			print("POS356_PICKUP i=%d base=%s" % [i, _vec(base)])
	var secret_keys: Array = island.secrets.keys()
	secret_keys.sort()
	print("POS356_SECRETS count=%d" % secret_keys.size())
	for key in secret_keys:
		var secret := island.secrets[key] as Node3D
		if secret != null:
			print("POS356_SECRET id=%s pos=%s" % [String(key), _vec(secret.global_position)])
	_check(secret_keys.size() > 0, "the Cove secrets are printed by key (%d)" % secret_keys.size())
	print("POS356_FINDS count=%d" % island.finds.size())
	for i in island.finds.size():
		var find := island.finds[i] as FoundSecret
		if find != null:
			print("POS356_FIND i=%d pos=%s centre=%s taken=%s" % [i, _vec(find.global_position), _vec(find.centre()), str(find.taken)])
	var cove_find: FoundSecret = null
	for i in island.finds.size():
		if island.finds[i] is FoundSecret:
			cove_find = island.finds[i] as FoundSecret
			break
	_check(cove_find != null, "the sea-glass find exists")
	if cove_find != null:
		var centre := cove_find.centre()
		_check(absf(centre.x - 14.0) < 0.05 and absf(centre.z - 6.0) < 0.05, "the sea-glass find stays at (14, 6) (%.2f, %.2f)" % [centre.x, centre.z])
		_check(not cove_find.taken, "the sea-glass find starts untaken")
	print("POS356_CURIOS count=%d" % island.curios.size())
	for i in island.curios.size():
		var item: Dictionary = island.curios[i]
		var model := item.get("model") as Node3D
		if model != null:
			print("POS356_CURIO i=%d name=%s pos=%s" % [i, String(model.name), _vec(model.global_position)])
	print("POS356_PORTALS count=%d" % island.portals.size())
	for i in island.portals.size():
		var portal := island.portals[i] as Node3D
		if portal != null:
			print("POS356_PORTAL i=%d pos=%s" % [i, _vec(portal.global_position)])
	_check(is_instance_valid(island.zone_lantern), "the Cove lantern exists")
	if is_instance_valid(island.zone_lantern):
		print("POS356_LANTERN pos=%s point=%s lit=%s" % [
			_vec(island.zone_lantern.global_position), _vec(island.zone_lantern.point()),
			str(island.zone_lantern.is_lit),
		])
		var lantern_at: Vector3 = island.zone_lantern.point()
		_check(absf(lantern_at.x) < 0.05 and absf(lantern_at.z - 36.0) < 0.05, "the dark lantern stays at (0, 36) (%.2f, %.2f)" % [lantern_at.x, lantern_at.z])
		_check(not island.zone_lantern.is_lit, "the dark lantern starts dark")
	print("POS356_STATIONS count=%d" % island.lessons.size())
	for i in island.lessons.size():
		var lesson := island.lessons[i] as Node3D
		if lesson != null:
			print("POS356_STATION i=%d name=%s pos=%s" % [i, String(lesson.name), _vec(lesson.global_position)])
	print("POS356_FRIENDS count=%d" % island.friends.size())
	var friend_defs: Array = def.get("friends", [])
	for i in island.friends.size():
		var friend := island.friends[i] as Node3D
		if friend != null:
			# X/Z are static; Y carries the existing idle bob, so print the
			# definition's at height instead of the animated frame value.
			var def_y := friend.global_position.y
			if i < friend_defs.size() and friend_defs[i] is Dictionary and (friend_defs[i] as Dictionary).has("at"):
				var fat: Array = (friend_defs[i] as Dictionary).at
				def_y = float(fat[1])
			print("POS356_FRIEND i=%d name=%s xz=%.4f,%.4f def_y=%.4f" % [
				i, String(friend.name), friend.global_position.x, friend.global_position.z, def_y,
			])
	if is_instance_valid(island.beachcomber):
		print("POS356_BEACHCOMBER pos=%s" % _vec(island.beachcomber.global_position))
	if is_instance_valid(island.landmark):
		print("POS356_LANDMARK pos=%s" % _vec(island.landmark.global_position))
	if def.has("shard"):
		var sh: Array = def.shard
		print("POS356_SHARD at=%.4f,%.4f,%.4f" % [float(sh[0]), float(sh[1]), float(sh[2])])
	_check(true, "Cove stream positions printed")
	_completed = true
