extends "res://tools/qa/qa_base.gd"

## The look of every zone from the real play camera, in one run.
##
## The chase camera is the default view, so the frame a child judges is the one
## from about 4.45 m behind the head, not a free camera and not the old eye.
## Each zone is measured where the child arrives and aims at that zone's opening
## lamp, which is the authored landmark of the view.
##
## Four numbers per zone, all from one 32x18 sample of the saved still:
##   mean      brightness, so a wash or a black frame shows
##   structure the luminance spread; a flat frame that reads as one band scores low
##   colours   distinct 4-bit colours; a flat frame has few
##   near      the bottom 10% centre band, the ground the child walks on
## A zone that reads weakest is the one with the lowest structure, with colours
## as the tie-break. Nothing here changes the game.

const GRID := Vector2i(32, 18)
const NEAR_RECT := Rect2(0.20, 0.88, 0.60, 0.10)
const POND_STAND := Vector3(-8.5, 0.0, 12.5)
const POND_LOOK := Vector3(-16.0, -1.4, 8.0)

var rows: Array = []


func _scenario() -> void:
	await _wait_control()
	for zone: String in game.catalog.star_order:
		if game.island.id != zone and not await _go(zone):
			_check(false, "The probe reached %s" % zone)
			continue
		await _time_of_day(zone)
		var lamp = game.island.opening_lamp
		var look: Vector3 = explorer.global_position + (-explorer.global_transform.basis.z) * 8.0
		if lamp != null:
			look = lamp.point()
		_aim_at(look)
		explorer.velocity = Vector3.ZERO
		_ensure_playing()
		await _seconds(0.8)
		await _frames(10)
		var name := "zone-" + zone
		await _capture(name)
		var image := _image(name)
		if image == null:
			_check(false, "A still was saved for %s" % zone)
			continue
		var got := _measure(image)
		var gap := explorer.global_position.distance_to(lamp.point()) if lamp != null else 0.0
		rows.append({"zone": zone, "structure": got.structure, "colours": got.colours})
		print("LOOK zone=%s mean=%.3f structure=%.3f colours=%d near=%.3f lamp_gap=%.1f file=%s.png" % [
			zone, got.mean, got.structure, got.colours, got.near, gap, name,
		])
		_check(got.structure > 0.02, "%s is not a flat wash (structure %.3f)" % [zone, got.structure])
		if zone == "falls":
			# A second still close to the boots, so the new ground layers can be
			# seen at the size a child sees them, not only as a whole frame.
			_aim_at(explorer.global_position + Vector3(0, -1.0, 0) + (-explorer.global_transform.basis.z) * 2.6)
			await _seconds(0.5)
			await _frames(8)
			await _capture("falls-ground-close")
	await _pond_rim()
	_report()


