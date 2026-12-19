extends "res://tools/qa/qa_base.gd"

## Piece 462 scratch capture: close-up stills of every place fixed in piece 462.
## Windowed D3D12 1280x720, HUD hidden, one free camera per shot. Evidence only;
## not guarded, not in the suite.
##
## Run: godot --path godot --audio-driver Dummy --resolution 1280x720 \
##   --script res://tools/qa/qa_462_closeups.gd -- <out dir>

const ZONES := ["grove", "falls", "peaks", "words", "cove", "hollow"]


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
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
	print("V462_ENV adapter=%s api=%s window=%s warm=6 renderer=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", ""))])
	for zone in ZONES:
		if not await _go(zone):
			print("V462_FAIL zone=%s" % zone)
			continue
		await _seconds(1.2)
		var island = game.island
		var tree := game.get_tree().current_scene if game.get_tree().current_scene != null else game
		# 1. puzzle stage slab (one visible slab group in the zone)
		var slab := _first_visible_slab(island)
		if not slab.is_empty():
			var c: Vector3 = slab["center"]
			var r: float = slab["radius"]
			var dir := Vector3(0.75, 0.0, 0.65).normalized()
			await _shot(tree, c, dir * maxf(r * 2.2, 4.0) + Vector3(0, maxf(r * 0.45, 1.0), 0), "slab-%s" % zone)
		# 2. title panel stack on the zone portal
		if not island.portals.is_empty():
			var arch: Node3D = island.portals[0]
			var plate = arch.get_meta("title_plate", null)
			if plate is MeshInstance3D and (plate as MeshInstance3D).is_visible_in_tree():
				var pp: Vector3 = (plate as MeshInstance3D).global_position
				await _shot(tree, pp, Vector3(0, -0.4, 9.5), "title-%s" % zone)
		if zone == "cove":
			var lighthouse := island.find_child("CoveLighthouse", true, false) as Node3D
			if lighthouse != null:
				var lc := _mesh_center(lighthouse)
				await _shot(tree, lc["center"], Vector3(5.0, 1.2, 10.5), "cove-lighthouse")
			var arch2: Node3D = island.portals[0] if not island.portals.is_empty() else null
			if arch2 != null:
				var ap := arch2.global_position + Vector3(0, 1.9, 0)
				var az := arch2.global_transform.basis.z.normalized()
				await _shot(tree, ap, az * 7.5 + Vector3(0, 0.4, 0), "cove-arch")
			var chest := island.find_child("treasure_chest", true, false) as Node3D
			if chest != null:
				var cp := chest.global_position + Vector3(0, 0.55, 0)
				await _shot(tree, cp, Vector3(1.2, 0.45, 2.2), "cove-chest")
			var fixture := island.find_child("SortingHollow", true, false) as Node3D
			if fixture != null:
				var fp := fixture.global_position + Vector3(0, 0.42, 0)
				await _shot(tree, fp, Vector3(0.8, 0.85, 2.5), "cove-sorting")
		if zone == "hollow":
			for node in island.find_children("wishing_lantern", "Node3D", true, false):
				var holder := node as Node3D
				if holder != null and holder.is_visible_in_tree():
					var wp := holder.global_position + Vector3(0, 0.78, 0)
					await _shot(tree, wp, Vector3(1.2, 0.55, 2.2), "hollow-wishing")
					break
			var moon := island.find_child("MoonObservatory", true, false) as MeshInstance3D
			if moon != null:
				var mc := _mesh_center(moon)
				await _shot(tree, mc["center"], Vector3(3.5, 1.0, 9.5), "hollow-observatory")
	print("V462_DONE")
	_complete()


func _first_visible_slab(island: Node) -> Dictionary:
	for node in island.find_children("*", "Node3D", true, false):
		var n := node as Node3D
		if n == null or not n.has_meta("stage_slab") or not n.is_visible_in_tree():
			continue
		var box := AABB()
		var any := false
		for c in n.get_children():
			var mi := c as MeshInstance3D
			if mi != null and mi.mesh != null:
				var b: AABB = mi.global_transform * mi.get_aabb()
				box = b if not any else box.merge(b)
				any = true
		if any:
			return {"center": box.get_center(), "radius": maxf(box.size.x, box.size.z) * 0.5}
	return {}


func _mesh_center(root: Node3D) -> Dictionary:
	var box := AABB()
	var any := false
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi != null and mi.mesh != null and mi.is_visible_in_tree():
			var b: AABB = mi.global_transform * mi.get_aabb()
			box = b if not any else box.merge(b)
			any = true
	if not any:
		return {"center": root.global_position}
	return {"center": box.get_center()}


func _shot(tree: Node, target: Vector3, offset: Vector3, name: String) -> void:
	var cam := Camera3D.new()
	cam.fov = 55.0
	cam.near = 0.05
	cam.far = 600.0
	tree.add_child(cam)
	cam.global_position = target + offset
	if cam.global_position.distance_to(target) > 0.01:
		cam.look_at(target, Vector3.UP)
	cam.make_current()
	await _frames(6)
	await _capture(name)
	print("V462_CLOSEUP %s cam=(%.2f,%.2f,%.2f) target=(%.2f,%.2f,%.2f)" % [
		name, cam.global_position.x, cam.global_position.y, cam.global_position.z, target.x, target.y, target.z])
	cam.queue_free()
	await _frames(1)
