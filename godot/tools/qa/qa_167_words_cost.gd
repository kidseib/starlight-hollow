extends "res://tools/qa/qa_base.gd"

## What the Words glade dress costs, measured on the frame a child plays: a window,
## the default 4 m chase camera, standing where she arrives and looking down the
## zone. 120 frames with the dress shown, then 120 with it hidden, up to three
## pairs, so the difference is the cost of the added ground alone.
##
## A pair is thrown away when its control sample is spiked: a load hitch inside the
## hidden sample inflates its time and makes the "cost" a large negative number.
## The 166 run shipped one such sample (control 61.69 ms, cost -40.58 ms) and the
## check below still passed it. That is fixed here: a control over CONTROL_LIMIT_MS
## or more than 1.5x the shown sample is discarded, and the probe fails if no clean
## pair survives.
##
## The floor is the 45 fps budget: 22.22 ms a frame.
##
## Run windowed: this needs a real frame.

const SAMPLES := 120
const FLOOR_MS := 1000.0 / 45.0
const CONTROL_LIMIT_MS := 45.0
const PAIRS := 3


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the cost probe needs a window")
		return
	if not await _go("words", true):
		_check(false, "the probe reaches the Words glade")
		return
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
		"yes" if is_instance_valid(island.words_dress) else "no",
	])
	var kept: Array = []
	var thrown := 0
	for pair_index in PAIRS:
		island.set_words_dress_visible(true)
		var shown: float = await _sample()
		island.set_words_dress_visible(false)
		var hidden: float = await _sample()
		island.set_words_dress_visible(true)
		var spiked := hidden > CONTROL_LIMIT_MS or (shown > 0.0 and hidden > shown * 1.5)
		print("LOOK_COST pair=%d shown_ms=%.2f hidden_ms=%.2f %s" % [
			pair_index + 1, shown, hidden, "discarded" if spiked else "kept",
		])
		if spiked:
			thrown += 1
			continue
		kept.append([shown, hidden])
	_check(not kept.is_empty(), "at least one clean control sample survives (%d of %d thrown away)" % [thrown, PAIRS])
	if kept.is_empty():
		return
	var total_shown := 0.0
	var total_hidden := 0.0
	for pair: Array in kept:
		total_shown += float(pair[0])
		total_hidden += float(pair[1])
	var on_ms := total_shown / float(kept.size())
	var off_ms := total_hidden / float(kept.size())
	var cost := on_ms - off_ms
	print("LOOK_COST pairs_kept=%d pairs_thrown=%d on_ms=%.2f on_fps=%.1f off_ms=%.2f off_fps=%.1f cost_ms=%.2f floor_ms=%.2f" % [
		kept.size(), thrown, on_ms, 1000.0 / on_ms, off_ms, 1000.0 / off_ms, cost, FLOOR_MS,
	])
	_check(on_ms < FLOOR_MS, "the glade frame with the dress is inside the 45 fps floor (%.2f < %.2f ms)" % [on_ms, FLOOR_MS])
	_check(cost < 1.5, "the dress costs less than 1.5 ms a frame (%.2f ms)" % cost)


func _sample() -> float:
	for i in 10:
		await process_frame
	var start := Time.get_ticks_usec()
	for i in SAMPLES:
		await process_frame
	return float(Time.get_ticks_usec() - start) / 1000.0 / float(SAMPLES)
