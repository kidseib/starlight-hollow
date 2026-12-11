extends "res://tools/qa/qa_base.gd"

## Piece 189: the frame cost of the warm key and the cool fill, zone by zone.
##
## 300 frames at each zone's own hour and opening-lamp stand, the same frame the
## look probe judges, with vsync off. Two modes, chosen by STARLIGHT_QA_FILL:
## `off` hides the SkyFill light and drops the cool ambient, `on` leaves the tree
## as it is, so one run of each is a paired measurement under the same machine
## load. The zone, its mean frame, its worst frame and the count over 22.2 ms are
## printed per zone.

const FILL_ENV := "STARLIGHT_QA_FILL"
const FRAMES := 300
const FLOOR_MS := 1000.0 / 45.0

var mode := "on"


func _scenario() -> void:
	mode = OS.get_environment(FILL_ENV).to_lower()
	if mode != "off":
		mode = "on"
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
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
		_set_fill(mode == "on")
		await _seconds(0.8)
		await _frames(20)
		var frames: Array[float] = []
		var last := Time.get_ticks_usec()
		for i in FRAMES:
			await process_frame
			var now := Time.get_ticks_usec()
			frames.append(float(now - last) / 1000.0)
			last = now
		var total := 0.0
		var worst := 0.0
		var worst_at := 0
		var over := 0
		for i in frames.size():
			total += frames[i]
			if frames[i] > worst:
				worst = frames[i]
				worst_at = i
			if frames[i] > FLOOR_MS:
				over += 1
		var mean_ms := total / float(frames.size())
		print("L189_COST mode=%s zone=%s frames=%d mean=%.2f worst=%.1f at=%d over22=%d fps=%.1f" % [
			mode, zone, frames.size(), mean_ms, worst, worst_at, over, 1000.0 / mean_ms,
		])
		_check(mean_ms < 22.2, "%s mean frame under 22.2 ms (%.2f)" % [zone, mean_ms])
	_set_fill(true)
	print("L189_DONE mode=%s zones=%d" % [mode, game.catalog.star_order.size()])


## The zone's own hour is the authored look; the ranking probe uses the same rule.
func _time_of_day(zone: String) -> void:
	var hour = game.catalog.zones[zone].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(0.2)


func _set_fill(on: bool) -> void:
	var fill := game.get_node_or_null("SkyFill") as DirectionalLight3D
	if fill == null:
		return
	fill.visible = on
	var air: Environment = game.get_node("Air").environment
	var hour = game.island.hour
	if hour == null:
		return
	# Re-applying the hour is the honest toggle: it is the only writer of both
	# the ambient colour and the fill energy, and it is cheap.
	hour.apply_hour(hour.current_hour(), false)
	if not on:
		fill.light_energy = 0.0
		var spec: Dictionary = game.catalog.hours[hour.current_hour()]
		air.ambient_light_color = AdventureContent.color(int(spec.get("ambient", 0xd8e6ff)))
