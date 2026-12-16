extends "res://tools/qa/qa_base.gd"

## Piece 353: prints the Grove's shared-stream scenery positions so the
## pre-351 tree (1ba5ffe) and the fixed tree can be diffed line for line.
## Covers the 20 tree colliders (16 random + 4 arch frame), both ridge rings
## and all 56 cloud puffs, plus the shared random generator state.
##
##   qa.ps1 -Out build/qa/353-positions-after -Scenario tools/qa/qa_353_grove_positions.gd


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
	if not await _go("grove"):
		_check(false, "the probe reaches the Grove")
		return
	await _seconds(1.2)
	var island = game.island
	var scenery := _scenery(island)
	_check(scenery != null, "StorybookScenery exists")
	if scenery == null:
		return
	print("POS353_ZONE zone=%s children=%d rng_state=%d" % [String(island.id), scenery.get_child_count(), scenery.rng.state])
	var layer_index := 0
	for child in scenery.get_children():
		var detail := ""
		if child is MultiMeshInstance3D:
			var mm0: MultiMesh = (child as MultiMeshInstance3D).multimesh
			if mm0 != null:
				detail = "instances=%d" % mm0.instance_count
		print("POS353_LAYER i=%d class=%s name=%s %s" % [layer_index, child.get_class(), String(child.name), detail])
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
	print("POS353_TREES count=%d" % trees.size())
	for i in trees.size():
		var t: Dictionary = trees[i]
		print("POS353_TREE i=%d pos=%s r=%.4f h=%.4f" % [i, _vec(t.pos), float(t.r), float(t.h)])

	# 2. Both ridge rings use the haze ShaderMaterial.
	var rings: Array = []
	for child in scenery.get_children():
		if child is MultiMeshInstance3D and child.material_override is ShaderMaterial:
			rings.append(child)
	print("POS353_RINGS count=%d" % rings.size())
	for ri in rings.size():
		var ring_node: MultiMeshInstance3D = rings[ri]
		var ring_mm: MultiMesh = ring_node.multimesh
		print("POS353_RING i=%d instances=%d" % [ri, ring_mm.instance_count])
		for k in ring_mm.instance_count:
			var xf := ring_mm.get_instance_transform(k)
			var c := ring_mm.get_instance_color(k)
			print("POS353_RING_INSTANCE ring=%d i=%d pos=%s scale=%s color=%.4f,%.4f,%.4f" % [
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
		print("POS353_CLOUDS count=%d" % cm.instance_count)
		for k in cm.instance_count:
			var xf2 := cm.get_instance_transform(k)
			print("POS353_CLOUD i=%d pos=%s scale=%s" % [k, _vec(xf2.origin), _vec(xf2.basis.get_scale())])

	var fun = island.fun_pass
	if fun != null and fun.pickups.size() > 15:
		print("POS353_PICKUP15 base=%s" % _vec(fun.pickups[15].base))
	_check(trees.size() == 20, "Grove has 20 tree colliders (%d)" % trees.size())
	_check(rings.size() == 2, "Grove has 2 ridge rings (%d)" % rings.size())
	_check(true, "Grove stream positions printed")
