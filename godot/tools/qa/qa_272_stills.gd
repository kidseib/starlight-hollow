extends "res://tools/qa/qa_base.gd"

## 272: the three standard stills and six reveal-group pairs, with the save result
## printed beside every shot.
##
## 271 lost two attempts because the capture path failed silently: one run saved
## the opening cover twice, the next saved nothing and logged no error. This probe
## saves the way `qa_176_stills.gd` does, prints `save_png`'s result and the file
## size for every shot, and checks that the cover is gone before the first one.
##
## The six group shots need no game switch: the probe hides one child of the island
## runtime at a time, takes the shot, and puts it back, so one run gives six pairs.


func _snap(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(png)
	var bytes := 0
	if result == OK:
		var f := FileAccess.open(png, FileAccess.READ)
		if f != null:
			bytes = f.get_length()
			f.close()
	print("SHOT272 name=%s result=%d bytes=%d size=%dx%d" % [name, result, bytes, image.get_width(), image.get_height()])
	_check(result == OK and bytes > 20000, "%s saved (%d bytes)" % [name, bytes])


func _look(eye: Vector3, at: Vector3) -> void:
	explorer.global_position = eye
	explorer.camera.global_position = eye
	explorer.camera.look_at(at, Vector3.UP)
	explorer.camera.make_current()


func _scenario() -> void:
	var waited := 0
	while waited < 1400 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives before the stills")
	await _seconds(2.0)
	# The cover is the failure 271 hit twice: a black frame with the star on it.
	var cover_up: bool = is_instance_valid(game.cinematic) and game.cinematic.playing
	_check(not cover_up, "The opening cover is gone before the first shot")
	await _snap("272-01-meadow-start")
	print("STILLS 272-01 before=(%s) cover=%s" % [str(explorer.camera.global_position), str(cover_up)])

	_look(Vector3(3.8, 7.8, -0.49), Vector3(0.0, 15.8, 4.0))
	await _frames(20)
	await _snap("272-02-reveal-bud")

	game._request_travel("market")
	var travel_waited := 0
	while travel_waited < 900 and str(game.save.zone) != "market":
		await physics_frame
		travel_waited += 1
	_check(str(game.save.zone) == "market", "The market is the current zone")
	await _seconds(1.5)
	_look(Vector3(-1.5, 3.4, 7.0), Vector3(-1.5, 2.6, 0.0))
	await _frames(20)
	await _snap("272-03-market")

	# The reveal groups: the biggest six children of the island runtime, each shot
	# with the group in place and then hidden.
	game._request_travel("meadow")
	var back := 0
	while back < 900 and str(game.save.zone) != "meadow":
		await physics_frame
		back += 1
	await _seconds(1.5)
	_look(Vector3(3.8, 7.8, -0.49), Vector3(0.0, 15.8, 4.0))
	await _frames(20)
	var ranked: Array = []
	for child in game.island.get_children():
		if child is Node3D:
			var count: int = child.find_children("*", "MeshInstance3D", true, false).size()
			if count > 0:
				ranked.append([count, String(child.name)])
	ranked.sort_custom(func(a, b): return int(a[0]) > int(b[0]))
	var index := 4
	for row: Array in ranked.slice(0, 6):
		var label := String(row[1]).replace("@", "unnamed").replace("/", "-")
		var node: Node = game.island.get_node_or_null(NodePath(String(row[1])))
		print("GROUP272 group=%s meshes=%d index=%d" % [label, int(row[0]), index])
		await _snap("272-%02d-group-%s-before" % [index, label])
		if node is Node3D:
			(node as Node3D).visible = false
			await _frames(6)
			await _snap("272-%02d-group-%s-after" % [index, label])
			(node as Node3D).visible = true
			await _frames(6)
		index += 1
	_check(ranked.size() >= 6, "Six groups were found and shot")
