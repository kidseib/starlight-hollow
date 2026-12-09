extends "res://tools/qa/qa_base.gd"

## Throwaway probe: what tall thing stands in the 8 m view.
##
## Prints the two candidate nodes with their world AABB and the distance of that
## AABB centre from the eye-to-crown segment, then every mesh taller than 2.5 m
## whose centre is within 5 m of the segment, nearest first.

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
		print("MAP no world")
		return
	var step: float = 4.2 + 8.0
	var at := Vector3(BRIDGE.x + ALONG.x * step, 0, BRIDGE.z + ALONG.y * step)
	var eye := Vector3(at.x, world.height_at(at.x, at.z) + EYE, at.z)
	var crown := BRIDGE + Vector3(0, 0.2, 0)
	var span := crown - eye
	for wanted in ["@Node3D@1692", "@Node3D@1067"]:
		var node := _find_named(root, wanted)
		if node == null:
			print("MAP %s missing" % wanted)
			continue
		var box := AABB()
		var first := true
		var count := 0
		for mi in node.find_children("*", "MeshInstance3D", true, false):
			var n := mi as MeshInstance3D
			if n.mesh == null:
				continue
			var b := n.global_transform * n.get_aabb()
			box = b if first else box.merge(b)
			first = false
			count += 1
		print("MAP %s meshes=%d size=%s centre=%s top=%.1f off_line=%.2f script=%s" % [
			wanted, count, str(box.size.round()), str(box.get_center().round()), box.end.y,
			_off(box.get_center(), eye, span), _script_of(node)])
	print("MAP --- tall meshes (top band) near the 8 m segment, nearest first")
	var near: Array = []
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var n := mi as MeshInstance3D
		if n.mesh == null or not n.is_visible_in_tree():
			continue
		var box := n.global_transform * n.get_aabb()
		var c := box.get_center()
		if box.size.y < 2.5 or c.distance_to(eye) < 0.8:
			continue
		var off := _off(c, eye, span)
		if off > 5.0:
			continue
		near.append({"d": eye.distance_to(c), "box": box, "node": n, "path": str(n.get_path()), "off": off})
	near.sort_custom(func(a, b): return a["d"] < b["d"])
	for h in near.slice(0, 12):
		var b: AABB = h["box"]
		var n: MeshInstance3D = h["node"]
		print("MAP tall d=%.1f off=%.2f size=%s top=%.1f pos=%s parent=%s script=%s" % [
			h["d"], h["off"], str(b.size.round()), b.end.y, str(b.get_center().round()),
			str(n.get_parent().name), _script_of(n)])
	print("MAP done")


func _off(c: Vector3, eye: Vector3, span: Vector3) -> float:
	var t := clampf((c - eye).dot(span) / span.length_squared(), 0.0, 1.0)
	return c.distance_to(eye + span * t)


func _script_of(node: Node) -> String:
	var walk: Node = node
	while walk != null:
		if walk.get_script() != null:
			return str((walk.get_script() as Script).resource_path)
		walk = walk.get_parent()
	return ""


func _find_named(node: Node, wanted: String) -> Node:
	if node.name == wanted:
		return node
	for child in node.get_children():
		var hit := _find_named(child, wanted)
		if hit:
			return hit
	return null
