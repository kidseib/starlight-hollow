extends SceneTree

## Piece 629: run and jump feel numbers, measured from the real Explorer.
##
##   godot --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_629_movement.gd
##
## Boots the real Meadow, puts the child on a flat test platform high above the
## hub and drives the real Explorer with the same input actions the player uses
## (forward, back, jump) and the same look call the mouse and pad use (`_look`).
## Physics runs at 60 Hz, so one frame is 16.67 ms. Every number is printed as
## one `M629 ...` line in metres, seconds or degrees:
##   START   top speed, time and distance to 50 / 90 / 99% of it, sideways drift
##   STOP    time and distance to rest from top speed
##   BACK    from rest, time to 90% top speed going the other way
##   JUMP    hold-time sweep: jump held for H ms after launch, then released;
##           rise, hang (within 0.10 m of apex), fall, air time, peak height
##   EDGE    run off a 2 m platform: jump pressed N ms after the last grounded
##           tick; also what speed is kept running off with forward held
##   BUFFER  dropped 1.2 m: jump pressed N ms before the landing tick
##   CAM     third person and first person, straight run, a sustained 2.0 rad/s
##           turn (pad full stick is 2.1) and a 0.6 rad flick: heading of the
##           travel direction (velocity), the body (rotation.y), the camera's
##           forward axis (-Z), camera orbit lag round the head, and how far the
##           child's head sits off the camera's forward axis
## Evidence probe only; not in the suite.

const GAME := preload("res://world/meadow.tscn")
const DT := 1.0 / 60.0
const TURN_RATE := 2.0  # rad/s

var game
var explorer
var plat: StaticBody3D
var top_y := 0.0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = "user://qa-629-move-%d" % Time.get_ticks_usec()
	root.add_child(game)
	await _frames(5)
	game._begin_play()
	await _frames(50)
	explorer = game.explorer
	print("M629 INFO physics_hz=%d third_person=%s walk_speed=%.2f accel=%.1f friction=%.1f gravity=%.2f jump_speed=%.2f jump_cut=%.2f apex_gravity=%.2f apex_window=%.2f coyote=%.3f buffer=%.3f air_accel=%.1f" % [
		Engine.physics_ticks_per_second, str(explorer.third_person), explorer.WALK_SPEED, explorer.GROUND_ACCEL,
		explorer.GROUND_FRICTION, explorer.GRAVITY, explorer.JUMP_SPEED, explorer.JUMP_CUT, explorer.APEX_GRAVITY,
		explorer.APEX_WINDOW, explorer.COYOTE_TIME, explorer.JUMP_BUFFER_TIME, explorer.AIR_ACCEL])
	plat = _box(game.spawn.origin + Vector3(0, 40, 0), Vector3(80, 0.4, 80))
	await _frames(4)
	top_y = plat.global_position.y + 0.2
	await _speed_tests()
	await _stop_sweep()
	await _jump_sweep()
	await _edge_tests()
	await _buffer_tests()
	await _camera_tests()
	print("M629 DONE")
	game.queue_free()
	await process_frame
	quit(0)


