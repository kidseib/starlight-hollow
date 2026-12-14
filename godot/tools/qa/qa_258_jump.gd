extends SceneTree

## 258: what the jump's air time really is.
##
## `movement_feel_smoke.gd` reads the air time with `Time.get_ticks_msec()` while
## it awaits physics frames, so the number it prints is a *wall clock* reading of
## a *physics* event. This probe measures the same jump twice over: in physics
## frames (which is what the game owns) and in wall clock (which is what the
## harness prints), so the two can be compared on the same run. It also measures
## whether the physics clock and the wall clock run at the same rate in this
## process at all.
##
##   "$GODOT" --headless --path godot --audio-driver Dummy \
##       --script res://tools/qa/qa_258_jump.gd

const GAME := preload("res://world/meadow.tscn")
const JUMPS := 10

var game
var explorer: Explorer


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	print("JUMP258 env display=%s window=%s screen=%s scale=%.2f viewport=%s physics_ticks=%d time_scale=%.3f max_fps=%d" % [
		DisplayServer.get_name(),
		str(DisplayServer.window_get_size()),
		str(DisplayServer.screen_get_size()),
		DisplayServer.screen_get_scale(),
		str(root.get_visible_rect().size),
		Engine.physics_ticks_per_second,
		Engine.time_scale,
		Engine.max_fps,
	])
	game = GAME.instantiate()
	game.save_base = "user://jump258-%d" % Time.get_ticks_usec()
	root.add_child(game)
	await _frames(5)
	game._begin_play()
	await _frames(50)
	if game.explorer.third_person:
		game.explorer.toggle_view()
		await _frames(3)
	explorer = game.explorer
	_stand()
	await _frames(30)
	print("JUMP258 floor=%s" % explorer.is_on_floor())

	# Is the physics clock the wall clock? Six hundred awaited physics frames,
	# counted by the engine as well as by this loop.
	var f0 := Engine.get_physics_frames()
	var t0 := Time.get_ticks_usec()
	for i in 600:
		await physics_frame
	var steps := Engine.get_physics_frames() - f0
	var clock_ms := (Time.get_ticks_usec() - t0) / 1000.0
	print("JUMP258 clock awaited=600 engine_steps=%d wall_ms=%.1f wall_per_frame=%.3f sim_ms=%.1f" % [
		steps, clock_ms, clock_ms / 600.0, steps * 1000.0 / Engine.physics_ticks_per_second])

	for n in JUMPS:
		_stand()
		await _frames(30)
		await _jump(n + 1)

	print("JUMP258 done")
	game.queue_free()
	await process_frame
	quit(0)


## The same stand `movement_feel_smoke.gd` uses before its normal jump.
func _stand() -> void:
	explorer.position = game.spawn.origin + Vector3.UP * 0.08
	explorer.rotation.y = 0.0
	explorer.velocity = Vector3.ZERO


## The same measurement as `_measure_jump(false)` in the suite entry, with the
## frame count and the wall time both kept.
func _jump(n: int) -> void:
	var start_y := explorer.position.y
	var peak := start_y
	Input.action_press("jump")
	explorer.pending_jump = true
	explorer.jump_hold = true
	var started := Time.get_ticks_msec()
	var frames := 0
	var landed := false
	var worst_gap := 0
	var last := Time.get_ticks_usec()
	for i in 150:
		await physics_frame
		var now := Time.get_ticks_usec()
		worst_gap = maxi(worst_gap, now - last)
		last = now
		frames = i + 1
		peak = maxf(peak, explorer.position.y)
		if i == 32:
			Input.action_release("jump")
			explorer.jump_hold = false
		if i > 20 and explorer.is_on_floor():
			landed = true
			break
	Input.action_release("jump")
	explorer.jump_hold = false
	var ms := Time.get_ticks_msec() - started
	print("JUMP258 jump=%d frames=%d sim_s=%.3f wall_ms=%d wall_per_frame=%.2f worst_gap_ms=%.1f apex=%.2f landed=%s" % [
		n, frames, frames / float(Engine.physics_ticks_per_second), ms,
		float(ms) / maxf(float(frames), 1.0), worst_gap / 1000.0, peak - start_y, str(landed)])


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
