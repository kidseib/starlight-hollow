extends "res://tools/qa/qa_base.gd"

## What the Peaks field pass costs, measured on the frame a child plays: a window,
## the default 4 m chase camera, standing where she arrives and looking down the
## zone's middle. 120 frames with the dressing shown, then 120 with it hidden,
## twice, so the difference is the cost of the added ground alone.
##
## The floor is the 45 fps budget: 22.22 ms a frame.
##
## Run windowed: this needs a real frame.

const SAMPLES := 120
const FLOOR_MS := 1000.0 / 45.0


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the cost probe needs a window")
		return
	if not await _go("peaks", true):
		_check(false, "the probe reaches the Peaks")
		return
	# The empty scene loads its details over the first frames; a sample taken
	# inside that would read the load, not the zone.
	await _wait_control()
	var island = game.island
	var ex = game.explorer
	var stand := Vector3(0.0, 0.0, 31.2)
	ex.global_position = Vector3(stand.x, island._ground_at(stand.x, stand.z) + 0.10, stand.z)
	await _frames(6)
	await _turn_to(Vector3(0.0, 1.4, 12.0), 0.05)
	await _seconds(1.6)
	print("LOOK_COST view=%dx%d camera=%s zone=%s dress=%s" % [
		DisplayServer.window_get_size().x, DisplayServer.window_get_size().y,
		"chase" if ex.third_person else "first", island.id,
		"yes" if is_instance_valid(island.peaks_dress) else "no",
	])
	var shown: Array[float] = []
	var hidden: Array[float] = []
	for pass_index in 2:
		island.set_peaks_dress_visible(true)
		shown.append(await _sample())
		island.set_peaks_dress_visible(false)
		hidden.append(await _sample())
	island.set_peaks_dress_visible(true)
	var on_ms := (shown[0] + shown[1]) * 0.5
	var off_ms := (hidden[0] + hidden[1]) * 0.5
	var cost := on_ms - off_ms
	print("LOOK_COST on_ms=%.2f on_fps=%.1f off_ms=%.2f off_fps=%.1f cost_ms=%.2f floor_ms=%.2f" % [
		on_ms, 1000.0 / on_ms, off_ms, 1000.0 / off_ms, cost, FLOOR_MS,
	])
	_check(on_ms < FLOOR_MS, "the Peaks frame with the dressing is inside the 45 fps floor (%.2f < %.2f ms)" % [on_ms, FLOOR_MS])
	_check(cost < 1.5, "the dressing costs less than 1.5 ms a frame (%.2f ms)" % cost)


func _sample() -> float:
	for i in 10:
		await process_frame
	var start := Time.get_ticks_usec()
	for i in SAMPLES:
		await process_frame
	return float(Time.get_ticks_usec() - start) / 1000.0 / float(SAMPLES)
