extends SceneTree

## Numeric feel gate for 11.18. These are gameplay targets, not visual
## preferences: a run reaches speed in under a third of a second, a jump has a
## readable apex and a normal arc under 1.5 s, coyote and buffer both accept a
## jump, and a held glide buys at least a third more ground than the same jump.

const GAME := preload("res://world/meadow.tscn")

var game
var explorer: Explorer
var errors := 0
var base := "user://movement-feel-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	await _frames(5)
	game._begin_play()
	await _frames(50)
	# The camera lead is a first-person number.
	if game.explorer.active and game.explorer.third_person:
		game.explorer.toggle_view()
		await _frames(3)
	explorer = game.explorer
	explorer.position = game.spawn.origin + Vector3.UP * 0.08
	explorer.rotation.y = 0.0
	explorer.velocity = Vector3.ZERO
	await _frames(30)
	_check(explorer.is_on_floor(), "The feel harness starts on the floor")

	# Top speed and acceleration. Target: 6.8 m/s in 0.12 s; accept 0.30 s.
	Input.action_press("forward")
	var fastest := 0.0
	var reach_frame := -1
	for i in 36:
		await physics_frame
		var speed := Vector2(explorer.velocity.x, explorer.velocity.z).length()
		fastest = maxf(fastest, speed)
		if reach_frame < 0 and speed >= Explorer.WALK_SPEED * 0.95:
			reach_frame = i + 1
	Input.action_release("forward")
	_check(fastest >= Explorer.WALK_SPEED - 0.05, "Run reaches its 6.8 m/s top-speed band (%.2f m/s)" % fastest)
	_check(reach_frame > 0 and reach_frame <= 9, "Run reaches 95%% top speed in <=0.15 s (frame %d)" % reach_frame)
	await _frames(20)

	# Camera lead: a flick overshoots and settles instead of snapping or lagging.
	explorer._look(Vector2(22.0, 0.0))
	_check(absf(explorer.camera.rotation.y) > 0.05, "Camera leads a quick turn (%.3f rad)" % explorer.camera.rotation.y)
	await _frames(40)
	_check(absf(explorer.camera.rotation.y) < 0.006, "Camera settles after the lead (%.4f rad)" % explorer.camera.rotation.y)

	# Normal jump: target 1.7-1.9 m apex, 1.0-1.2 s air time.
	var normal_height := await _measure_jump(false)
	_check(normal_height >= 1.65 and normal_height <= 1.85, "Jump apex is 1.65-1.85 m (%.2f m)" % normal_height)

	# Coyote: walk off a real raised platform and jump after leaving the floor.
	var platform := _platform(explorer.global_position + Vector3(0, 3.2, 0))
	explorer.global_position = platform.global_position + Vector3(0, 1.0, 0)
	explorer.velocity = Vector3.ZERO
	await _frames(25)
	var on_platform := explorer.is_on_floor()
	_check(on_platform, "Coyote test starts on a real platform")
	Input.action_press("forward")
	var left_floor := false
	for i in 70:
		await physics_frame
		if not explorer.is_on_floor():
			left_floor = true
			break
	Input.action_release("forward")
	_check(left_floor, "The coyote test walks off the platform")
	explorer.pending_jump = true
	await _frames(3)
	_check(explorer.velocity.y > Explorer.JUMP_SPEED * 0.5, "Jump accepted inside the %.2f s coyote window (%.2f m/s)" % [Explorer.COYOTE_TIME, explorer.velocity.y])
	await _frames(20)
	platform.queue_free()
	await _frames(60)

	# Buffered jump: the buffer itself accepts on the next grounded frame.
	explorer.position = game.spawn.origin + Vector3.UP * 0.08
	explorer.velocity = Vector3.ZERO
	await _frames(25)
	explorer.pending_jump = true
	await physics_frame
	_check(explorer.velocity.y > 2.5, "Buffered jump accepted without a fresh press")
	await _frames(80)

	# Glide: same launch and forward input, held jump, compare fixed launches.
	explorer.position = game.spawn.origin + Vector3.UP * 0.08
	explorer.velocity = Vector3.ZERO
	await _frames(20)
	var normal := await _measure_distance(false)
	explorer.position = game.spawn.origin + Vector3.UP * 0.08
	explorer.velocity = Vector3.ZERO
	await _frames(20)
	var glide := await _measure_distance(true)
	_check(glide > normal * 1.8, "Glide buys at least 80%% more ground (%.2f vs %.2f m)" % [glide, normal])
	_check(glide > 12.0, "Glide from a fixed launch travels past 12 m (%.2f m)" % glide)

	game.queue_free()
	await process_frame
	print("Movement feel smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


## 258: the air time is a *physics* number, so it is counted in physics frames.
## It used to be read with `Time.get_ticks_msec()` across `await physics_frame`,
## which measures the wall clock the machine happened to keep, not the jump: the
## suite run of 257 read 0.89 s where every other run read 1.02-1.03 s. The same
## jump, run with `--fixed-fps 60`, reads 63-104 ms of wall clock for those 62
## frames, so the wall reading is not a reading of the game at all. The band and
## the expected numbers are unchanged; only the clock changed.
func _measure_jump(glide: bool) -> float:
	var start_y := explorer.position.y
	var peak := start_y
	Input.action_press("jump")
	explorer.pending_jump = true
	explorer.jump_hold = true
	var frames := 0
	var landed := false
	for i in 150:
		await physics_frame
		frames = i + 1
		peak = maxf(peak, explorer.position.y)
		if i == 32 and not glide:
			Input.action_release("jump")
			explorer.jump_hold = false
		if i > 20 and explorer.is_on_floor():
			landed = true
			break
	Input.action_release("jump")
	explorer.jump_hold = false
	var seconds := frames / float(Engine.physics_ticks_per_second)
	_check(landed, "Jump returns to the floor (%.2f s, %d frames)" % [seconds, frames])
	_check(seconds >= 0.90 and seconds <= 1.15, "Jump air time is 0.90-1.15 s (%.2f s, %d frames)" % [seconds, frames])
	return peak - start_y


func _measure_distance(glide: bool) -> float:
	Input.action_press("forward")
	await _frames(22)
	var start := explorer.global_position
	Input.action_press("jump")
	explorer.pending_jump = true
	explorer.jump_hold = true
	var landed := false
	for i in 240:
		await physics_frame
		if i == 32 and not glide:
			Input.action_release("jump")
			explorer.jump_hold = false
		if i > 25 and explorer.is_on_floor():
			landed = true
			break
	Input.action_release("jump")
	Input.action_release("forward")
	explorer.jump_hold = false
	_check(landed, "Fixed launch lands (%s)" % ("glide" if glide else "normal"))
	return Vector2(explorer.global_position.x - start.x, explorer.global_position.z - start.z).length()


func _platform(at: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(7.0, 0.35, 7.0)
	shape.shape = box
	body.add_child(shape)
	game.add_child(body)
	body.global_position = at
	return body


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error(message)