func _pond_rim() -> void:
	if game.island.id != "meadow" and not await _go("meadow"):
		_check(false, "The probe reached the Meadow for the pond")
		return
	await _seconds(0.6)
	explorer.global_position = Vector3(POND_STAND.x, game.island._ground_at(POND_STAND.x, POND_STAND.z) + 0.05, POND_STAND.z)
	explorer.velocity = Vector3.ZERO
	_aim_at(POND_LOOK)
	_ensure_playing()
	await _seconds(1.2)
	await _frames(12)
	# Stand the child on the bank and let the chase camera settle: this is the
	# distance the pond is judged from, not a free camera pushed into the water.
	await _capture("pond-rim-chase")
	var image := _image("pond-rim-chase")
	if image == null:
		_check(false, "A still was saved at the pond bank")
		return
	var stones = null
	# Search the whole tree: the Meadow world is a child of the island, and the
	# island's own subtree lookup missed the batching node on one run.
	for node in root.find_children("PondRimStones", "Node3D", true, false):
		stones = node as Node3D
	var count := 0
	var mm := stones as MultiMeshInstance3D if stones != null else null
	if mm != null and mm.multimesh != null:
		count = mm.multimesh.instance_count
	print("POND_RIM node=%s instances=%d" % ["found" if stones != null else "missing", count])
	var eye: Vector3 = explorer.camera.global_position
	var gap: float = eye.distance_to(Vector3(-16.0, -1.4, 8.0))
	if stones == null:
		print("POND_RIM stones=missing stand=%s eye=%s gap_to_pond=%.1f water=%.3f" % [
			str(explorer.global_position.round()), str(eye.round()), gap, _water(image),
		])
		return
	var shown := _water(image)
	stones.visible = false
	_ensure_playing()
	await _seconds(0.4)
	for i in 6:
		await RenderingServer.frame_post_draw
	var without := root.get_texture().get_image()
	without.save_png(out_dir.path_join("pond-rim-no-stones.png"))
	stones.visible = true
	await _seconds(0.3)
	var hidden := _water(without)
	# How much of the frame the shore stones are: every sample that changes when
	# the ring is hidden. A stone ring that changed no pixels would be invisible
	# at this distance whatever its colour.
	var changed := 0
	var total := 0
	var delta := 0.0
	for y in 36:
		for x in 64:
			var u := (float(x) + 0.5) / 64.0
			var v := (float(y) + 0.5) / 36.0
			var a := _lum_at(image, u, v)
			var b := _lum_at(without, u, v)
			total += 1
			delta += absf(a - b)
			if absf(a - b) > 0.02:
				changed += 1
	print("POND_RIM stones=shown stand=%s eye=%s gap_to_pond=%.1f band=%.3f->%.3f delta=%+.3f changed=%d/%d mean_abs=%.4f" % [
		str(explorer.global_position.round()), str(eye.round()), gap, shown, hidden, shown - hidden,
		changed, total, delta / float(total),
	])
	_check(changed * 100 >= total, "The shore stones change at least 1%% of the frame (%d of %d samples)" % [changed, total])


func _lum_at(image: Image, u: float, v: float) -> float:
	var w := image.get_width()
	var h := image.get_height()
	var c := image.get_pixel(clampi(int(u * w), 0, w - 1), clampi(int(v * h), 0, h - 1))
	return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b


## The band the water and its rim fill: the still's lower middle.
func _water(image: Image) -> float:
	return _region(image, Rect2(0.18, 0.58, 0.64, 0.24))


func _time_of_day(zone: String) -> void:
	# The zone's own hour is the authored look; a probe that measured the same
	# clock everywhere would compare a dusk zone with a noon one.
	var hour = game.catalog.zones[zone].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(0.2)


func _image(name: String) -> Image:
	var path := out_dir.path_join(name + ".png")
	if not FileAccess.file_exists(path):
		return null
	return Image.load_from_file(path)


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
			# 4 bits per channel: 4,096 possible keys, so "colours" counts real
			# variety and a gradient wash still reads as one or two.
			seen[Vector3i(int(c.r * 15.0), int(c.g * 15.0), int(c.b * 15.0))] = true
	var n := float(GRID.x * GRID.y)
	var mean := total / n
	return {
		"mean": mean,
		"structure": sqrt(maxf(0.0, total_sq / n - mean * mean)),
		"colours": seen.size(),
		"near": _region(image, NEAR_RECT),
	}


func _report() -> void:
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.structure) < float(b.structure))
	if rows.is_empty():
		print("LOOK ranking: no zone measured")
		return
	var line := ""
	for row: Dictionary in rows:
		line += "%s=%.3f/%d " % [row.zone, row.structure, row.colours]
	print("LOOK ranking weakest_first: %s" % line)
	print("LOOK weakest=%s structure=%.3f colours=%d" % [rows[0].zone, rows[0].structure, rows[0].colours])


## The game's own travel, then a wait for the landing: the same call the portal
## makes, not a probe-only teleport.
func _go(zone: String) -> bool:
	game._travel(zone)
	await _seconds(1.6)
	await _frames(10)
	for i in 120:
		if game.island.id == zone:
			return true
		await physics_frame
	return false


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


func _wait_control() -> void:
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
