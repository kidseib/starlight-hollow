extends "res://tools/qa/qa_base.gd"

## Piece 184: the Falls on the game's own look measure, from every stand this
## pass has, with the option to shoot the same stands again after a change.
##
## The metric is `qa_look_play.gd`'s, line for line: a 32x18 grid of points over
## the saved still, mean luminance, the spread of those points (structure), the
## distinct 4-bit colours, and the near band the child walks on. The arrival
## stand is that probe's own: the spawn, aimed at the zone's opening lamp.
##
## `STARLIGHT_QA_TAG` names the run (before / after), so the frames of a change
## are the same stands and not two different walks.
##
## Run windowed: the engine grab needs a real frame.

const GRID := Vector2i(32, 18)
const NEAR_RECT := Rect2(0.20, 0.88, 0.60, 0.10)

## [tag, stand x, stand z, look x, look y, look z]. Stand A is -1, -1: that is
## `qa_look_play`'s own stand, where the child arrives, untouched.
## [tag, stand x, stand z, look x, look y, look z]
const STANDS := [
	["A-arrival", -1.0, -1.0, 0.0, 0.0, 0.0],
	["B-play", 2.4, 28.8, 2.2, 1.0, 24.6],
	["C-middle", 1.0, 20.6, -0.4, 2.0, 13.6],
	["D-ledge", 1.4, 28.6, 4.2, 2.2, 24.0],
	["E-shelf", 1.0, 26.4, 4.2, 3.6, 24.0],
]


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the look probe needs a window")
		return
	await _wait_control()
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls")
		return
	# The zone's own hour is the authored look, the same line `qa_look_play`
	# sets before it measures. Without it the Falls is measured at another
	# hour and its number cannot be compared with the ranking.
	var hour = game.catalog.zones["falls"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.8)
	var Island = game.island
	var ex = game.explorer
	var tag := OS.get_environment("STARLIGHT_QA_TAG")
	if tag.is_empty():
		tag = "run"
	var draws := 0
	var pieces := 0
	if is_instance_valid(Island.falls_dress):
		for child in Island.falls_dress.get_children():
			var batch := child as MultiMeshInstance3D
			if batch == null or batch.multimesh == null:
				continue
			draws += 1
			pieces += batch.multimesh.instance_count
	var bodies := 0
	if is_instance_valid(Island.falls_dress):
		for item in Island.falls_dress.find_children("*", "CollisionObject3D", true, false):
			bodies += 1
	print("F184_DRESS draws=%d pieces=%d bodies=%d" % [draws, pieces, bodies])
	# The landmark's own warm lamps, which no cost probe has ever measured. They
	# are children of the landmark node, not of the island, so they are counted
	# here from the live tree.
	var lamps := 0
	if is_instance_valid(Island.landmark):
		for node: Node in Island.landmark.find_children("*", "OmniLight3D", true, false):
			var light := node as OmniLight3D
			lamps += 1
			print("F184_LAMP %d energy=%.2f range=%.1f at=%s visible=%s" % [
				lamps, light.light_energy, light.omni_range,
				str(light.global_position.round()), str(light.visible),
			])
	print("F184_LAMPS landmark=%d" % lamps)
	var lamp = Island.opening_lamp
	var rows := []
	for stand: Array in STANDS:
		var at := Vector2(float(stand[1]), float(stand[2]))
		# -1, -1 is the arrival sentinel: she is left exactly where she landed.
		if not (absf(at.x + 1.0) < 0.001 and absf(at.y + 1.0) < 0.001):
			ex.global_position = Vector3(at.x, Island._ground_at(at.x, at.y) + 0.10, at.y)
			ex.velocity = Vector3.ZERO
		await _frames(8)
		if str(stand[0]) == "A-arrival" and lamp != null:
			_aim_at(lamp.point())
		else:
			_aim_at(Vector3(float(stand[3]), float(stand[4]), float(stand[5])))
		await _seconds(1.1)
		await _frames(10)
		var name := "184-%s-%s" % [str(stand[0]), tag]
		await _capture(name)
		var image: Image = Image.load_from_file(out_dir.path_join(name + ".png"))
		if image == null:
			_check(false, "a still was saved for stand %s" % str(stand[0]))
			continue
		var got := _measure(image)
		rows.append([str(stand[0]), got])
		print("F184 stand=%s tag=%s mean=%.3f structure=%.3f colours=%d near=%.3f stand_at=%s cam=%s" % [
			str(stand[0]), tag, got.mean, got.structure, got.colours, got.near,
			str(ex.global_position.round()), str(ex.camera.global_position.round()),
		])
		_check(got.structure > 0.02, "stand %s is not a flat wash (structure %.3f)" % [str(stand[0]), got.structure])
	print("F184_SUMMARY tag=%s stands=%d draws=%d pieces=%d bodies=%d" % [tag, rows.size(), draws, pieces, bodies])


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
