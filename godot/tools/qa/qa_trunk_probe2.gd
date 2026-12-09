extends "res://tools/qa/qa_base.gd"

## Throwaway probe: which visible mesh stands on the 8 m eye-to-crown line?
##
## Rays only hit colliders, and the trunk on the bridge line has none, so this
## walks every MeshInstance3D in the meadow and reports the ones whose origin
## lies within 0.7 m of the 8 m sight segment, nearest last. For each it prints
## the node path, the mesh size, and the nearest ancestor script.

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
		print("TRUNK2 no world")
		return
	var step: float = 4.2 + 8.0
	var at := Vector3(BRIDGE.x + ALONG.x * step, 0, BRIDGE.z + ALONG.y * step)
	var eye := Vector3(at.x, world.height_at(at.x, at.z) + EYE, at.z)
	var crown := BRIDGE + Vector3(0, 0.2, 0)
	var span := crown - eye
	var hits: Array = []
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := mi as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var p := mesh_node.global_position
		var t := clampf((p - eye).dot(span) / span.length_squared(), 0.0, 1.0)
		var nearest := eye + span * t
		if p.distance_to(nearest) > 0.7 or p.distance_to(eye) < 0.5:
			continue
		var size := Vector3.ZERO
		var ab := mesh_node.get_aabb().size
		size = ab * mesh_node.global_transform.basis.get_scale()
		hits.append({"d": eye.distance_to(p), "node": mesh_node, "size": size, "path": str(mesh_node.get_path())})
	hits.sort_custom(func(a, b): return a["d"] < b["d"])
	for h in hits:
		var n: MeshInstance3D = h["node"]
		var script := ""
		var walk: Node = n
		while walk != null:
			if walk.get_script() != null:
				script = str((walk.get_script() as Script).resource_path)
				break
			walk = walk.get_parent()
		print("TRUNK2 d=%.1f %s size=%s pos=%s parent=%s script=%s" % [h["d"], h["path"], str(h["size"].round()), str(n.global_position.round()), str(n.get_parent().name), script])
	print("TRUNK2 done")
