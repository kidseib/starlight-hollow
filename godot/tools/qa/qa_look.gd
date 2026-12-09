extends "res://tools/qa/qa_base.gd"

## The one capture probe for look work. Each view is a name, a stand point and a
## look point. The probe makes sure the world is really playing, puts the child's
## eye at 1.45 m on the stand, waits ten drawn frames, reads the window texture
## and refuses to save a frame that is flat or black: a uniform image is a failed
## capture, printed as LOOK_FLAT and counted as an error, never a picture.
##
## Run:
##   STARLIGHT_QA_GRABBER=0 godot --path godot --script res://tools/qa/qa_look.gd -- <outdir>

const EYE := 1.45
const DRAWN_FRAMES := 10
## A real frame has a brightness range and many colours; a black frame or a
## flat card has almost none.
const MIN_RANGE := 0.03
const MIN_COLOURS := 8


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	# Readiness is not a frame count. The first-view warmup veil is a full-screen
	# `ColorRect` (#111321) over the HUD for 14-16 s; a capture during it is a
	# flat dark frame, and that is what the old `art_meadow.gd` took. Wait until
	# the veil is gone and the child is in control, then let two real seconds run.
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game) and is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	var ready := is_instance_valid(explorer) and explorer.active
	_check(ready, "The world is playing before the first capture (waited %d frames)" % waited)

	var spawn: Vector3 = explorer.global_position
	var forward := -explorer.global_transform.basis.z
	await _shot("meadow-01-spawn", spawn, spawn + Vector3(forward.x, 0.0, forward.z) * 10.0 + Vector3(0, 0.1, 0))
	# The market from the walked path, north-west of the pavilion, so a counter
	# faces the camera.
	await _shot("meadow-02-market-8m", Vector3(0.90, 0.0, 5.90), Vector3(6.60, 1.20, 0.20))
	await _shot("meadow-03-market-4m", Vector3(1.15, 0.0, 5.40), Vector3(4.80, 1.10, 3.40))
	await _shot("meadow-04-market-counter", Vector3(5.00, 0.0, 1.80), Vector3(6.60, 1.00, 0.20))
	# From the pond's edge, off the bridge's own parapet: the first stand was
	# inside the arch and photographed its inside.
	var bridge := Vector3(PondBridgeFrame.CENTRE.x, 0.0, PondBridgeFrame.CENTRE.z)
	await _shot("meadow-06-bridge-pond", bridge + Vector3(-9.0, 0.0, 5.0), bridge + Vector3(0.0, 0.9, 0.0))
	# The ledge stands at (4.2, 24) in the Meadow (`qa_ledge_beat` presses at
	# (4.0, 25.0) there). The trail runs at x 0, the shelf at x 4.2, and the
	# answer sign stands north of it, so the clear line is straight east.
	await _shot("meadow-05-ledge-below", Vector3(0.20, 0.0, 24.00), Vector3(4.20, 1.90, 24.00))


func _shot(name: String, stand: Vector3, look: Vector3) -> void:
	if not capture_enabled:
		print("LOOK_SKIP name=%s (capture disabled, headless)" % name)
		return
	var ground: float = game.island._ground_at(stand.x, stand.z)
	explorer.global_position = Vector3(stand.x, ground + 0.05, stand.z)
	explorer.velocity = Vector3.ZERO
	_aim_at(look)
	explorer.camera.global_position = Vector3(stand.x, ground + EYE, stand.z)
	explorer.camera.look_at(look, Vector3.UP)
	explorer.camera.make_current()
	await _frames(20)
	for i in DRAWN_FRAMES:
		await RenderingServer.frame_post_draw
	_ensure_playing()
	for i in 3:
		await RenderingServer.frame_post_draw
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	var image: Image = root.get_texture().get_image()
	var stats := _stats(image)
	var flat: bool = stats[0] < MIN_RANGE or stats[1] < MIN_COLOURS
	if flat:
		push_error("LOOK_FLAT %s range=%.3f colours=%d mean=%.3f" % [name, stats[0], stats[1], stats[2]])
		errors += 1
		print("LOOK_FLAT name=%s range=%.3f colours=%d mean=%.3f (NOT saved)" % [name, stats[0], stats[1], stats[2]])
		return
	image.save_png(png)
	print("LOOK name=%s at=%s look=%s range=%.3f colours=%d mean=%.3f file=%s" % [
		name, str(stand.round()), str(look.round()), stats[0], stats[1], stats[2], png.get_file()])


## [brightness range, distinct quantised colours, mean brightness] over a 64x36 grid.
func _stats(image: Image) -> Array:
	if image.is_empty():
		return [0.0, 0, 0.0]
	var lo := 1.0
	var hi := 0.0
	var total := 0.0
	var seen := {}
	var w := image.get_width()
	var h := image.get_height()
	for y in 36:
		for x in 64:
			var px: Vector2i = Vector2i(int(float(x) / 64.0 * w), int(float(y) / 36.0 * h))
			var c := image.get_pixelv(px)
			var lum: float = 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			lo = minf(lo, lum)
			hi = maxf(hi, lum)
			total += lum
			seen[Vector3i(int(c.r * 12.0), int(c.g * 12.0), int(c.b * 12.0))] = true
	return [hi - lo, seen.size(), total / (64.0 * 36.0)]
