extends "res://tools/qa/qa_base.gd"

## 274: the stills, taken from the authored stand.
##
## 272's reveal shot came back green because the eye was placed at
## `(3.8, 7.8, -0.49)` — y and z swapped — so it sat 7.8 m up inside the foliage.
## 267's probe drew the same view from the stand `(3.8, z=7.8)` with the ground at
## `y=-0.49`, which is where this probe stands.
##
## Travel now waits on the zone's own arrival and fails loudly after 30 s instead
## of spinning on a frame count.
##
##   qa.ps1 -Out build/qa/274/stills -Scenario tools/qa/qa_274_stills.gd

const STAND := Vector3(3.8, -0.49, 7.8)
const BUD := Vector3(0.0, 15.8, 4.0)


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
	print("SHOT274 name=%s result=%d bytes=%d size=%dx%d" % [name, result, bytes, image.get_width(), image.get_height()])
	_check(result == OK and bytes > 20000, "%s saved (%d bytes)" % [name, bytes])


## Place the child on the ground at `at` and look from eye height at `target`.
func _stand(at: Vector3, target: Vector3, eye_height := 1.6) -> void:
	var ground := at
	explorer.global_position = ground
	explorer.velocity = Vector3.ZERO
	await physics_frame
	explorer.camera.global_position = Vector3(at.x, at.y + eye_height, at.z)
	explorer.camera.look_at(target, Vector3.UP)
	explorer.camera.make_current()


## Wait for the zone the game itself says it is in, and fail loudly after 30 s.
func _await_zone(want: String) -> void:
	var started := Time.get_ticks_msec()
	while str(game.save.zone) != want and Time.get_ticks_msec() - started < 30000:
		await physics_frame
	var took := Time.get_ticks_msec() - started
	var arrived := str(game.save.zone) == want
	print("TRAVEL274 want=%s got=%s took_ms=%d arrived=%s" % [want, str(game.save.zone), took, str(arrived)])
	_check(arrived, "Travel to %s arrived (got %s after %d ms)" % [want, str(game.save.zone), took])


func _scenario() -> void:
	var waited := 0
	while waited < 1400 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives before the stills")
	await _seconds(2.0)
	_check(not (is_instance_valid(game.cinematic) and game.cinematic.playing), "The opening cover is gone")

	await _snap("274-01-meadow-start")

	# 1. The reveal stand, from 267's probe: `stand=(3.8,7.8) ground=-0.49`.
	await _stand(STAND, BUD)
	await _frames(24)
	print("STILLS 274-02 stand=%s eye=%s target=%s" % [str(STAND), str(explorer.camera.global_position), str(BUD)])
	await _snap("274-02-reveal-bud")

	# 2. The market, from 265's camera.
	game._request_travel("market")
	await _await_zone("market")
	await _seconds(1.5)
	var market_eye := Vector3(-1.5, 3.4, 7.0)
	explorer.camera.global_position = market_eye
	explorer.camera.look_at(Vector3(-1.5, 2.6, 0.0), Vector3.UP)
	explorer.camera.make_current()
	await _frames(24)
	print("STILLS 274-03 eye=%s" % str(explorer.camera.global_position))
	await _snap("274-03-market")

	# 3. The reveal groups, back in the meadow: six biggest children of the island
	# runtime, each shot with the group in place and then hidden.
	game._request_travel("meadow")
	await _await_zone("meadow")
	await _seconds(1.5)
	await _stand(STAND, BUD)
	await _frames(24)
	var ranked: Array = []
	for child in game.island.get_children():
		if child is Node3D:
			var count: int = child.find_children("*", "MeshInstance3D", true, false).size()
			if count > 0:
				ranked.append([count, String(child.name)])
	ranked.sort_custom(func(a, b): return int(a[0]) > int(b[0]))
	print("STILLS 274 groups_found=%d" % ranked.size())
	var index := 4
	for row: Array in ranked.slice(0, 6):
		var raw := String(row[1])
		var label := raw.replace("@", "unnamed").replace("/", "-")
		var node: Node = game.island.get_node_or_null(NodePath(raw))
		print("GROUP274 group=%s meshes=%d index=%d node=%s" % [label, int(row[0]), index, str(node != null)])
		await _snap("274-%02d-group-%s-before" % [index, label])
		if node is Node3D:
			(node as Node3D).visible = false
			await _frames(8)
			await _snap("274-%02d-group-%s-after" % [index, label])
			(node as Node3D).visible = true
			await _frames(8)
		index += 1
	_check(ranked.size() >= 6, "Six groups were found and shot")
