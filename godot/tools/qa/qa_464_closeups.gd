extends "res://tools/qa/qa_base.gd"

## Piece 464 scratch capture: close-up stills of every place fixed in piece 464.
## Windowed D3D12 1280x720, HUD hidden, one free camera per shot. Evidence only;
## not guarded, not in the suite.
##
## Run: godot --path godot --audio-driver Dummy --resolution 1280x720 \
##   --script res://tools/qa/qa_464_closeups.gd -- <out dir>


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
	print("V464_ENV adapter=%s api=%s window=%s warm=6 renderer=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", ""))])
	var shots := {
		"falls": [
			["WindPerch", "falls-windperch", Vector3(4.0, 1.4, 6.0)],
			["WindColumn", "falls-windcolumn", Vector3(3.0, 1.0, 4.0)],
			["LedgeShelf", "falls-ledgeshelf", Vector3(2.4, 1.0, 3.4)],
			["CountingWheel", "falls-countingwheel", Vector3(-2.2, 1.0, 3.4)],
			["WheelRotor", "falls-rotor", Vector3(1.8, 0.8, 3.4)],
		],
		"grove": [
			["PopPad0", "grove-poppad0", Vector3(2.0, 1.1, 2.4)],
			["QuestTarget", "grove-questtarget", Vector3(2.4, 1.0, 3.8)],
		],
		"peaks": [
			["Puzzle0Closed", "peaks-measurebridge", Vector3(3.0, 1.4, 4.4)],
		],
		"words": [
			["StorysongStage", "words-storysong", Vector3(3.4, 1.2, 4.8)],
			["story_page", "words-storypage", Vector3(0.8, 0.45, 1.2)],
			["PagePuffStory", "words-pagepuffstory", Vector3(2.6, 0.8, 3.0)],
		],
	}
	for zone in shots.keys():
		if not await _go(zone):
			print("V464_FAIL zone=%s" % zone)
			continue
		await _seconds(1.2)
		var island = game.island
		var tree := game.get_tree().current_scene if game.get_tree().current_scene != null else game
		for entry in shots[zone]:
			var holder := _visible_holder(island, String(entry[0]))
			if holder == null:
				print("V464_FAIL node=%s zone=%s" % [entry[0], zone])
				continue
			var c := _mesh_center(holder)
			await _shot(tree, c["center"], entry[2], String(entry[1]))
	print("V464_DONE")
	_complete()


func _visible_holder(island: Node, node_name: String) -> Node3D:
	for node in island.find_children(node_name, "Node3D", true, false):
		var n := node as Node3D
		if n != null and n.is_visible_in_tree():
			return n
	return null


func _mesh_center(root: Node3D) -> Dictionary:
	var box := AABB()
	var any := false
	if root is MeshInstance3D and (root as MeshInstance3D).mesh != null and root.is_visible_in_tree():
		box = root.global_transform * (root as MeshInstance3D).get_aabb()
		any = true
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
	print("V464_CLOSEUP %s cam=(%.2f,%.2f,%.2f) target=(%.2f,%.2f,%.2f)" % [
		name, cam.global_position.x, cam.global_position.y, cam.global_position.z, target.x, target.y, target.z])
	cam.queue_free()
	await _frames(1)
