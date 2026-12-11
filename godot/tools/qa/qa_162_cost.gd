extends "res://tools/qa/qa_base.gd"

## What the two new ways to move cost, measured against a control run on the
## same stand: 120 frames with the pads, the column and the perch shown, then
## 120 with them hidden, twice. The 45 fps floor is 22.2 ms a frame.

const SAMPLES := 120
const FLOOR_MS := 1000.0 / 45.0


func _scenario() -> void:
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls")
		return
	var island = game.island
	var ex = game.explorer
	# Stand where a child sees the toys: the arrival path, looking at the shelf
	# and the column.
	var stand := Vector3(2.0, 0.0, 30.5)
	ex.global_position = Vector3(stand.x, island._ground_at(stand.x, stand.z) + 0.08, stand.z)
	await _frames(6)
	await _turn_to(Vector3(9.0, 2.0, 24.0), 0.05)
	await _seconds(1.2)
	var shown: Array[float] = []
	var hidden: Array[float] = []
	for pass_index in 2:
		island.set_move_toys_visible(true)
		shown.append(await _sample())
		island.set_move_toys_visible(false)
		hidden.append(await _sample())
	island.set_move_toys_visible(true)
	var on_ms := (shown[0] + shown[1]) * 0.5
	var off_ms := (hidden[0] + hidden[1]) * 0.5
	var cost := on_ms - off_ms
	print("TOYS_COST on_ms=%.2f on_fps=%.1f off_ms=%.2f off_fps=%.1f cost_ms=%.2f floor_ms=%.2f" % [
		on_ms, 1000.0 / on_ms, off_ms, 1000.0 / off_ms, cost, FLOOR_MS,
	])
	_check(on_ms < FLOOR_MS, "the frame with the toys is inside the 45 fps floor (%.2f < %.2f ms)" % [on_ms, FLOOR_MS])
	_check(cost < 1.5, "the toys cost less than 1.5 ms a frame (%.2f ms)" % cost)


func _sample() -> float:
	for i in 10:
		await process_frame
	var start := Time.get_ticks_usec()
	for i in SAMPLES:
		await process_frame
	return float(Time.get_ticks_usec() - start) / 1000.0 / float(SAMPLES)
