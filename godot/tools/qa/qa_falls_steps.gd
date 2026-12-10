extends "res://tools/qa/qa_base.gd"

## The new stone steps must be walkable. The child starts at the foot of the
## flight, walks forward with normal input and no jump, and must reach the mill
## door past the top step without stalling, catching on an edge or falling
## through.
##
## Run: qa.ps1 -Scenario tools/qa/qa_falls_steps.gd

const FOOT_Z := 27.6
const TOP_Z := 22.2
const DOOR_Z := 21.2


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	if not await _go("falls", true):
		_check(false, "the probe reaches the falls")
		return
	await _seconds(2.0)
	var ex = game.explorer
	var ground: float = game.island._ground_at(0.0, FOOT_Z)
	ex.global_position = Vector3(0.0, ground + 0.05, FOOT_Z)
	ex.velocity = Vector3.ZERO
	ex.rotation.y = 0.0
	ex.look_pitch = -0.10
	await _frames(20)
	_check(ex.is_on_floor(), "the child stands at the foot of the steps")
	var start_y: float = ex.global_position.y
	var start_z: float = ex.global_position.z
	print("STEPS start at=%s ground=%.2f" % [str(ex.global_position), ground])

	_key(KEY_W, true)
	var frames := 0
	var lowest := start_y
	var highest := start_y
	var stall_windows := 0
	var window_start: Vector3 = ex.global_position
	var window_time := 0.0
	var last := Time.get_ticks_usec()
	var reached := false
	while frames < 600:
		await physics_frame
		frames += 1
		var now := Time.get_ticks_usec()
		var delta := float(now - last) / 1000000.0
		last = now
		var here: Vector3 = ex.global_position
		lowest = minf(lowest, here.y)
		highest = maxf(highest, here.y)
		window_time += delta
		if window_time >= 1.0:
			var step := Vector2(here.x - window_start.x, here.z - window_start.z).length()
			if step < 1.2:
				stall_windows += 1
			window_start = here
			window_time = 0.0
		if here.z <= DOOR_Z:
			reached = true
			break
	_key(KEY_W, false)
	await _frames(10)
	var end: Vector3 = ex.global_position
	var door_ground: float = game.island._ground_at(0.0, DOOR_Z)
	print("STEPS end at=%s frames=%d reached=%s lowest=%.2f highest=%.2f stalls=%d door_ground=%.2f" % [
		str(end), frames, str(reached), lowest, highest, stall_windows, door_ground,
	])
	_check(reached, "the child walks past the top step to the mill door (z %.2f)" % end.z)
	_check(end.z < TOP_Z - 0.4, "the child ends past the top step (z %.2f < %.2f)" % [end.z, TOP_Z - 0.4])
	_check(end.y > start_y + 0.55, "the child climbs the flight (%.2f m up)" % (end.y - start_y))
	_check(absf(end.y - door_ground) < 1.4, "the child ends near the mill door height (%.2f vs %.2f)" % [end.y, door_ground])
	_check(stall_windows == 0, "the walk never stalls (%d slow seconds)" % stall_windows)
	_check(lowest > start_y - 0.35, "the child never falls through a step (lowest %.2f)" % lowest)
	_check(ex.is_on_floor(), "the child is on the floor at the door")
	_check(frames < 600, "the walk finishes inside the budget (%d frames)" % frames)
