extends "res://tools/qa/qa_first_fifteen.gd"

## Full Alpha 11.0 opening capture. Plays the cold-open beat without skipping
## it, records the snore/line/leaf frames, then reuses the measured 19-check
## route from the first control to the open Grove arch.


func _scenario() -> void:
	await _capture("full-opening-start")
	var guard := 0
	while not game.cold_open.fired and guard < 1200:
		await _frames(1)
		guard += 1
	_check(game.cold_open.fired, "The cold-open beat fires after Play, before control")
	while not game.cold_open.cues_seen.has("snore") and guard < 1800:
		await _frames(1)
		guard += 1
	_check(game.cold_open.cues_seen.has("snore"), "The Star Tree snores in the cold open")
	await _capture("full-cold-open-snore")
	while game.cold_open.line_ids.is_empty() and guard < 1800:
		await _frames(1)
		guard += 1
	_check(not game.cold_open.line_ids.is_empty(), "Honey speaks in the cold open")
	await _capture("full-cold-open-line")
	while not game.cold_open.cues_seen.has("leaf") and guard < 1800:
		await _frames(1)
		guard += 1
	_check(game.cold_open.cues_seen.has("leaf"), "A leaf falls in the cold open")
	await _capture("full-cold-open-leaf")
	while game.cold_open.line_ids.size() < 2 and guard < 2400:
		await _frames(1)
		guard += 1
	await _capture("full-cold-open-sunbeams")
	while is_instance_valid(game.cinematic) and game.cinematic.playing and guard < 2400:
		await _frames(1)
		guard += 1
	_check(not is_instance_valid(game.cinematic) or not game.cinematic.playing, "The cold open hands over the first control")
	_check(game.cold_open.line_ids == ["opening-cold-open-ahem", "opening-cold-open-sunbeams"], "Both cold-open lines played")
	_check(explorer.active, "The explorer takes control after the cold open")
	await _route_from_control()
