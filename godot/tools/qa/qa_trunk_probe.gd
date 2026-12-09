extends "res://tools/qa/qa_base.gd"

## Throwaway probe: name what the 8 m eye actually hits, from data.
##
## Fires rays from the 8 m eye at the deck crown, both deck ends, both parapet
## tops and both lantern panes, then prints for each hit the full node path, the
## parent chain with classes and owners, the script, and the global transform.

const BRIDGE := Vector3(-13.0, -1.36, 7.5)
const EYE := 1.45
const ALONG := Vector2(0.625, 0.781)


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	await _seconds(1.5)
	var found := root.find_children("*", "MeadowWorld", true, false)
	var world: MeadowWorld = found[0] as MeadowWorld if found.size() > 0 else null
	if world == null:
		print("TRUNK no world")
		return
	var step: float = 4.2 + 8.0
	var at := Vector3(BRIDGE.x + ALONG.x * step, 0, BRIDGE.z + ALONG.y * step)
	var eye := Vector3(at.x, world.height_at(at.x, at.z) + EYE, at.z)
	var axis := Vector3(ALONG.x, 0, ALONG.y)
	# A grid across the bridge face: width from -1.9 to 1.9 m, height from the
	# deck top to 2.6 m over it.
	var targets: Array[Vector3] = []
	for w in [-1.9, -1.0, 0.0, 1.0, 1.9]:
		for h in [0.1, 1.2, 2.6]:
			targets.append(BRIDGE + Vector3(0, h, 0) + axis.cross(Vector3.UP) * w)
	var space := (game.get_world_3d() as World3D).direct_space_state
	var seen := {}
	for to in targets:
		var query := PhysicsRayQueryParameters3D.create(eye, to)
		query.collide_with_areas = false
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			continue
		var node: Node = hit.collider as Node
		var path := str(node.get_path())
		if seen.has(path):
			continue
		seen[path] = true
		print("TRUNK hit=%s at %s" % [path, str(hit.position.round())])
		var chain := ""
		var walk: Node = node
		while walk != null:
			var owner_name := "<none>" if walk.owner == null else str(walk.owner.name)
			var script := "" if walk.get_script() == null else str((walk.get_script() as Script).resource_path)
			chain += "%s(%s owner=%s script=%s) <- " % [str(walk.name), walk.get_class(), owner_name, script]
			walk = walk.get_parent()
		print("TRUNK chain %s" % chain)
		if node is Node3D:
			var n3 := node as Node3D
			print("TRUNK xf pos=%s rot=%s scale=%s" % [str(n3.global_position.round()), str(n3.global_rotation), str(n3.scale)])
	print("TRUNK done")
