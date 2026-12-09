extends "res://tools/qa/qa_base.gd"

## What blocks the bridge from the walking line, named.
##
## Casts rays from the 12 / 8 / 4 m eyes along the path to the bridge crown,
## parapets and lanterns, and prints what each ray hits (node name, class and
## position). Used once to name the foreground boulder and the one tree; kept as
## a smoke check that the line stays clear (every ray to the crown from 8 m and
## 4 m must reach the bridge itself).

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
		print("SIGHT no world")
		return
	var bridge := _find_named(root, "PondBridge")
	_check(bridge != null, "The bridge node exists")
	if bridge == null:
		return
	var space := (game.get_world_3d() as World3D).direct_space_state
	var targets := {
		"crown": BRIDGE + Vector3(0, 0.16, 0),
		"near_post": BRIDGE + Vector3(0.625, 1.9, 0.781) * 3.9,
		"far_post": BRIDGE - Vector3(0.625, 0, 0.781) * 3.9 + Vector3(0, 1.9, 0),
	}
	for d: float in [12.0, 8.0, 4.0]:
		var step: float = 4.2 + float(d)
		var at := Vector3(BRIDGE.x + ALONG.x * step, 0, BRIDGE.z + ALONG.y * step)
		var eye := Vector3(at.x, world.height_at(at.x, at.z) + EYE, at.z)
		for key in targets:
			var to: Vector3 = targets[key]
			var query := PhysicsRayQueryParameters3D.create(eye, to)
			query.collide_with_areas = false
			var hit := space.intersect_ray(query)
			if hit.is_empty():
				print("SIGHT %.0fm %s -> nothing" % [d, key])
				continue
			var node: Node = hit.collider as Node
			var owner_name := ""
			var parent := node.get_parent()
			if parent:
				owner_name = str(parent.name)
			var shape_info := ""
			for kid in node.get_children():
				var cs := kid as CollisionShape3D
				if cs and cs.shape:
					shape_info += "%s:%s " % [cs.name, str(cs.shape.get_class())]
			print("SIGHT %.0fm %s -> %s parent=%s (%s) shapes=%s at %s" % [d, key, str(node.name), owner_name, node.get_class(), shape_info, str(hit.position.round())])
	print("SIGHT done")


func _find_named(node: Node, wanted: String) -> Node:
	if node.name == wanted:
		return node
	for child in node.get_children():
		var hit := _find_named(child, wanted)
		if hit:
			return hit
	return null
