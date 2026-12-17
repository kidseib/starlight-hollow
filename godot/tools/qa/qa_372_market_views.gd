extends "res://tools/qa/qa_base.gd"

## Piece 372: six fixed 1152x648 third-person stills of the Market square
## inside the Meadow hub, before and after the Market look pass. Same stands
## both times:
##   372-market-arrival  on PATH5 south-east of the market looking in
##   372-market-gate     on the worked-earth lane looking up the aisle
##   372-market-mid      on the aisle looking back to the spire and entry
##   372-market-east     on the east flank looking at the market
##   372-market-west     on the west flank looking at the market
##   372-market-hub      on the hub main path looking at the market
## Each still is measured with the 32x18 structure / colour metric the earlier
## zone look passes used (qa_370_meadow_views / qa_366_falls_views).
##
##   qa.ps1 -Out build/qa/372-market-views -Scenario tools/qa/qa_372_market_views.gd

const SHOTS := [
	["372-market-arrival", 15.0, -4.666667, 5.6, 5.2, 1.0],
	["372-market-gate", 7.55, 2.35, 7.7, 1.6, 6.2],
	["372-market-mid", 9.05, 6.6, 5.4, 3.2, 0.5],
	["372-market-east", 13.0, 4.2, 7.2, 2.4, 2.2],
	["372-market-west", 2.9, 8.8, 7.0, 1.6, 3.2],
	["372-market-hub", 1.1, 10.5, 7.0, 1.6, 3.2],
]
const NEW_NODES := ["MarketLanternSpire", "MarketSpiceJars"]
const GRID := Vector2i(32, 18)
const NEAR_RECT := Rect2(0.20, 0.88, 0.60, 0.10)
const WIDTH := 1152
const HEIGHT := 648


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(WIDTH, HEIGHT)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.8)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	var island: Node3D = game.island
	_check(island.id == "meadow", "the probe starts in the Meadow hub (island=%s)" % island.id)
	for nm in NEW_NODES:
		var node: Node = game.world.find_child(nm, true, false)
		if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			print("AUD372_READ name=%s instances=%d" % [nm, (node as MultiMeshInstance3D).multimesh.instance_count])
		elif node != null:
			print("AUD372_READ name=%s class=%s" % [nm, node.get_class()])
		else:
			print("AUD372_READ name=%s missing=true" % nm)
	explorer.third_person = true
	for shot: Array in SHOTS:
		var tag: String = str(shot[0])
		var sx: float = float(shot[1])
		var sz: float = float(shot[2])
		var ground: float = island._ground_at(sx, sz)
		_play_shot(Vector3(sx, ground + 0.12, sz),
			Vector3(float(shot[3]), float(game.world.height_at(float(shot[3]), float(shot[5]))) + float(shot[4]), float(shot[5])), tag)
		await _seconds(0.7)
		explorer.camera.make_current()
		await _frames(12)
		await _capture(tag)
		var cam: Camera3D = explorer.camera
		print("AUD372_STILL %s child=%s cam=%s look=%s draws=%d prims=%d" % [
			tag, str(explorer.global_position.round()), str(cam.global_position.round()),
			str(Vector3(float(shot[3]), float(shot[4]), float(shot[5])).round()),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		])
		var png := out_dir.path_join(tag + ".png")
		_check(FileAccess.file_exists(png), tag + " still was written")
		var img := Image.load_from_file(png)
		_check(img != null and img.get_width() == WIDTH and img.get_height() == HEIGHT,
			tag + " is %dx%d (%s)" % [WIDTH, HEIGHT, "missing" if img == null else "%dx%d" % [img.get_width(), img.get_height()]])
		if img != null:
			var got := _measure(img)
			print("AUD372_VIEWMEASURE %s mean=%.3f structure=%.3f colours=%d near=%.3f" % [
				tag, got.mean, got.structure, got.colours, got.near,
			])
	print("AUD372_VIEWS_DONE stills=%d" % SHOTS.size())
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
	var seen := {}
	for y in GRID.y:
		for x in GRID.x:
			var c := image.get_pixel(clampi(int((float(x) + 0.5) / GRID.x * w), 0, w - 1), clampi(int((float(y) + 0.5) / GRID.y * h), 0, h - 1))
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			total += lum
			seen[Vector3i(int(c.r * 15.0), int(c.g * 15.0), int(c.b * 15.0))] = true
	var n := float(GRID.x * GRID.y)
	var mean := total / n
	var structure := 0.0
	var steps := 0
	for y in GRID.y:
		for x in GRID.x:
			var c := image.get_pixel(clampi(int((float(x) + 0.5) / GRID.x * w), 0, w - 1), clampi(int((float(y) + 0.5) / GRID.y * h), 0, h - 1))
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			if x + 1 < GRID.x:
				var c2 := image.get_pixel(clampi(int((float(x) + 1.5) / GRID.x * w), 0, w - 1), clampi(int((float(y) + 0.5) / GRID.y * h), 0, h - 1))
				structure += absf(lum - (0.2126 * c2.r + 0.7152 * c2.g + 0.0722 * c2.b))
				steps += 1
			if y + 1 < GRID.y:
				var c3 := image.get_pixel(clampi(int((float(x) + 0.5) / GRID.x * w), 0, w - 1), clampi(int((float(y) + 1.5) / GRID.y * h), 0, h - 1))
				structure += absf(lum - (0.2126 * c3.r + 0.7152 * c3.g + 0.0722 * c3.b))
				steps += 1
	var near_total := 0.0
	var near_n := 0
	var x0 := int(NEAR_RECT.position.x * w)
	var x1 := int(NEAR_RECT.end.x * w)
	var y0 := int(NEAR_RECT.position.y * h)
	var y1 := int(NEAR_RECT.end.y * h)
	for y in range(y0, mini(y1, h)):
		for x in range(x0, mini(x1, w)):
			var c := image.get_pixel(x, y)
			near_total += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			near_n += 1
	return {
		"mean": mean,
		"structure": structure / maxf(float(steps), 1.0),
		"colours": seen.size(),
		"near": near_total / maxf(float(near_n), 1.0),
	}
