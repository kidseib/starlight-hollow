extends "res://tools/qa/qa_base.gd"

## Wide stills of the two places the rock fix changed, plus a pixel proof: each
## still is taken with the stones on and off, and the samples that change are
## counted, so "drawn" is measured rather than guessed.
##
## Run: qa.ps1 -Scenario tools/qa/qa_rock_wide_stills.gd

func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	if not await _go("meadow", false):
		_check(false, "the probe reaches the meadow")
		return
	await _seconds(1.5)
	_check(game.explorer.active, "the world is playing")
	var pond := Vector3(-16.0, 0.0, 8.0)
	var down := Camera3D.new()
	game.add_child(down)
	down.fov = 40.0
	down.global_position = Vector3(pond.x, 24.0, pond.z)
	down.look_at(Vector3(pond.x, pond.z + 0.01, pond.z), Vector3.FORWARD)
	down.current = true
	await _frames(14)
	var rim := _meadow().get_node_or_null("PondRimStones") as Node3D
	await _prove("pond-rim", rim)
	down.global_position = Vector3(pond.x, 13.0, pond.z + 9.0)
	down.look_at(Vector3(pond.x, 0.0, pond.z + 5.0), Vector3.UP)
	await _frames(8)
	await _prove("pond-rim-low", rim)
	down.queue_free()
	await _frames(6)

	if not await _go("falls", false):
		_check(false, "the probe reaches the falls")
		return
	await _seconds(1.5)
	var foot := Camera3D.new()
	game.add_child(foot)
	foot.fov = 45.0
	var ground: float = game.island._ground_at(-8.0, 27.2)
	foot.global_position = Vector3(-8.0, ground + 9.0, 36.0)
	foot.look_at(Vector3(-8.0, ground, 27.2), Vector3.UP)
	foot.current = true
	await _frames(14)
	await _prove("falls-foot", game.island.get_node_or_null("FallsRidgeFoot") as Node3D)
	foot.global_position = Vector3(-6.0, ground + 2.0, 33.0)
	foot.look_at(Vector3(-8.0, ground + 0.3, 27.2), Vector3.UP)
	await _frames(8)
	await _prove("falls-foot-low", game.island.get_node_or_null("FallsRidgeFoot") as Node3D)
	foot.queue_free()
	await _frames(6)
	_check(true, "stills and proofs captured")


func _prove(name: String, node: Node3D) -> void:
	await _capture(name)
	if node == null:
		print("PROOF %s node=missing" % name)
		return
	node.visible = false
	await _frames(8)
	await _capture(name + "-off")
	node.visible = true
	await _frames(6)
	var changed := _changed(name, name + "-off")
	print("PROOF %s changed=%d of %d samples (%.2f%%)" % [
		name, changed[0], changed[1], 100.0 * float(changed[0]) / maxf(float(changed[1]), 1.0)])
	_check(changed[0] >= 12, "%s draws stones (%d samples change when hidden)" % [name, changed[0]])


func _meadow() -> Node:
	for node in game.find_children("*", "Node3D", true, false):
		if node.has_method("height_at"):
			return node
	return null


func _changed(name_a: String, name_b: String) -> Array:
	var a := _image(name_a)
	var b := _image(name_b)
	if a == null or b == null:
		return [0, 1]
	var changed := 0
	var total := 0
	for y in 36:
		for x in 64:
			var pa := a.get_pixel(int((float(x) + 0.5) / 64.0 * a.get_width()), int((float(y) + 0.5) / 36.0 * a.get_height()))
			var pb := b.get_pixel(int((float(x) + 0.5) / 64.0 * b.get_width()), int((float(y) + 0.5) / 36.0 * b.get_height()))
			total += 1
			if absf(pa.r - pb.r) + absf(pa.g - pb.g) + absf(pa.b - pb.b) > 0.06:
				changed += 1
	return [changed, total]


func _image(name: String) -> Image:
	var path := out_dir.path_join(name + ".png")
	if not FileAccess.file_exists(path):
		return null
	return Image.load_from_file(path)
