extends "res://tools/qa/qa_base.gd"

## Piece 179: the first controllable frame and the frames just after it, to show
## that the world is whole while the sweep's remaining draw finishes behind the
## child. Also times the first eight frames after control, which is where the
## work the sweep no longer blocks now lands.

var first_ms := 0.0
var worst_ms := 0.0


func _snap(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(png)
	_check(result == OK, "Saved %s.png" % name)


func _scenario() -> void:
	var waited := 0
	while waited < 1200 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives")
	print("FILL control_ms=%d" % int(game.time_to_control_ms))
	# The first frame the child has, timed from the moment control was handed over.
	var start := Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	first_ms = float(Time.get_ticks_usec() - start) / 1000.0
	await _snap("179-01-first-control")
	var last := Time.get_ticks_usec()
	for i in 8:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		worst_ms = maxf(worst_ms, float(now - last) / 1000.0)
		last = now
	print("FILL first_frame_ms=%.1f worst_of_next8_ms=%.1f" % [first_ms, worst_ms])
	await _snap("179-02-eight-frames-later")
	# Walk forward for a second: if the fill-in left a hole, a moving view shows it.
	explorer.global_position += Vector3(0.0, 0.0, -2.4)
	await _frames(6)
	await _snap("179-03-after-walking")