func _box(at: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	game.add_child(body)
	body.global_position = at
	return body


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _release_all() -> void:
	Input.action_release("forward")
	Input.action_release("back")
	Input.action_release("jump")
	explorer.jump_hold = false


## Put the child on the main platform, facing -Z, motionless on the floor.
func _reset(z := 28.0) -> void:
	_release_all()
	explorer.global_position = Vector3(plat.global_position.x, top_y + 0.06, plat.global_position.z + z)
	explorer.velocity = Vector3.ZERO
	explorer.rotation.y = 0.0
	explorer.look_pitch = 0.0
	explorer.pending_jump = false
	explorer.gliding = false
	explorer.glide_time = 0.0
	explorer.jump_buffer = 0.0
	explorer.coyote = 0.0
	explorer.spring_air = false
	explorer.grab_grace = 0.0
	explorer.landing_dip = 0.0
	explorer.land_timer = 0.0
	explorer.camera_lead_yaw = 0.0
	await _frames(30)


func _hspeed() -> float:
	return Vector2(explorer.velocity.x, explorer.velocity.z).length()


func _flat_dist(from: Vector3) -> float:
	return Vector2(explorer.global_position.x - from.x, explorer.global_position.z - from.z).length()


func _speed_tests() -> void:
	# --- START
	await _reset()
	var start_pos: Vector3 = explorer.global_position
	Input.action_press("forward")
	var top := 0.0
	var t50 := -1.0
	var t90 := -1.0
	var t99 := -1.0
	var d50 := 0.0
	var d90 := 0.0
	var d99 := 0.0
	var drift := 0.0
	for i in 60:
		await physics_frame
		var s := _hspeed()
		top = maxf(top, s)
		var t := (i + 1) * DT
		if t50 < 0.0 and s >= 0.5 * explorer.WALK_SPEED:
			t50 = t
			d50 = _flat_dist(start_pos)
		if t90 < 0.0 and s >= 0.9 * explorer.WALK_SPEED:
			t90 = t
			d90 = _flat_dist(start_pos)
		if t99 < 0.0 and s >= 0.99 * explorer.WALK_SPEED:
			t99 = t
			d99 = _flat_dist(start_pos)
		drift = maxf(drift, absf(explorer.global_position.x - start_pos.x))
	print("M629 START top_speed_ms=%.2f t50_ms=%.0f t90_ms=%.0f t99_ms=%.0f dist50_m=%.3f dist90_m=%.3f dist99_m=%.3f drift_m=%.4f" % [
		top, t50 * 1000.0, t90 * 1000.0, t99 * 1000.0, d50, d90, d99, drift])
	# --- STOP (from full speed on the same run)
	var stop_from: Vector3 = explorer.global_position
	Input.action_release("forward")
	var ts05 := -1.0
	var ts0 := -1.0
	for i in 40:
		await physics_frame
		var s := _hspeed()
		var t := (i + 1) * DT
		if ts05 < 0.0 and s <= 0.05 * explorer.WALK_SPEED:
			ts05 = t
		if ts0 < 0.0 and s <= 0.0005:
			ts0 = t
			break
	var d_stop := _flat_dist(stop_from)
	print("M629 STOP to5pct_ms=%.0f to_zero_ms=%.0f slide_m=%.3f" % [ts05 * 1000.0, ts0 * 1000.0, d_stop])
	# --- BACK: from rest, hold back
	await _reset()
	Input.action_press("back")
	var tr90 := -1.0
	for i in 30:
		await physics_frame
		if _hspeed() >= 0.9 * explorer.WALK_SPEED:
			tr90 = (i + 1) * DT
			break
	_release_all()
	print("M629 BACK t90_ms=%.0f" % [tr90 * 1000.0])
	await _frames(20)
	# --- KERB: a 0.20 m step down at speed: what happens at the lip with forward held
	await _reset()
	Input.action_press("forward")
	await _frames(40)
	var run_speed := _hspeed()
	_release_all()
	print("M629 RUN steady_speed_ms=%.2f" % run_speed)
	await _frames(20)


## 630: stop from 25, 50, 75 and 100 percent of top speed. She runs from rest,
## forward is released on the tick the speed reaches the band, then the time
## and flat distance to rest are measured from that tick.
func _stop_sweep() -> void:
	for pct in [25, 50, 75, 100]:
		await _reset()
		var target: float = explorer.WALK_SPEED * pct / 100.0
		Input.action_press("forward")
		var speed_at_release := 0.0
		var reached := false
		for i in 120:
			await physics_frame
			var s := _hspeed()
			if s >= target - 0.02:
				speed_at_release = s
				reached = true
				break
		var from: Vector3 = explorer.global_position
		Input.action_release("forward")
		var t05 := -1.0
		var t0 := -1.0
		for i in 120:
			await physics_frame
			var s := _hspeed()
			var t := (i + 1) * DT
			if t05 < 0.0 and s <= 0.05 * explorer.WALK_SPEED:
				t05 = t
			if s <= 0.0005:
				t0 = t
				break
		var d := _flat_dist(from)
		print("M630 STOP pct=%d speed_ms=%.2f reached=%s to5pct_ms=%.0f to_zero_ms=%.0f slide_m=%.3f" % [
			pct, speed_at_release, str(reached), t05 * 1000.0, t0 * 1000.0, d])
		_release_all()
		await _frames(10)


## Jump held for `hold_frames` physics frames after launch, then released.
func _jump_once(hold_frames: int) -> Dictionary:
	var start_y: float = explorer.global_position.y
	var launch_vy := 0.0
	var launch_frame := -1
	var apex_frame := -1
	var peak := start_y
	var land_frame := -1
	var land_vy := 0.0
	var ys: Array = []
	Input.action_press("jump")
	explorer.pending_jump = true
	for i in 240:
		await physics_frame
		if launch_frame < 0 and explorer.velocity.y > 3.0:
			launch_frame = i
			launch_vy = explorer.velocity.y
		if hold_frames >= 0 and launch_frame >= 0 and i == launch_frame + hold_frames:
			Input.action_release("jump")
		if launch_frame >= 0:
			var y: float = explorer.global_position.y
			ys.append(y)
			if y > peak:
				peak = y
				apex_frame = i
		if launch_frame >= 0 and i > launch_frame + 3 and explorer.is_on_floor():
			land_frame = i
			land_vy = explorer.velocity.y
			break
	Input.action_release("jump")
	var hang := 0
	for y in ys:
		if peak - float(y) <= 0.10:
			hang += 1
	return {"air": (land_frame - launch_frame) * DT, "rise": (apex_frame - launch_frame) * DT,
		"fall": (land_frame - apex_frame) * DT, "hang": hang * DT, "peak": peak - start_y,
		"launch": launch_vy, "land": land_vy}


func _jump_sweep() -> void:
	# Hold the button H ms after launch, then let go. H = -1 is held for the
	# whole flight (the sail opens when falling).
	for h in [17, 50, 100, 150, 200, 250, 300, 400, 500, 700, -1]:
		await _reset()
		var frames := int(round(float(h) / 1000.0 / DT)) if h > 0 else -1
		var r: Dictionary = await _jump_once(frames)
		print("M629 JUMP hold_ms=%d air_ms=%.0f rise_ms=%.0f hang_ms=%.0f fall_ms=%.0f peak_m=%.3f launch_ms=%.2f" % [
			h, float(r.air) * 1000.0, float(r.rise) * 1000.0, float(r.hang) * 1000.0, float(r.fall) * 1000.0, r.peak, r.launch])
		await _frames(10)
	_release_all()
	await _frames(10)


func _edge_tests() -> void:
	# A narrow platform: 2 m wide, 6 m long. Start near its +Z end and run
	# forward (-Z) off the far edge. Frame numbers count physics frames from the
	# run start; `last_grounded` is the last frame at which the child was on the
	# floor. Jump is pressed at frame last_grounded + n.
	# 10 m above the main test platform, so the run-off ends in open air.
	var edge := _box(game.spawn.origin + Vector3(0, 50, 0), Vector3(2.0, 0.4, 6.0))
	await _frames(4)
	var edge_top: float = edge.global_position.y + 0.2
	var best := -1
	for n in range(1, 19):
		_release_all()
		explorer.global_position = Vector3(edge.global_position.x, edge_top + 0.06, edge.global_position.z + 2.4)
		explorer.velocity = Vector3.ZERO
		explorer.rotation.y = 0.0
		explorer.look_pitch = 0.0
		explorer.pending_jump = false
		explorer.jump_buffer = 0.0
		explorer.coyote = 0.0
		explorer.gliding = false
		explorer.glide_time = 0.0
		await _frames(24)
		Input.action_press("forward")
		var grounded_at: Array = []
		var pressed_at := -1
		var jumped := false
		var vy := 0.0
		var edge_speed := 0.0
		var last_g := -1
		var edge_at := Vector3.ZERO
		var gap := 0.0
		for i in 120:
			await physics_frame
			var g: bool = explorer.is_on_floor()
			if g:
				grounded_at.append(i)
				last_g = i
			if pressed_at < 0 and grounded_at.size() > 0 and i == int(grounded_at[grounded_at.size() - 1]) + n and not g:
				edge_speed = _hspeed()
				edge_at = explorer.global_position
				Input.action_press("jump")
				explorer.pending_jump = true
				pressed_at = i
			if pressed_at >= 0 and i == pressed_at + 1:
				Input.action_release("jump")
			if pressed_at >= 0:
				vy = maxf(vy, explorer.velocity.y)
				if i <= pressed_at + 3 and explorer.velocity.y > 4.0:
					jumped = true
				if i == pressed_at + 2:
					gap = Vector2(explorer.global_position.x - edge_at.x, explorer.global_position.z - edge_at.z).length()
					break
		if jumped:
			best = maxi(best, n - 1)
		print("M629 EDGE air_ms=%d jumped=%s vy=%.2f edge_speed_ms=%.2f edge_gap_m=%.3f" % [
			(n - 1) * int(round(DT * 1000.0)), str(jumped), vy, edge_speed, gap])
		_release_all()
		await _frames(10)
	print("M629 COYOTE max_air_frames=%d window_ms=%.0f" % [best, float(best + 1) * DT * 1000.0])
	edge.queue_free()
	await _frames(10)


func _buffer_tests() -> void:
	# Drop from 1.2 m above the floor and find the landing frame L (the first
	# frame the probe sees is_on_floor() again after the drop).
	var base: int = await _drop_frames(-1)
	print("M629 BUFFER drop_height_m=1.200 fall_frames=%d fall_ms=%.0f" % [base, float(base) * DT * 1000.0])
	var best := 0
	for k in range(1, 21):
		var got: bool = await _drop_frames(k)
		if got:
			best = maxi(best, k)
		print("M629 BUFFER press_before_ms=%.0f jumped_on_land=%s" % [float(k) * DT * 1000.0, str(got)])
		await _frames(12)
	print("M629 BUFFER max_early_ms=%.0f" % [float(best) * DT * 1000.0])


## Drop the child from 1.2 m. If press_k > 0 the jump button is pressed k frames
## before the landing frame L. Returns true when a jump fires at the landing.
func _drop_frames(press_k: int) -> Variant:
	await _reset()
	explorer.global_position += Vector3(0, 1.2, 0)
	explorer.velocity = Vector3.ZERO
	explorer.pending_jump = false
	explorer.coyote = 0.0
	explorer.gliding = false
	explorer.glide_time = 0.0
	var air: Array = []
	var landed_at := -1
	for i in 80:
		await physics_frame
		if explorer.is_on_floor():
			landed_at = i
			break
		air.append(i)
	if press_k < 0:
		# clean drop: count frames from the first air frame to the landing frame
		return landed_at
	# Redo the drop, pressing k frames before the landing frame.
	await _reset()
	explorer.global_position += Vector3(0, 1.2, 0)
	explorer.velocity = Vector3.ZERO
	explorer.pending_jump = false
	explorer.coyote = 0.0
	explorer.gliding = false
	explorer.glide_time = 0.0
	var got := false
	var vy := 0.0
	for i in 80:
		await physics_frame
		# The teleport leaves is_on_floor() stale-true for one tick, which arms
		# coyote; zero it each air frame so the press can only arrive through
		# the jump buffer, not through a coyote credit the drop never earned.
		if i < landed_at - press_k:
			explorer.coyote = 0.0
		if i == landed_at - press_k:
			Input.action_press("jump")
			explorer.pending_jump = true
		if i == landed_at - press_k + 5:
			Input.action_release("jump")
		if i > landed_at - 1:
			vy = maxf(vy, explorer.velocity.y)
			if i <= landed_at + 3 and explorer.velocity.y > 3.0:
				got = true
			if i == landed_at + 4:
				break
	Input.action_release("jump")
	return got


func _yaw_of(dir: Vector3) -> float:
	return atan2(-dir.x, -dir.z)


## Angles (radians) for one physics frame:
##  vel_body   travel direction (velocity) minus the body heading
##  cam_body   camera forward axis minus the body heading
##  orbit_lag  camera position round the head minus where the body yaw wants it
##  off_centre camera forward axis minus the line from camera to the child's head
func _cam_angles() -> Dictionary:
	var v: Vector3 = explorer.velocity
	var vel := Vector3(v.x, 0.0, v.z)
	var cam: Camera3D = explorer.camera
	var fwd: Vector3 = -cam.global_basis.z
	fwd.y = 0.0
	var body_yaw: float = explorer.rotation.y
	var cam_yaw := _yaw_of(fwd)
	var vel_yaw := _yaw_of(vel) if vel.length() > 0.5 else body_yaw
	var head: Vector3 = explorer.global_position + Vector3(0, 1.45, 0)
	var to_head: Vector3 = head - cam.global_position
	to_head.y = 0.0
	var to_cam: Vector3 = cam.global_position - head
	to_cam.y = 0.0
	var want_orbit: Vector3 = Basis(Vector3.UP, body_yaw) * Vector3(explorer.CAM_SIDE, 0.0, explorer.CAM_DISTANCE)
	return {
		"vel_body": angle_difference(vel_yaw, body_yaw),
		"cam_body": angle_difference(cam_yaw, body_yaw),
		"orbit_lag": angle_difference(_yaw_of(to_cam), _yaw_of(want_orbit)),
		"off_centre": angle_difference(_yaw_of(to_head), cam_yaw) if to_head.length() > 0.5 else 0.0,
		"cam_yaw": cam_yaw,
	}


func _camera_tests() -> void:
	for person in ["third", "first"]:
		if (person == "first") == explorer.third_person:
			explorer.toggle_view()
			await _frames(3)
		# --- straight run
		await _reset()
		Input.action_press("forward")
		await _frames(40)
		var vals: Array = []
		for i in 30:
			await physics_frame
			vals.append(_cam_angles())
		_report_cam(person, "straight", 0.0, vals)
		# --- sustained turn at 2.0 rad/s while holding forward
		# `_look(amount)` turns the body by amount.x * sensitivity radians, and the
		# live comfort sensitivity is not 1.0 (measured: see INFO line), so the
		# amount is divided by it to get a real TURN_RATE rad/s.
		print("M629 CAM %s sensitivity=%.3f" % [person, explorer.sensitivity])
		var rad_per_frame: float = -TURN_RATE * DT / explorer.sensitivity
		var tvals: Array = []
		for i in 90:
			explorer._look(Vector2(rad_per_frame, 0.0))
			await physics_frame
			if i >= 10:
				tvals.append(_cam_angles())
		_report_cam(person, "turn", TURN_RATE, tvals)
		# after the turn: frames until travel direction is back on the heading
		_release_all()
		await _frames(25)
		# --- flick: 0.6 rad in one look event while holding forward, then hold
		await _reset()
		Input.action_press("forward")
		await _frames(40)
		var yaw_before: float = explorer.rotation.y
		explorer._look(Vector2(-0.6 / explorer.sensitivity, 0.0))  # 0.6 rad = 34 deg in one event
		print("M629 CAM %s flick turned_deg=%.2f" % [person, rad_to_deg(angle_difference(yaw_before, explorer.rotation.y))])
		var fvals: Array = []
		var settle_vel := -1
		var settle_all := -1
		for i in 60:
			await physics_frame
			var a := _cam_angles()
			fvals.append(a)
			if settle_vel < 0 and absf(a.vel_body) < deg_to_rad(1.0):
				settle_vel = i + 1
			if settle_all < 0 and absf(a.vel_body) < deg_to_rad(1.0) and absf(a.orbit_lag) < deg_to_rad(0.5):
				settle_all = i + 1
		_report_cam(person, "flick", 0.0, fvals)
		print("M629 CAM %s flick settle_vel_ms=%.0f settle_orbit_ms=%.0f" % [
			person, float(settle_vel) * DT * 1000.0, float(settle_all) * DT * 1000.0])
		_release_all()
		await _frames(25)
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(3)


func _report_cam(person: String, label: String, rate: float, vals: Array) -> void:
	var keys := ["vel_body", "cam_body", "orbit_lag", "off_centre"]
	var sum := {}
	var mx := {}
	var mx_signed := {}
	for k in keys:
		sum[k] = 0.0
		mx[k] = 0.0
		mx_signed[k] = 0.0
	for a in vals:
		for k in keys:
			var v: float = absf(a[k])
			sum[k] += v
			mx[k] = maxf(mx[k], v)
			if absf(a[k]) > absf(mx_signed[k]):
				mx_signed[k] = a[k]
	var n: float = maxf(1.0, float(vals.size()))
	print("M629 CAM %s %s rate_rad_s=%.2f vel_vs_heading_mean_deg=%.2f max_deg=%.2f cam_axis_vs_heading_mean_deg=%.2f max_deg=%.2f cam_orbit_lag_mean_deg=%.2f max_deg=%.2f child_off_centre_mean_deg=%.2f max_deg=%.2f" % [
		person, label, rate, rad_to_deg(sum.vel_body / n), rad_to_deg(mx.vel_body),
		rad_to_deg(sum.cam_body / n), rad_to_deg(mx.cam_body),
		rad_to_deg(sum.orbit_lag / n), rad_to_deg(mx.orbit_lag),
		rad_to_deg(sum.off_centre / n), rad_to_deg(mx.off_centre)])
