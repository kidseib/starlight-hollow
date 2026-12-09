extends "res://tools/qa/qa_base.gd"

## Throwaway probe: name the props that cross the bridge's left edge at 8 m.
##
## No collider stands there, so rays cannot see them. This projects every mesh's
## world AABB into the child's own camera at 8 m, keeps the ones that overlap
## the deck's screen rectangle and sit closer than the deck, and prints the node
## path, the parent chain with scripts, the global position and the size.

const BRIDGE := PondBridgeFrame.CENTRE
const ALONG := PondBridgeFrame.ALONG
const EYE := 1.45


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
		print("LEFT no world")
		return
	var step: float = 4.2 + 8.0
	var at := Vector3(BRIDGE.x + ALONG.x * step, 0, BRIDGE.z + ALONG.y * step)
	var eye := Vector3(at.x, world.height_at(at.x, at.z) + EYE, at.z)
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = eye
	cam.look_at(BRIDGE + Vector3(0, 0.55, 0), Vector3.UP)
	cam.make_current()
	await _frames(3)
	# The deck's screen rectangle, from its four top corners.
	var corners := []
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var edge: Vector3 = BRIDGE + Vector3(ALONG.x, 0, ALONG.y) * 3.9 * sx + Vector3(ALONG.y, 0, -ALONG.x) * 1.6 * sz
			edge.y = BRIDGE.y + 0.1
			corners.append(cam.unproject_position(edge))
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for c in corners:
		lo = lo.min(c)
		hi = hi.max(c)
	print("LEFT deck_rect=%s..%s eye=%s" % [str(lo.round()), str(hi.round()), str(eye.round())])
	var deck_dist := eye.distance_to(BRIDGE)
	var seen := {}
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var n := mi as MeshInstance3D
		if n.mesh == null or not n.is_visible_in_tree():
			continue
		var box := n.global_transform * n.get_aabb()
		if box.size.y < 0.25:
			continue
		var centre := box.get_center()
		if eye.distance_to(centre) > deck_dist + 12.0 or eye.distance_to(centre) < 0.9:
			continue
		var rlo := Vector2(INF, INF)
		var rhi := Vector2(-INF, -INF)
		var behind := false
		for i in 8:
			var p := box.get_endpoint(i)
			if cam.is_position_behind(p):
				behind = true
				break
			var s := cam.unproject_position(p)
			rlo = rlo.min(s)
			rhi = rhi.max(s)
		if behind:
			continue
		if rhi.x < lo.x or rlo.x > hi.x or rhi.y < lo.y or rlo.y > hi.y:
			continue
		var path := str(n.get_path())
		if seen.has(path):
			continue
		seen[path] = true
		var chain := ""
		var walk: Node = n
		while walk != null and walk != root:
			var script := "" if walk.get_script() == null else str((walk.get_script() as Script).resource_path)
			chain += "%s(%s script=%s) <- " % [str(walk.name), walk.get_class(), script]
			walk = walk.get_parent()
		print("LEFT hit %s pos=%s size=%s dist=%.1f chain=%s" % [
			path, str(centre.round()), str(box.size.round()), eye.distance_to(centre), chain])
	print("LEFT done")
