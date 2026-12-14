extends "res://tools/qa/qa_base.gd"

## 293: the retaken `170-09-bridge-lantern-lit`, one frame, with the stand the
## 293 probe measured: the deck planks 3.10 m from the bridge centre (1.20 m in
## from the stone way) and 0.70 m off the centre line toward the pond, so the
## way's lip, the walkway post and the hedge stop taking her body.
##
## The numbers below are the ones copied into `world/qa_170_build.gd`, so the
## next cut shoots the same frame. The camera is not moved by this piece's
## finding alone: it is the same set-up as 290 (3.40 m behind her, fov 76) with
## the lens dropped to 2.90 m (fov 72), because from the planks the way's lip no
## longer has to be looked over.
##
##   qa.ps1 -Out build/qa/293/still -Scenario tools/qa/qa_293_still.gd

const ALONG := 3.10
const ACROSS := -0.70
const BACK := 3.40
const UP := 2.90
const FOV := 72.0
const AIM := 1.10


func _surface(x: float, z: float) -> float:
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(Vector3(x, 20.0, z), Vector3(x, -20.0, z), 1)
	ray.exclude = [explorer.get_rid()]
	var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():
		return float(game.world.height_at(x, z))
	return float(hit.position.y)


func _still(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	for i in 3:
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(png)
	var bytes := 0
	if result == OK:
		var f := FileAccess.open(png, FileAccess.READ)
		if f != null:
			bytes = f.get_length()
			f.close()
	print("SHOT293 name=%s result=%d bytes=%d size=%dx%d" % [name, result, bytes, image.get_width(), image.get_height()])
	_check(result == OK and bytes > 20000, "%s saved (%d bytes)" % [name, bytes])


func _scenario() -> void:
	while not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
	await _seconds(0.8)
	if is_instance_valid(game.hud):
		game.hud.visible = false
	await _go("meadow")
	await _seconds(1.0)
	var lantern: Node = game.find_child("BridgeLantern", true, false)
	_check(is_instance_valid(lantern), "the far-bank lantern is in the scene")
	if not is_instance_valid(lantern):
		return
	var meadow_node: Node = lantern.get_parent().get_parent()
	meadow_node._apply_bridge_lantern(true, false)
	await _frames(4)
	var globe: Vector3 = meadow_node.bridge_lantern_paper.global_position
	var gate: Vector3 = game.world.arch_point()
	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	var across := Vector3(along.z, 0.0, -along.x)
	var centre := PondBridgeFrame.CENTRE
	var stand := centre - along * ALONG + across * ACROSS
	stand.y = _surface(stand.x, stand.z) + 0.06
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.global_position = stand
	explorer.rotation.y = atan2(-(gate.x - stand.x), -(gate.z - stand.z))
	explorer.look_pitch = -0.05
	await _seconds(0.9)
	var feet: Vector3 = explorer.global_position
	var cam := Camera3D.new()
	cam.fov = FOV
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = centre - along * (ALONG - BACK)
	cam.global_position.y = feet.y + UP
	cam.look_at(Vector3(gate.x, float(game.world.height_at(gate.x, gate.z)) + AIM, gate.z), Vector3.UP)
	cam.make_current()
	await _frames(8)
	print("SHOT293 stand=(%.3f, %.3f, %.3f) along_of=%.2f across_of=%.2f surface=%.3f terrain=%.3f camera=(%.3f, %.3f, %.3f) fov=%.1f gate=(%.2f, %.2f, %.2f) lantern=(%.2f, %.2f, %.2f) dist=%.2f" % [
		feet.x, feet.y, feet.z, PondBridgeFrame.along_of(feet), PondBridgeFrame.across_of(feet),
		_surface(feet.x, feet.z), float(game.world.height_at(feet.x, feet.z)),
		cam.global_position.x, cam.global_position.y, cam.global_position.z, FOV,
		gate.x, gate.y, gate.z, globe.x, globe.y, globe.z, cam.global_position.distance_to(feet),
	])
	await _still("170-09-bridge-lantern-lit")
	# What the child's own camera sees from this spot in play, so a still stand is
	# never mistaken for a fixed play frame.
	cam.queue_free()
	explorer.camera.make_current()
	await _frames(12)
	print("SHOT293 play_camera=(%.3f, %.3f, %.3f) dist=%.2f heading=%.3f" % [
		explorer.camera.global_position.x, explorer.camera.global_position.y, explorer.camera.global_position.z,
		explorer.camera.global_position.distance_to(feet), explorer.rotation.y,
	])
	await _still("293-09-play-from-the-stand")
