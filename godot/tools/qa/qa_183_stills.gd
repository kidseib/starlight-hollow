extends "res://tools/qa/qa_base.gd"

## Piece 183: prove the sprite warm cannot be seen. The cover draws twenty copies
## of the authored Sprite3D in front of the warm camera and frees them. This probe
## takes three stills of the Meadow in the state a child meets it — before control,
## the first controllable frame, and after ten steps of walking — and checks that
## the world still carries exactly its own twenty sprites and no copy of them.

const STEPS := 60


func _sprite_count() -> int:
	var count := 0
	for node: Node in game.find_children("*", "Sprite3D", true, false):
		if is_instance_valid(node) and (node as Node3D).is_visible_in_tree():
			count += 1
	return count


func _scenario() -> void:
	var before_control := _sprite_count()
	await _capture("183-01-before-control")
	var waited := 0
	while waited < 1600 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives")
	# The warm's copies are freed the frame after they draw; a leaked one would
	# sit in the tree as an unnamed Sprite3D child of the meadow.
	var stray := 0
	for child: Node in game.get_children():
		if child is Sprite3D:
			stray += 1
	_check(stray == 0, "The sprite warm left no copy in the meadow")
	var at_control := _sprite_count()
	_check(at_control == before_control and at_control > 0,
		"The world carries its own %d sprites before control and %d after" % [before_control, at_control])
	await _frames(3)
	await _capture("183-02-first-frame")
	var start: Vector3 = explorer.global_position
	_key(KEY_W, true)
	await _frames(STEPS)
	_key(KEY_W, false)
	await _frames(4)
	var walked := explorer.global_position.distance_to(start)
	_check(walked > 3.0, "The child walks %.1f m before the last still" % walked)
	await _capture("183-03-after-walk")
	# The first still is taken while the cover is up, so it must be dark: a copy
	# leaking over the cover would light it up, and that is what this measures.
	var cover := Image.load_from_file(out_dir.path_join("183-01-before-control.png"))
	_check(cover != null, "The before-control still exists")
	if cover != null:
		var sum := 0.0
		var bright := 0
		var counted := 0
		for y in range(0, cover.get_height(), 4):
			for x in range(0, cover.get_width(), 4):
				var c := cover.get_pixel(x, y)
				var luminance := (c.r + c.g + c.b) / 3.0
				sum += luminance
				counted += 1
				if luminance > 0.25:
					bright += 1
		var mean := sum / float(maxi(counted, 1))
		print("STILLS183 cover_mean=%.4f bright=%d of %d" % [mean, bright, counted])
		_check(mean < 0.12 and bright * 100 <= counted, "The cover is still black mean=%.4f bright=%d of %d" % [mean, bright, counted])
	for name in ["183-02-first-frame", "183-03-after-walk"]:
		var path := out_dir.path_join(name + ".png")
		var file := FileAccess.open(path, FileAccess.READ)
		_check(file != null and file.get_length() > 20000, "Still %s is a real frame" % name)
		if file != null:
			file.close()
