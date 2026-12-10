extends "res://tools/qa/qa_base.gd"

## Three questions, measured not read:
## 1. How big is each rock glb as loaded, and does the 5 cm guard in _add_scene
##    catch it? The guard is proved by calling the real _add_scene and measuring
##    the node that comes out.
## 2. Do the now-visible stones sit on the ground? Worst gap in metres for the
##    pond rim, the falls foot row and the grove stones.
##
## Run: qa.ps1 -Scenario tools/qa/qa_rock_sizes.gd

const FILES := ["Rock_1", "Rock_4", "Rock_Moss_1"]


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(1.5)
	var meadow := _meadow()
	_check(meadow != null, "the meadow node is found")
	_check(game.explorer.active, "the world is playing")

	# 1. Size as loaded, and the guard proved through the real helper.
	for i in FILES.size():
		var name: String = FILES[i]
		var path := "res://assets/nature/%s.glb" % name
		var bytes := FileAccess.get_file_as_bytes(path).size()
		var packed := load(path) as PackedScene
		if packed == null:
			print("ROCK_FILE %s bytes=%d loaded=false" % [name, bytes])
			continue
		var probe := packed.instantiate()
		var mesh: Mesh = null
		var count := 0
		for node in probe.find_children("*", "MeshInstance3D", true, false):
			var item := node as MeshInstance3D
			if item.mesh != null:
				mesh = item.mesh
				count += 1
		var box := mesh.get_aabb().size if mesh != null else Vector3.ZERO
		var longest := maxf(box.x, maxf(box.y, box.z))
		print("ROCK_FILE %s bytes=%d meshes=%d surfaces=%d aabb=(%.4f, %.4f, %.4f) longest=%.4f tiny=%s" % [
			name, bytes, count, mesh.get_surface_count() if mesh != null else 0,
			box.x, box.y, box.z, longest, str(longest > 0.0 and longest < 0.05),
		])
		probe.free()
		var spot := Vector3(4.0 + float(i) * 3.0, 0.0, 26.0)
		var placed: Node3D = meadow._add_scene(path, spot, 0.55, 0.0)
		if placed == null:
			print("ROCK_GUARD %s placed=false" % name)
			continue
		await _frames(2)
		var drawn := _visual_aabb(placed)
		var first_child: MeshInstance3D = null
		for child in placed.find_children("*", "MeshInstance3D", true, false):
			first_child = child as MeshInstance3D
			break
		if first_child != null:
			print("ROCK_NODE %s node_scale=%.2f child_scale=%s child_at=%s mesh_aabb_pos=%s" % [
				name, placed.scale.y, str(first_child.global_transform.basis.get_scale()),
				str(first_child.global_position), str(first_child.mesh.get_aabb().position),
			])
		print("ROCK_GUARD %s drawn=(%.3f, %.3f, %.3f) at=%s longest=%.3f" % [
			name, drawn.size.x, drawn.size.y, drawn.size.z, str(drawn.position),
			maxf(drawn.size.x, maxf(drawn.size.y, drawn.size.z)),
		])
		placed.queue_free()
		await _frames(2)

	# 2. Do the stones sit on the ground?
	_levels("rim", meadow.get_node_or_null("PondRimStones"), func(x: float, z: float) -> float:
		return meadow.height_at(x, z))
	if await _go("falls", false):
		await _seconds(1.0)
		_levels("foot", game.island.get_node_or_null("FallsRidgeFoot"), func(x: float, z: float) -> float:
			return game.island._ground_at(x, z))
	if await _go("grove", true):
		await _seconds(1.0)
		_levels("grove", game.island.get_node_or_null("GroveEdges"), func(x: float, z: float) -> float:
			return game.island._ground_at(x, z))


func _meadow() -> Node:
	for node in game.find_children("*", "Node3D", true, false):
		if node.has_method("height_at"):
			return node
	return null


func _visual_aabb(node: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for child in node.find_children("*", "MeshInstance3D", true, false):
		var item := child as MeshInstance3D
		if item.mesh == null:
			continue
		var one := _in_space(item.mesh.get_aabb(), item.global_transform)
		box = one if first else box.merge(one)
		first = false
	return box


## An AABB moved and scaled into another space, corner by corner.
func _in_space(box: AABB, xf: Transform3D) -> AABB:
	var out := AABB()
	var first := true
	for i in 8:
		var corner := box.position + Vector3(
			box.size.x * float(i & 1),
			box.size.y * float((i >> 1) & 1),
			box.size.z * float((i >> 2) & 1))
		var at := xf * corner
		if first:
			out = AABB(at, Vector3.ZERO)
			first = false
		else:
			out = out.expand(at)
	return out


## Worst gap between a stone's underside and the ground under it, in metres.
## Positive means the stone floats, negative means it is sunk.
func _levels(label: String, node: Node, ground: Callable) -> void:
	if node == null:
		print("LEVELS %s node=missing" % label)
		return
	var multi := node as MultiMeshInstance3D
	if multi == null or multi.multimesh == null:
		print("LEVELS %s node=%s not_a_multimesh" % [label, node.name])
		return
	var mm := multi.multimesh
	var worst_float := -99.0
	var worst_sink := 99.0
	var float_at := Vector3.ZERO
	var sink_at := Vector3.ZERO
	for i in mm.instance_count:
		var xf := mm.get_instance_transform(i)
		var box := _in_space(mm.mesh.get_aabb(), xf)
		var gap: float = box.position.y - float(ground.call(xf.origin.x, xf.origin.z))
		if gap > worst_float:
			worst_float = gap
			float_at = xf.origin
		if gap < worst_sink:
			worst_sink = gap
			sink_at = xf.origin
	print("LEVELS %s instances=%d worst_float=%.3f at=(%.1f, %.1f) worst_sink=%.3f at=(%.1f, %.1f)" % [
		label, mm.instance_count, worst_float, float_at.x, float_at.z, worst_sink, sink_at.x, sink_at.z,
	])
