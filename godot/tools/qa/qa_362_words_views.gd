extends "res://tools/qa/qa_base.gd"

## Piece 362: five fixed 1280x720 third-person stills of Storysong Glade (Words),
## before and after the zone look pass. Same stands both times:
##   362-words-arrival  on the main walking line at arrival (0, 30), looking at the stage
##   362-words-gate     on the way in at (0, 21), looking at the stage
##   362-words-far      on the far south trail at (0, -18), looking back at the stage
##   362-words-east     on the east arm at (18, 4), looking at the stage
##   362-words-west     on the west arm at (-16, 6), looking at the stage
## Each still is measured with the 32x18 structure / colour metric the earlier
## zone look passes used (qa_look_play / qa_185_words_look).
##
##   qa.ps1 -Out build/qa/362-before-words-views -Scenario tools/qa/qa_362_words_views.gd
##   qa.ps1 -Out build/qa/362-after-words-views  -Scenario tools/qa/qa_362_words_views.gd

const SHOTS := [
	["362-words-arrival", 0.0, 30.0, 0.0, 2.4, 14.0],
	["362-words-gate", 0.0, 21.0, 0.0, 2.4, 14.0],
	["362-words-far", 0.0, -18.0, 0.0, 2.2, 14.0],
	["362-words-east", 18.0, 4.0, 0.0, 2.6, 14.0],
	["362-words-west", -16.0, 6.0, 0.0, 2.6, 14.0],
]
const GRID := Vector2i(32, 18)
const NEAR_RECT := Rect2(0.20, 0.88, 0.60, 0.10)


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
	if not await _go("words"):
		_check(false, "the probe reaches Words")
		return
	var hour = game.catalog.zones["words"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.4)
	var island = game.island
	var draws := 0
	var pieces := 0
	if is_instance_valid(island.words_dress):
		for child in island.words_dress.get_children():
			var batch := child as MultiMeshInstance3D
			if batch == null or batch.multimesh == null:
				continue
			draws += 1
			pieces += batch.multimesh.instance_count
	print("AUD362_DRESS draws=%d pieces=%d" % [draws, pieces])
	explorer.third_person = true
	for shot: Array in SHOTS:
		var tag: String = str(shot[0])
		var sx: float = float(shot[1])
		var sz: float = float(shot[2])
		var ground: float = island._ground_at(sx, sz)
		_play_shot(Vector3(sx, ground + 0.12, sz),
			Vector3(float(shot[3]), float(island._ground_at(float(shot[3]), float(shot[5]))) + float(shot[4]), float(shot[5])), tag)
		await _seconds(0.7)
		explorer.camera.make_current()
		await _frames(12)
		await _capture(tag)
		var cam: Camera3D = explorer.camera
		print("AUD362_STILL %s child=%s cam=%s look=%s draws=%d prims=%d" % [
			tag, str(explorer.global_position.round()), str(cam.global_position.round()),
			str(Vector3(float(shot[3]), float(shot[4]), float(shot[5])).round()),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		])
		var png := out_dir.path_join(tag + ".png")
		_check(FileAccess.file_exists(png), tag + " still was written")
		var img := Image.load_from_file(png)
		_check(img != null and img.get_width() == 1280 and img.get_height() == 720,
			tag + " is 1280x720 (%s)" % ("missing" if img == null else "%dx%d" % [img.get_width(), img.get_height()]))
		if img != null:
			var got := _measure(img)
			print("AUD362_VIEWMEASURE %s mean=%.3f structure=%.3f colours=%d near=%.3f" % [
				tag, got.mean, got.structure, got.colours, got.near,
			])
	print("AUD362_VIEWS_DONE stills=%d" % SHOTS.size())
	_complete()


func _play_shot(at: Vector3, look: Vector3, _tag: String) -> void:
	explorer.set_active(true)
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	_aim_at(look)


func _measure(image: Image) -> Dictionary:
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var total_sq := 0.0
	var seen := {}
	for y in GRID.y:
		for x in GRID.x:
			var c := image.get_pixel(clampi(int((float(x) + 0.5) / GRID.x * w), 0, w - 1), clampi(int((float(y) + 0.5) / GRID.y * h), 0, h - 1))
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			total += lum
			total_sq += lum * lum
			seen[Vector3i(int(c.r * 15.0), int(c.g * 15.0), int(c.b * 15.0))] = true
	var n := float(GRID.x * GRID.y)
	var mean := total / n
	return {
		"mean": mean,
		"structure": sqrt(maxf(0.0, total_sq / n - mean * mean)),
		"colours": seen.size(),
		"near": _region(image, NEAR_RECT),
	}


func _region(image: Image, rect: Rect2) -> float:
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var count := 0
	for y in 10:
		for x in 12:
			var u := rect.position.x + rect.size.x * (float(x) + 0.5) / 12.0
			var v := rect.position.y + rect.size.y * (float(y) + 0.5) / 10.0
			var c := image.get_pixel(clampi(int(u * w), 0, w - 1), clampi(int(v * h), 0, h - 1))
			total += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			count += 1
	return total / maxf(float(count), 1.0)
