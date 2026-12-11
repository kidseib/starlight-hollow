extends "res://tools/qa/qa_base.gd"

## Piece 177 light stills: the Meadow lantern dark, then the same camera stand
## 1.4 s after it is lit. The point is the ground, so the probe measures the mean
## brightness of the band of ground in front of the lantern in both frames and
## prints the two numbers beside the PNGs.

const BAND := Rect2i(560, 640, 800, 300)

var dark_mean := 0.0
var dark_shot: Image


func _mean_band(image: Image) -> float:
	var total := 0.0
	var count := 0
	for y in range(BAND.position.y, BAND.end.y, 4):
		for x in range(BAND.position.x, BAND.end.x, 4):
			var c := image.get_pixel(x, y)
			total += (c.r * 0.2126 + c.g * 0.7152 + c.b * 0.0722)
			count += 1
	return total / float(maxi(count, 1))


func _shot(name: String) -> Image:
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(png)
	_check(result == OK, "Saved %s.png" % name)
	return image


func _scenario() -> void:
	var waited := 0
	while waited < 1200 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives")

	var lantern = game.island.zone_lantern
	if not is_instance_valid(lantern):
		_check(false, "The Meadow lantern exists")
		return
	var at: Vector3 = lantern.global_position
	# One stand for both shots: 3.4 m back, 2.2 m above the base, looking at the
	# lantern's body so its foot and the ground in front of it fill the frame.
	explorer.global_position = at + Vector3(0.0, 0.0, 2.6)
	explorer.camera.global_position = at + Vector3(0.0, 2.2, 3.4)
	explorer.camera.look_at(at + Vector3(0.0, 0.9, 0.0), Vector3.UP)
	explorer.camera.make_current()
	await _frames(14)
	_check(not lantern.is_lantern_lit(), "The lantern is dark for the first shot")
	dark_shot = await _shot("177-01-dark")
	dark_mean = _mean_band(dark_shot)

	lantern._pay()
	await _seconds(0.4)
	var early: Image = await _shot("177-02-bloom")
	var early_mean := _mean_band(early)
	await _seconds(1.4)
	var lit: Image = await _shot("177-03-settled")
	var lit_mean := _mean_band(lit)
	_check(lantern.is_lantern_lit(), "The lantern is lit for the later shots")
	_check(lit_mean > dark_mean + 0.004, "The ground band is brighter after the relight (%.4f -> %.4f)" % [dark_mean, lit_mean])

	# Count the pixels that changed by more than a small step: that is the area of
	# ground the pool covers, not a whole-screen brightness shift.
	var changed := 0
	var sampled := 0
	for y in range(BAND.position.y, BAND.end.y, 4):
		for x in range(BAND.position.x, BAND.end.x, 4):
			var a := dark_shot.get_pixel(x, y)
			var b := lit.get_pixel(x, y)
			var d := absf(b.r - a.r) + absf(b.g - a.g) + absf(b.b - a.b)
			if d > 0.03:
				changed += 1
			sampled += 1
	var share := 100.0 * float(changed) / float(maxi(sampled, 1))
	print("STORY_LIGHT band_mean dark=%.4f bloom=%.4f settled=%.4f changed=%.1f%%" % [dark_mean, early_mean, lit_mean, share])
	print("STORY_LIGHT pool scale=%.2f alpha=%.3f glow=%.2f range=%.2f" % [
		lantern.pool.scale.x, lantern.pool_mat.albedo_color.a,
		lantern.glow.light_energy, lantern.glow.omni_range,
	])
	_check(share > 6.0, "At least a sixth of the ground band changes (%.1f%%)" % share)
