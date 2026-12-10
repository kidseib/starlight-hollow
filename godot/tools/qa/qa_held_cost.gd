extends "res://tools/qa/qa_base.gd"

## What the held tools cost in third person, in the meadow and at the falls:
## frame time with the prop shown and with it hidden, 120 frames each.

const SAMPLES := 120


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	var ex = game.explorer
	for i in 120:
		if ex.is_on_floor():
			break
		await physics_frame
	await _frames(10)
	await _measure("meadow", ex)
	if not await _go("falls", true):
		_check(false, "the probe reaches the falls")
		return
	await _seconds(1.6)
	await _measure("falls", ex)
	_check(true, "both stands measured")


func _measure(zone: String, ex) -> void:
	var prop: Node3D = ex.held_blaster
	if prop == null:
		_check(false, "%s: the child carries a prop" % zone)
		return
	var shown: Array[float] = []
	var hidden: Array[float] = []
	for pass_index in 2:
		prop.visible = true
		shown.append(await _sample())
		prop.visible = false
		hidden.append(await _sample())
	prop.visible = true
	var on_ms := (shown[0] + shown[1]) * 0.5
	var off_ms := (hidden[0] + hidden[1]) * 0.5
	print("HELD_COST zone=%s on_ms=%.2f on_fps=%.1f off_ms=%.2f off_fps=%.1f fps_gain_if_hidden=%.1f" % [
		zone, on_ms, 1000.0 / on_ms, off_ms, 1000.0 / off_ms, (1000.0 / off_ms) - (1000.0 / on_ms),
	])


func _sample() -> float:
	for i in 10:
		await process_frame
	var start := Time.get_ticks_usec()
	for i in SAMPLES:
		await process_frame
	return float(Time.get_ticks_usec() - start) / 1000.0 / float(SAMPLES)
