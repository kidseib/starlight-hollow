extends "res://tools/qa/qa_base.gd"

## Piece 688 / 690a: the Grove push-roll stand, driven through the real movement
## inputs (W key, the touch thumb pad, and the forward action for the pad's
## shared move vector). No roll function is called: the child walks into the
## stone.
##
## The probe touches no new class or constant by name (the stand is read from
## the "roll_stands" group), so on a tree without the piece it fails at the
## first stand check for the right reason.
##
## 690a measurement rules:
## - The back-face gap is sampled on physics steps (simulation), not on
##   rendered frames, so the host's frame presentation cannot move it.
## - The tick cost is measured by calling the stand's own tick at the fixed
##   1/60 s physics delta in real time (no frame waits), 3 batches of 20000
##   calls (690d, was 1000); the best batch mean is the cost without an OS
##   preemption inside one average. The inside tick is 1-3 us, so the two
##   means are close by nature: the check can only show that the tick work sits
##   inside 25 m, and the batch means and spread are printed for the record.
## - The seat frame window disables vsync (as the engine's own warm-up does),
##   brings the probe's own window to the front and keeps it on top while it
##   samples (a window behind another window is throttled by the desktop
##   compositor: that was the 44 fps in gates 1-3; 690c), and holds the hard
##   plan bar p95 <= 22.2 ms and 0 frames over 22.2 ms. The window waits for
##   the game's warm-up to finish and settles before sampling.
##
## Env:
##   STARLIGHT_QA_ROLL_STILLS=1  stills at STARLIGHT_QA_HOUR into the out dir
##   STARLIGHT_QA_HOUR           green-noon (default) | dusk
## Prints measured lines with the tag ROLL688 / COST688.

const FLAG := "roll-grove"
const BALL_GAP := 0.88
const GAP_SLACK := 0.06
## 695b: the hold ring and touch radius are read from the stand in _scenario
## (hold = BALL_R + CHILD_R + PUSH_EXTRA + HOLD_EXTRA, touch = hold + TOUCH_BAND;
## 1.20 / 1.26 m now, 1.00 / 1.06 m until 695b). The push anchors (start spots
## hold + 0.15) and gap windows move with the hold ring; the tolerances stay the
## same: push gap max hold + 0.05, side contact closest hold + 0.02, lower
## BALL_GAP - GAP_SLACK.
var hold_gap := 1.20
var touch_gap := 1.26
const GATE_SINK := 1.80
const GATE_SLAB_HALF := 0.875
## The trail elbow (18, 12) carries the trail arch and its sign, which hides the
## stand from there (live-look still 01). A child walking in from the trail
## reaches this spot (4 m on from the arch toward the stand) with the whole
## stand in view: head ball, trough, far ring and the nook beside it.
const TRAIL_ARRIVAL := Vector3(29.0, 0.0, 7.0)

var stand = null
var stills := false
var hour := "green-noon"
var gate_closed_y := 0.0
var _gap_rec: Dictionary = {}
var _gap_t0 := 0


func _scenario() -> void:
	# 693: child mode for the close-path checks: seat (or not), close through the
	# real close path, exit. The parent reads the save back from disk.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--qa-roll-close-child="):
			await _close_child(arg.get_slice("=", 1))
			_complete()
			return
	stills = OS.get_environment("STARLIGHT_QA_ROLL_STILLS") == "1"
	hour = OS.get_environment("STARLIGHT_QA_HOUR")
	if hour.is_empty():
		hour = "green-noon"
	await _settle()
	_check(explorer.active, "The child is in control")
	var ok: bool = await _goto_zone("grove")
	_check(ok, "Letterleaf Grove is loaded for the roll run")
	stand = root.get_tree().get_first_node_in_group("roll_stands")
	_check(stand != null, "The Grove roll stand is in the world (group roll_stands)")
	if stand == null:
		_complete()
		return
	hold_gap = float(stand.BALL_R) + float(stand.CHILD_R) + float(stand.PUSH_EXTRA) + float(stand.HOLD_EXTRA)
	touch_gap = hold_gap + float(stand.TOUCH_BAND)
	print("ROLL688 hold_gap=%.2f touch_gap=%.2f" % [hold_gap, touch_gap])
	# --- the stand as built
	_check(stand.get_node_or_null("Ball") != null and stand.get_node_or_null("Ring") != null \
			and stand.get_node_or_null("Nook/Gate") != null and stand.get_node_or_null("Nook") != null,
			"The stand has its Ball, Ring, Gate and Nook")
	var body = stand.get_node_or_null("Ball/BallBody")
	var body_ok := false
	if body is StaticBody3D:
		for ch in body.get_children():
			if ch is CollisionShape3D and ch.shape is SphereShape3D:
				body_ok = body.collision_layer == 1 and absf(float(ch.shape.radius) - 0.55) < 0.01
	_check(body_ok, "The stone has a real body (StaticBody3D, sphere r 0.55, layer 1)")
	gate_closed_y = stand.gate_world_y()
	_check(absf(stand.s) < 0.001 and absf(stand.ring_distance() - 9.0) < 0.06,
			"First run: the stone sits at the trough head (s %.3f, %.2f m from the ring)" % [stand.s, stand.ring_distance()])
	_check(not stand.lit and not stand.homed, "First run: the ring is dark and the stand is not homed")
	_check(stand.gate_fraction() == 0.0 and stand.gate_body.collision_layer == 1, "First run: the gate is closed and solid")
	var mats := _material_count()
	var mc: Dictionary = stand.mesh_cost()
	_check(mc.draws <= 10, "Stand meshes: %d draws (budget <= 10)" % int(mc.draws))
	_check(mc.tris <= 1600, "Stand triangles: %d (budget <= 1,600)" % int(mc.tris))
	_check(mats <= 3, "Stand shared materials: %d (budget <= 3)" % mats)
	print("ROLL688 mesh draws=%d tris=%d materials=%d" % [int(mc.draws), int(mc.tris), mats])
	_check_dark_gold("First run")
	_check_site_clear()
	_check_nook_walls()
	_check_sounds_in_bank()
	if stills:
		await _stills_open()
	if DisplayServer.get_name() != "headless":
		await _cost_checks()
	await _side_and_diagonal_and_push_back()
	await _wrong_side_and_nook_closed()
	await _push_stop_leave_and_seat()
	# --- the save
	_check(bool(game.progress.story.get(FLAG, false)), "Seating writes story[%s] = true" % FLAG)
	# 690d: the seat writes the save file 1.5 s after the seat (so the frame that
	# lights the gold does no disk work); wait for that pending write before
	# reading the disk, so this check proves the seat's save still lands.
	await _wait_save_written()
	var loaded: AdventureSave = AdventureSave.new(game.catalog, game.save_base)
	_check(bool(loaded.story.get(FLAG, false)), "A save read back from disk keeps story[%s]" % FLAG)
	await _reload_grove()
	_check(stand != null and stand.homed and stand.lit and stand.s >= 8.999 and stand.gate_fraction() >= 0.999 \
			and stand.ring_distance() < 0.05 and stand.gate_body.collision_layer == 0,
			"Reload with the flag: stone seated at the ring, ring lit, gate open and passable")
	_check_gate_lip("Reload with the flag")
	_check_lit_gold("Reload with the flag")
	_barred_checks()
	await _input_and_reduced_motion()
	await _final_reload_and_stills()
	await _close_path_checks()
	_complete()


# --- small helpers ------------------------------------------------------------


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	game.hud.hide_menu()
	paused = false
	explorer.set_active(true)


func _settle() -> void:
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _stand_still()


func _stand_still() -> void:
	for i in 120:
		if explorer.is_on_floor() and explorer.velocity.length() < 0.6:
			break
		await _frames(2)
	explorer.velocity = Vector3.ZERO
	for i in 8:
		await physics_frame


func _zone_ready(zone: String) -> bool:
	return is_instance_valid(game.island) and game.island.id == zone and explorer.active \
			and not bool(game.warmup_running) and not bool(game.travel_queued) \
			and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
			and game.find_child("LoadingSplash", true, false) == null


func _goto_zone(zone: String) -> bool:
	game._load_island(zone)
	await _seconds(0.4)
	var until := Time.get_ticks_msec() + 30000
	var steady := 0
	while Time.get_ticks_msec() < until:
		var now := Time.get_ticks_msec()
		if _zone_ready(zone):
			if steady == 0:
				steady = now
			elif now - steady >= 1500:
				break
		else:
			steady = 0
		await process_frame
	await _seconds(0.5)
	_force_play()
	return is_instance_valid(game.island) and game.island.id == zone and explorer.active


## Drop the game's cached islands so the next load rebuilds from the save
## (a cached island keeps its in-memory stand position, which is not saved).
func _clear_island_cache() -> void:
	var cache = game.get("island_cache")
	if cache is Array:
		for entry in cache:
			var node = entry.get("node") if entry is Dictionary else null
			if is_instance_valid(node):
				node.queue_free()
		cache.clear()


func _reload_grove() -> void:
	_clear_island_cache()
	game._load_island("grove")
	await _seconds(0.4)
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if _zone_ready("grove"):
			break
		await process_frame
	await _seconds(0.6)
	_force_play()
	stand = root.get_tree().get_first_node_in_group("roll_stands")


## 690d: wait (up to 4 s) for a seat's delayed save write to land on disk.
func _wait_save_written() -> void:
	var until := Time.get_ticks_msec() + 4000
	while game.progress.write_pending() and Time.get_ticks_msec() < until:
		await process_frame


func _reload_fresh() -> void:
	game.progress.story.erase(FLAG)
	game.progress.write()
	await _reload_grove()


## Wait for the game's warm-up to be done (windowed) and let the scene settle
## before a timed sampling window.
func _prime_sampling() -> void:
	var until := Time.get_ticks_msec() + 12000
	while DisplayServer.get_name() != "headless" and Time.get_ticks_msec() < until and not bool(game.get("warmup_done")):
		await process_frame
	for i in 30:
		await physics_frame
	await _seconds(0.3)


func _ground(x: float, z: float) -> float:
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 60.0, z), Vector3(x, -40.0, z), 1)
	var hit: Dictionary = space.intersect_ray(ray)
	return float(hit.position.y) if not hit.is_empty() else 0.0


func _place_at(x: float, z: float, yaw: float) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(x, _ground(x, z) + 0.06, z)
	explorer.rotation.y = yaw
	explorer.look_pitch = -0.10
	for i in 14:
		await physics_frame


## Speed over 2 m of travel from 0.5 m to 2.5 m past where the push started (so
## the walk-in to the first touch and the start spot are excluded), measured in
## simulation steps (physics frames * 1/60 s).
func _steady_speed(rec: Dictionary) -> float:
	var t_a := float(rec.trel05)
	var t_b := float(rec.trel25)
	if t_a < 0.0 or t_b <= t_a:
		return -1.0
	return 2.0 / ((t_b - t_a) / 1000.0)


func _speed_since_touch(rec: Dictionary, s_start: float, s_end: float) -> float:
	var t_touch := float(rec.first_touch_sim)
	if t_touch < 0.0:
		return 0.0
	var dt: float = float(rec.sim_s) - t_touch
	return (s_end - s_start) / maxf(dt, 0.001)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Yaw that faces `target` from `from` (not from where the child stands now).
func _yaw_from(from: Vector3, target: Vector3) -> float:
	return atan2(-(target.x - from.x), -(target.z - from.z))


## One physics step in seconds: all speeds and gate times are measured in
## simulation steps, not wall clock, so a busy host cannot change them.
func _step_dt() -> float:
	return 1.0 / float(Engine.physics_ticks_per_second)


func _material_count() -> int:
	var seen: Array = []
	for n in stand.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		var mat: Material = g.material_override
		if mat == null and g is MeshInstance3D and g.mesh != null and g.mesh.get_surface_count() > 0:
			mat = g.mesh.surface_get_material(0)
		if mat != null and not seen.has(mat):
			seen.append(mat)
	return seen.size()


func _snap(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var png := out_dir.path_join(name + ".png")
	for i in 6:
		game.hud.visible = false
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	_check(result == OK, "Saved %s.png" % name)


func _new_rec() -> Dictionary:
	return {
		"max_speed": 0.0, "max_line": 0.0, "min_s": 999.0, "max_s": -999.0, "spin": 0.0,
		"lit_at": -1.0, "first_lit_d": -1.0, "gate_at_lit": -1.0, "lit_while_far": false,
		"gap_min": 99.0, "gap_max": 0.0, "frames": 0, "frame_ms": [], "lit_frame": -1,
		"s_start": 0.0, "first_move_at": -1.0, "first_touch_at": -1.0, "seconds": 0.0,
		"t05": -1.0, "t25": -1.0, "t45": -1.0, "steps": 0, "first_touch_sim": -1.0, "sim_s": 0.0,
		"lit_sim": -1.0, "gate_sim": -1.0, "trel05": -1.0, "trel25": -1.0,
	}


## Simulation-step gap sample: one call per physics tick (connected to
## `physics_frame`), never per rendered frame.
func _sample_gap_step() -> void:
	if _gap_rec.is_empty() or not is_instance_valid(stand):
		return
	_gap_rec.steps = int(_gap_rec.steps) + 1
	var gap := _flat(explorer.global_position, stand.ball_pos())
	if gap < hold_gap + 0.02:
		_gap_rec.gap_min = minf(float(_gap_rec.gap_min), gap)
		_gap_rec.gap_max = maxf(float(_gap_rec.gap_max), gap)
	if float(_gap_rec.first_touch_at) < 0.0 and gap <= touch_gap and _gap_t0 > 0:
		_gap_rec.first_touch_at = float(Time.get_ticks_msec() - _gap_t0) / 1000.0
		_gap_rec.first_touch_sim = float(_gap_rec.steps) * _step_dt()


func _touch_begin() -> void:
	var spots: Dictionary = explorer.controls()
	var centre := Vector2(spots.move)
	var down := InputEventScreenTouch.new()
	down.index = 3
	down.position = _window_point(centre)
	down.pressed = true
	Input.parse_input_event(down)
	Input.flush_buffered_events()
	await physics_frame
	var drag := InputEventScreenDrag.new()
	drag.index = 3
	drag.position = _window_point(centre + Vector2(0.0, -56.0))
	drag.relative = Vector2(0.0, -56.0) / maxf(root.get_screen_transform().get_scale().x, 0.001)
	Input.parse_input_event(drag)
	Input.flush_buffered_events()
	await physics_frame


func _touch_end() -> void:
	var spots: Dictionary = explorer.controls()
	var up := InputEventScreenTouch.new()
	up.index = 3
	up.position = _window_point(Vector2(spots.move) + Vector2(0.0, -56.0))
	up.pressed = false
	Input.parse_input_event(up)
	Input.flush_buffered_events()
	await physics_frame


## Hold a move input and record the push. kind: "key" (W), "touch" (thumb pad
## held forward via real touch events), "action" (forward action at `strength`,
## the shared move vector the pad stick feeds). stop_s >= 0 stops when s reaches
## it; stop_lit stops after lighting (after_lit frames, or until the gate has
## fully sunk plus 10 frames when until_gate). render=true awaits rendered
## frames and records frame_ms (for the frame window); the gap is always
## sampled on physics steps.
func _walk_push(kind: String, strength: float, seconds: float, stop_s: float, stop_lit: bool, after_lit: int = 0, render: bool = false, until_gate: bool = false) -> Dictionary:
	var rec := _new_rec()
	var t0 := Time.get_ticks_msec()
	var prev_t := Time.get_ticks_usec()
	var prev_s: float = stand.s
	rec.s_start = prev_s
	_gap_rec = rec
	_gap_t0 = t0
	physics_frame.connect(_sample_gap_step)
	if kind == "touch":
		await _touch_begin()
	elif kind == "action":
		Input.action_press("forward", strength)
	else:
		_key(KEY_W, true)
	var open_frame := -1
	while Time.get_ticks_msec() - t0 < int(seconds * 1000.0):
		if render:
			await process_frame
		else:
			await physics_frame
		var now := Time.get_ticks_usec()
		var ms := float(now - prev_t) / 1000.0
		prev_t = now
		var s_now: float = stand.s
		var dt := maxf(ms / 1000.0, 0.0001)
		rec.max_speed = maxf(rec.max_speed, absf(s_now - prev_s) / dt)
		if absf(s_now - prev_s) > 0.0005 and float(rec.first_move_at) < 0.0:
			rec.first_move_at = float(now / 1000 - t0) / 1000.0
		prev_s = s_now
		rec.max_line = maxf(rec.max_line, stand.line_distance(stand.ball_pos()))
		rec.min_s = minf(rec.min_s, s_now)
		rec.max_s = maxf(rec.max_s, s_now)
		rec.frames = int(rec.frames) + 1
		var rel_ms := float(rec.steps) * _step_dt() * 1000.0
		if float(rec.t05) < 0.0 and s_now >= 0.5:
			rec.t05 = rel_ms
		if float(rec.t25) < 0.0 and s_now >= 2.5:
			rec.t25 = rel_ms
		if float(rec.t45) < 0.0 and s_now >= 4.5:
			rec.t45 = rel_ms
		if float(rec.trel05) < 0.0 and s_now - float(rec.s_start) >= 0.5:
			rec.trel05 = rel_ms
		if float(rec.trel25) < 0.0 and s_now - float(rec.s_start) >= 2.5:
			rec.trel25 = rel_ms
		rec.frame_ms.append(ms)
		if absf(s_now) > 0.001:
			rec.spin = maxf(rec.spin, stand.ball.rotation.length())
		var d: float = stand.ring_distance()
		if bool(stand.lit):
			if float(rec.lit_at) < 0.0:
				rec.lit_at = float(Time.get_ticks_msec() - t0) / 1000.0
				rec.lit_sim = float(rec.steps) * _step_dt()
				rec.lit_frame = int(rec.frames) - 1
				rec.first_lit_d = d
				rec.gate_at_lit = float(stand.gate_fraction())
			elif d > 0.30:
				rec.lit_while_far = true
			if float(rec.gate_sim) < 0.0 and float(stand.gate_fraction()) >= 0.999:
				rec.gate_sim = float(rec.steps) * _step_dt()
		if stop_lit and float(rec.lit_at) >= 0.0:
			if until_gate:
				if float(stand.gate_fraction()) >= 0.999:
					if open_frame < 0:
						open_frame = int(rec.frames)
					if int(rec.frames) - open_frame >= 10:
						break
			elif int(rec.frames) - int(rec.lit_frame) >= after_lit:
				break
		if stop_s >= 0.0 and s_now >= stop_s:
			break
	physics_frame.disconnect(_sample_gap_step)
	_gap_rec = {}
	if kind == "touch":
		await _touch_end()
	elif kind == "action":
		Input.action_release("forward")
	else:
		_key(KEY_W, false)
	rec.seconds = float(Time.get_ticks_msec() - t0) / 1000.0
	rec.sim_s = float(rec.steps) * _step_dt()
	return rec


# --- the site: clear of other colliders, walls turned with the nook -----------


func _nook_hits(space: PhysicsDirectSpaceState3D, at: Vector3, radius: float) -> Array:
	var sh := SphereShape3D.new()
	sh.radius = radius
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sh
	q.transform = Transform3D(Basis(), at)
	q.collision_mask = 1
	q.collide_with_bodies = true
	var names: Array = []
	for hit in space.intersect_shape(q, 16):
		var c = hit.collider
		if c != null and c is Node3D and c.name != "Walkable_col":
			names.append(String(c.name))
	names.sort()
	return names


func _check_site_clear() -> void:
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var a: Vector3 = stand.from_at
	var b: Vector3 = stand.ring_at
	var mid := (a + b) * 0.5
	var box := BoxShape3D.new()
	box.size = Vector3(1.8, 2.6, 9.4)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = box
	q.transform = Transform3D(Basis(), Vector3(mid.x, mid.y + 1.3, mid.z))
	q.collision_mask = 1
	q.collide_with_bodies = true
	var n := 0
	var own: Array = []
	for hit in space.intersect_shape(q, 32):
		var c = hit.collider
		if c == null or c.name == "Walkable_col" or not (c is Node3D):
			continue
		if stand.is_ancestor_of(c):
			if not own.has(String(c.name)):
				own.append(String(c.name))
		else:
			n += 1
	own.sort()
	_check(n == 0, "Clear trough corridor (1.8 x 9.4 m, layer 1): %d colliders besides the ground and the stand's own stone" % n)
	_check(own == ["BallBody", "StandRing"], "Trough corridor holds only the stand's own stone and ring bodies (found %s)" % str(own))
	var nk: Vector3 = stand.nook_centre()
	var nbox := BoxShape3D.new()
	nbox.size = Vector3(1.7, 2.2, 1.7)
	var nq := PhysicsShapeQueryParameters3D.new()
	nq.shape = nbox
	nq.transform = Transform3D(Basis(), Vector3(nk.x, nk.y + 1.2, nk.z))
	nq.collision_mask = 1
	nq.collide_with_bodies = true
	var nn := 0
	var own_nook: Array = []
	for hit in space.intersect_shape(nq, 64):
		var c = hit.collider
		if c == null or c.name == "Walkable_col" or not (c is Node3D):
			continue
		if stand.is_ancestor_of(c):
			if not own_nook.has(String(c.name)):
				own_nook.append(String(c.name))
		else:
			nn += 1
	own_nook.sort()
	_check(nn == 0 and own_nook.is_empty(), "Clear nook interior (1.7 x 1.7 m, layer 1): %d other colliders, stand boxes inside: %s" % [nn, str(own_nook)])


func _check_nook_walls() -> void:
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var nk: Vector3 = stand.nook_centre()
	var nr: Vector3 = stand.nook_to_ring()
	var side := Vector3(-nr.z, 0.0, nr.x)
	var y := 1.0
	var back := _nook_hits(space, nk - nr * 1.125 + Vector3(0.0, y, 0.0), 0.18)
	var left := _nook_hits(space, nk + side * 1.125 + Vector3(0.0, y, 0.0), 0.18)
	var right := _nook_hits(space, nk - side * 1.125 + Vector3(0.0, y, 0.0), 0.18)
	var inside := _nook_hits(space, nk + Vector3(0.0, y, 0.0), 0.22)
	var door := _nook_hits(space, nk + nr * 1.02 + Vector3(0.0, y, 0.0), 0.22)
	print("ROLL688 nook_walls back=%s left=%s right=%s inside=%s door_closed=%s" % [str(back), str(left), str(right), str(inside), str(door)])
	_check(back == ["NookWalls"] and left == ["NookWalls"] and right == ["NookWalls"], "Nook walls stand at the back and both sides, turned with the nook")
	_check(inside.is_empty(), "Nook centre (pedestal spot) is clear of walls: %s" % str(inside))
	_check(door == ["GateBody"], "The closed gate fills the doorway on the ring side: %s" % str(door))


# --- seat look and sound ------------------------------------------------------


func _bad_gap(rec: Dictionary) -> bool:
	return not (float(rec.gap_min) >= BALL_GAP - GAP_SLACK and float(rec.gap_max) <= hold_gap + 0.05)


func _check_dark_gold(tag: String) -> void:
	var mat = stand.ring_mesh.material_override
	var dark: bool = mat is StandardMaterial3D and not mat.emission_enabled
	var small: bool = stand.ring_mesh.scale.x <= 1.001
	_check(dark and small, "%s: the ring is dark gold (no emission) and unscaled (emission=%s scale=%.2f)" % [tag, str(not dark), stand.ring_mesh.scale.x])
	_check(stand.nook_gold != null and stand.nook_gold.material_override == mat, "%s: the nook's gold shares the same per-stand material" % tag)


func _check_lit_gold(tag: String) -> void:
	var mat = stand.ring_mesh.material_override
	var bright: bool = mat is StandardMaterial3D and mat.emission_enabled and mat.emission_energy_multiplier >= 1.0
	var big: bool = stand.ring_mesh.scale.x >= 1.2
	_check(bright, "%s: the ring is lit (emissive gold, energy %.2f)" % [tag, mat.emission_energy_multiplier if mat is StandardMaterial3D else 0.0])
	_check(big, "%s: the lit ring grows (scale %.2f >= 1.20)" % [tag, stand.ring_mesh.scale.x])


func _check_sounds_in_bank() -> void:
	var sound = root.get_tree().get_first_node_in_group("adventure_sound")
	_check(sound != null and sound.has_method("effect") and sound.clips.has("rustle") and sound.clips.has("place"),
			"The stand's two sounds (rustle on touch, place on seat) are in the existing sound bank")


func _check_gate_lip(tag: String) -> void:
	var top: float = float(stand.gate_world_y()) + GATE_SLAB_HALF
	var below: float = float(stand.nook_centre().y) - top
	_check(below >= 0.04, "%s: the open gate top settles %.2f m below the nook floor (no lip)" % [tag, below])


# --- side contact, diagonal contact, push-back --------------------------------


func _side_and_diagonal_and_push_back() -> void:
	# (a) Pure side contact: walk straight at the stone's side (no push along the trough).
	var ball0: Vector3 = stand.ball_pos()
	var rustles0: int = stand.sound_events.count("rustle")
	await _place_at(ball0.x + hold_gap + 0.15, ball0.z, PI * 0.5)
	await _seconds(0.2)
	var side_rec: Dictionary = await _walk_push("key", 1.0, 1.4, -1.0, false)
	await _seconds(0.2)
	print("ROLL688 side_contact s=%.3f gap_min=%.2f gap_max=%.2f max_line=%.4f end_gap=%.2f" % [stand.s, side_rec.gap_min, side_rec.gap_max, side_rec.max_line, _flat(explorer.global_position, stand.ball_pos())])
	_check(absf(stand.s) < 0.001 and not stand.lit, "Side contact: the stone does not move (s %.3f)" % stand.s)
	_check(float(side_rec.gap_min) >= BALL_GAP - GAP_SLACK and float(side_rec.gap_min) < hold_gap + 0.02, "Side contact: the child is held at the hold ring, not through the stone (closest %.2f m)" % side_rec.gap_min)
	_check(_flat(explorer.global_position, stand.ball_pos()) >= BALL_GAP - GAP_SLACK, "Side contact: she ends outside the stone (gap %.2f m)" % _flat(explorer.global_position, stand.ball_pos()))
	_check(stand.sound_events.count("rustle") >= rustles0 + 1, "Side contact: the soft touch sound plays once from the sound bank (%d rustle)" % stand.sound_events.count("rustle"))
	# (b) Diagonal from behind-right: pushes the stone and holds her outside it.
	# 695b: same diagonal direction and the same 0.28 m past the hold ring
	# (the old start was 1.28 m from the stone at the 1.00 m hold ring).
	var ball1: Vector3 = stand.ball_pos()
	var diag_off := Vector3(0.8, 0.0, 1.0).normalized() * (hold_gap + 0.28)
	var diag_from := Vector3(ball1.x + diag_off.x, 0.0, ball1.z + diag_off.z)
	await _place_at(diag_from.x, diag_from.z, _yaw_from(diag_from, ball1))
	await _seconds(0.2)
	var diag: Dictionary = await _walk_push("key", 1.0, 1.1, -1.0, false)
	await _seconds(0.2)
	print("ROLL688 diagonal s=%.3f gap_min=%.2f gap_max=%.2f max_line=%.4f spin=%.2f" % [stand.s, diag.gap_min, diag.gap_max, diag.max_line, diag.spin])
	_check(stand.s > 0.3, "Diagonal contact: the stone rolls forward along the trough (s %.2f)" % stand.s)
	_check(float(diag.gap_min) >= BALL_GAP - GAP_SLACK, "Diagonal contact: the child stays outside the stone (closest %.2f m)" % diag.gap_min)
	_check(float(diag.max_line) < 0.01 and not stand.lit, "Diagonal contact: the stone stays on the line and the ring stays dark")
	# (c) Push-back from the ring side with s > 0: the stone rolls back to the head.
	var s_before: float = stand.s
	var ball2: Vector3 = stand.ball_pos()
	await _place_at(ball2.x, ball2.z - (hold_gap + 0.15), PI)
	await _seconds(0.2)
	var back: Dictionary = await _walk_push("key", 1.0, 1.8, -1.0, false)
	await _seconds(0.3)
	print("ROLL688 push_back from_s=%.2f end_s=%.3f min_s=%.3f gap_min=%.2f gap_max=%.2f max_line=%.4f" % [s_before, stand.s, back.min_s, back.gap_min, back.gap_max, back.max_line])
	_check(float(back.min_s) <= s_before - 0.8, "Push-back: the stone rolls back toward the head (from %.2f to min %.2f)" % [s_before, back.min_s])
	_check(float(back.min_s) >= -0.001 and absf(stand.s) < 0.001, "Push-back: the stone stops at the trough head clamp (min s %.3f, end s %.3f)" % [back.min_s, stand.s])
	_check(float(back.gap_min) >= BALL_GAP - GAP_SLACK and float(back.gap_max) <= hold_gap + 0.05, "Push-back: the child stays on the stone's front face (gap %.2f-%.2f m)" % [back.gap_min, back.gap_max])
	_check(float(back.max_line) < 0.01 and not stand.lit, "Push-back: the stone stays on the line and the ring stays dark")


# --- wrong side, and the closed gate ------------------------------------------


func _wrong_side_and_nook_closed() -> void:
	# Walk into the stone from the ring side at s = 0: it must not go past the
	# trough head nor leave the line.
	var ball0: Vector3 = stand.ball_pos()
	await _place_at(ball0.x, ball0.z - (hold_gap + 0.15), PI)
	var rec: Dictionary = await _walk_push("key", 1.0, 1.4, -1.0, false)
	await _seconds(0.4)
	print("ROLL688 wrong_side min_s=%.3f end_s=%.3f max_line=%.4f gap_min=%.2f" % [rec.min_s, stand.s, rec.max_line, rec.gap_min])
	_check(float(rec.min_s) >= -0.001 and absf(stand.s) < 0.001, "Wrong-side push at the head: the stone stays at the trough head (min s %.3f, end s %.3f)" % [rec.min_s, stand.s])
	_check(float(rec.max_line) < 0.01, "Wrong-side push: the stone stays on the trough line (max %.4f m off)" % rec.max_line)
	_check(float(rec.gap_min) >= BALL_GAP - GAP_SLACK and float(rec.gap_min) < hold_gap + 0.02, "Wrong-side push: the child is held at the hold ring, not through the stone (closest %.2f m)" % rec.gap_min)
	_check(not stand.lit and stand.gate_fraction() == 0.0, "Wrong-side push: the ring stays dark and the gate stays shut")
	# The closed gate: walk straight at the nook from the ring side.
	var nk: Vector3 = stand.nook_centre()
	var nr: Vector3 = stand.nook_to_ring()
	var from := nk + nr * 2.0
	await _place_at(from.x, from.z, _yaw_from(from, nk))
	var closest := 99.0
	_key(KEY_W, true)
	for i in 72:
		await physics_frame
		closest = minf(closest, _flat(explorer.global_position, nk))
	_key(KEY_W, false)
	await _seconds(0.3)
	print("ROLL688 nook_closed closest_to_nook=%.2f gate=%s" % [closest, str(stand.gate_fraction())])
	_check(closest > 1.35, "Closed gate: the child cannot enter the nook (closest %.2f m from its centre)" % closest)


# --- the push, the stop, the leave, the seat ----------------------------------


func _push_stop_leave_and_seat() -> void:
	# Push from behind, stop at about 3 m.
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + hold_gap + 0.15, 0.0)
	await _seconds(0.2)
	var rustles_before: int = stand.sound_events.count("rustle")
	var first: Dictionary = await _walk_push("key", 1.0, 6.0, 3.0, false)
	_key(KEY_W, false)
	var v_first := _steady_speed(first)
	print("ROLL688 push_a touch_at=%.2f first_move_at=%.2f s=%.2f steady_speed=%.2f max_line=%.4f gap_min=%.3f gap_max=%.3f spin=%.2f t05=%.0f t25=%.0f rustles=%d+%d" % [
		first.first_touch_at, first.first_move_at, stand.s, v_first, first.max_line, first.gap_min, first.gap_max, first.spin, first.t05, first.t25, rustles_before, stand.sound_events.count("rustle")])
	_check(float(first.first_touch_at) >= 0.0 and float(first.first_move_at) - float(first.first_touch_at) <= 0.08,
			"Walk-in push: the stone moves on first contact (touch %.2f s, first move %.2f s)" % [first.first_touch_at, first.first_move_at])
	_check(v_first > 1.5 and v_first <= 2.66, "Push speed between 0.5 m and 2.5 m: %.2f m/s (cap 2.6)" % v_first)
	_check(float(first.max_line) < 0.01, "The stone follows the trough line (max %.4f m off)" % first.max_line)
	_check(float(first.spin) > 0.3, "The stone rolls (turn %.2f rad while it travels)" % first.spin)
	_check(float(first.gap_min) >= BALL_GAP - GAP_SLACK and float(first.gap_max) <= hold_gap + 0.05, "While pushing, the child stays on the stone's back face (gap %.2f-%.2f m)" % [first.gap_min, first.gap_max])
	_check(stand.sound_events.count("rustle") == rustles_before + 1, "First touch of the push plays the soft creak (rustle) once from the sound bank")
	_check(float(first.lit_at) < 0.0 and not stand.lit and stand.gate_fraction() == 0.0, "Mid-trough: the ring is still dark and the gate still shut")
	# Stop: it stops and stays.
	await _seconds(0.8)
	var stop_a: float = stand.s
	await _seconds(0.6)
	var stop_b: float = stand.s
	_check(absf(stop_b - stop_a) < 0.01, "She stops: the stone stops (s %.3f -> %.3f over 0.6 s)" % [stop_a, stop_b])
	# Leave: walk away, it stays.
	await _place_at(38.6, 0.4, 0.0)
	await _seconds(1.0)
	_check(absf(stand.s - stop_b) < 0.01, "She leaves the stone: it stays where it stopped (s %.3f)" % stand.s)
	# Back behind it and push to the ring.
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + hold_gap + 0.15, 0.0)
	var windowed := DisplayServer.get_name() != "headless"
	await _prime_sampling()
	var prev_vsync := DisplayServer.window_get_vsync_mode()
	if windowed:
		# 690c: a window that is covered by another window is throttled by the
		# desktop compositor (the gate's window opens behind the console, so the
		# seat window ran at 44 fps there: 22.1-22.5 ms before and after the lit
		# frame, against 16.5 ms for the same launch alone). Bring the probe's
		# own window to the front and keep it there while the seat frames are
		# sampled, then restore.
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
		DisplayServer.window_move_to_foreground()
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
		await _seconds(0.4)
		_check(DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED, "Frame window: vsync is off while the seat frames are sampled")
	var rec: Dictionary = await _walk_push("key", 1.0, 12.0, -1.0, true, 0, windowed, true)
	if windowed:
		DisplayServer.window_set_vsync_mode(prev_vsync)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, false)
	var v_seat := _steady_speed(rec)
	print("ROLL688 seat lit_at=%.2f s first_lit_d=%.3f gate_at_lit=%.3f lit_while_far=%s gap_min=%.2f gap_max=%.2f end_s=%.3f steady_speed=%.2f t45=%.0f" % [
		rec.lit_at, rec.first_lit_d, rec.gate_at_lit, str(rec.lit_while_far), rec.gap_min, rec.gap_max, stand.s, v_seat, rec.t45])
	_check(float(rec.gap_min) >= BALL_GAP - GAP_SLACK and float(rec.gap_max) <= hold_gap + 0.05, "While pushing to the ring, the child stays on the stone's back face (gap %.2f-%.2f m)" % [rec.gap_min, rec.gap_max])
	_check(float(rec.lit_at) >= 0.0 and stand.homed and stand.lit, "At the ring: the stone seats and the ring lights (at %.2f s)" % rec.lit_at)
	_check(not bool(rec.lit_while_far), "The ring lights only when the stone is seated")
	_check(float(rec.first_lit_d) <= 0.25, "Measured by distance: %.3f m from the ring centre when it lights (<= 0.25)" % rec.first_lit_d)
	_check(float(rec.gate_at_lit) <= 0.06, "The gate has not moved when the ring lights (open %.3f)" % rec.gate_at_lit)
	_check(absf(stand.s - 9.0) < 0.001 and stand.ring_distance() < 0.01, "The stone comes to rest in the ring (ring distance %.3f m)" % stand.ring_distance())
	_check(int(stand.lit_count) == 1, "The seat happens once (lit %d time)" % int(stand.lit_count))
	_check(stand.sound_events.count("place") == 1, "Seat plays the soft chime (place) once from the sound bank")
	_check_lit_gold("Seat")
	# The gate after the ring: time, drop, and the collision going off.
	var lit_msec: int = int(stand.lit_msec)
	var gate_msec: int = int(stand.gate_start_msec)
	_check(lit_msec > 0 and gate_msec >= lit_msec, "The gate starts only after the ring lights (lit %d ms, gate %d ms)" % [lit_msec, gate_msec])
	var open_ms := -1.0
	if float(rec.lit_sim) >= 0.0 and float(rec.gate_sim) >= 0.0:
		open_ms = (float(rec.gate_sim) - float(rec.lit_sim)) * 1000.0
	else:
		var t_open := Time.get_ticks_msec()
		var steps_open := 0
		while Time.get_ticks_msec() - t_open < 2500:
			await physics_frame
			steps_open += 1
			if float(stand.gate_fraction()) >= 0.999:
				open_ms = float(steps_open) * _step_dt() * 1000.0
				break
	var drop: float = gate_closed_y - float(stand.gate_world_y())
	print("ROLL688 gate open_ms=%d drop=%.3f layer=%d" % [int(open_ms), drop, stand.gate_body.collision_layer])
	_check(open_ms > 600 and open_ms < 1200, "The gate sinks over about 0.9 s after the ring lights (measured %d ms)" % int(open_ms))
	_check(absf(drop - GATE_SINK) < 0.03, "The gate sinks %.3f m (GATE_H 1.75 + 0.05 = 1.80, closes the lip)" % drop)
	_check(stand.gate_body.collision_layer == 0, "The open gate no longer blocks the nook")
	_check_gate_lip("Seat")
	# Frame timing around the lighting and the sinking (windowed only; clean run).
	if windowed and not rec.frame_ms.is_empty():
		_frame_report("seat", rec)
	await _open_nook_checks()


func _open_nook_checks() -> void:
	var nk: Vector3 = stand.nook_centre()
	var nr: Vector3 = stand.nook_to_ring()
	_check(stand.nook_gold != null and stand.nook_gold.visible, "The nook is not empty: it has its warm gold floor ring and seed on the pedestal")
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var door_hits := _nook_hits(space, nk + nr * 1.02 + Vector3(0.0, 1.0, 0.0), 0.22)
	_check(door_hits.is_empty(), "Open gate: the doorway on the ring side is clear (%s)" % str(door_hits))
	# Walk in through the door from the ring side, with real W input, to the pedestal.
	var from := nk + nr * 1.6
	await _place_at(from.x, from.z, _yaw_from(from, nk))
	var closest := 99.0
	var along_min := 99.0
	_key(KEY_W, true)
	for i in 110:
		await physics_frame
		var p: Vector3 = explorer.global_position
		closest = minf(closest, _flat(p, nk))
		along_min = minf(along_min, Vector3(p.x - nk.x, 0.0, p.z - nk.z).dot(nr))
	_key(KEY_W, false)
	await _seconds(0.2)
	var p_end: Vector3 = explorer.global_position
	var final_along := Vector3(p_end.x - nk.x, 0.0, p_end.z - nk.z).dot(nr)
	print("ROLL688 nook_enter closest=%.2f along_min=%.2f final_along=%.2f final_dist=%.2f" % [closest, along_min, final_along, _flat(p_end, nk)])
	_check(closest <= 0.80 and final_along < 0.40,
			"Open gate: the child walks in through the open doorway to the pedestal (reaches %.2f m from the nook centre, %.2f m inside the door line)" % [closest, -final_along])
	_check(absf(p_end.y - nk.y) < 0.45, "Open gate: she stands on the nook floor (height %.2f m above the nook ground)" % (p_end.y - nk.y))
	# Both side walls block a walk straight at the nook from the side.
	var sdx := Vector3(-nr.z, 0.0, nr.x)
	for side_sign in [-1.0, 1.0]:
		var start: Vector3 = nk + sdx * side_sign * 1.9
		await _place_at(start.x, start.z, _yaw_from(start, nk))
		var near := 99.0
		_key(KEY_W, true)
		for i in 72:
			await physics_frame
			near = minf(near, _flat(explorer.global_position, nk))
		_key(KEY_W, false)
		await _seconds(0.15)
		print("ROLL688 nook_side side=%.0f closest=%.2f" % [side_sign, near])
		_check(near > 1.35, "Nook side wall (side %.0f): the child is blocked outside the nook (closest %.2f m from its centre)" % [side_sign, near])


func _frame_report(tag: String, rec: Dictionary) -> void:
	var ms: Array = rec.frame_ms
	var lit_i: int = int(rec.lit_frame)
	var before: Array = []
	var after: Array = []
	var all: Array = []
	for i in ms.size():
		all.append(float(ms[i]))
		if i < lit_i:
			before.append(float(ms[i]))
		else:
			after.append(float(ms[i]))
	var sorted: Array = all.duplicate()
	sorted.sort()
	var p95: float = float(sorted[int(ceil(float(sorted.size()) * 0.95)) - 1]) if not sorted.is_empty() else 0.0
	var over := 0
	for v in all:
		if float(v) > 22.2:
			over += 1
	var pre := 0.0
	for v in before:
		pre += float(v)
	if not before.is_empty():
		pre /= float(before.size())
	var post := 0.0
	for v in after:
		post += float(v)
	if not after.is_empty():
		post /= float(after.size())
	var lit_ms: float = float(ms[lit_i]) if lit_i >= 0 and lit_i < ms.size() else 0.0
	print("COST688 frames_%s frames=%d vsync_off=1 before_mean_ms=%.2f lit_frame_ms=%.2f after_mean_ms=%.2f p95_ms=%.2f max_ms=%.2f over_22_2=%d" % [
		tag, ms.size(), pre, lit_ms, post, p95, float(sorted[sorted.size() - 1]) if not sorted.is_empty() else 0.0, over])
	# 690c: the hard plan bar is back, exactly as 688/690 wrote it: p95 <= 22.2 ms
	# and 0 frames over 22.2 ms in the seat window, no relative form, no
	# tolerance. p95, max and the count over 22.2 ms are printed above. The
	# seat window brings its own window to the front first (see
	# _push_stop_leave_and_seat): the 44 fps runs in gates 1-3 were a window
	# behind another window, throttled by the desktop compositor.
	_check(p95 <= 22.2, "Frames around the ring lighting and gate sinking (%s): p95 %.2f ms (<= 22.2), max %.2f ms" % [tag, p95, float(sorted[sorted.size() - 1]) if not sorted.is_empty() else 0.0])
	_check(over == 0, "Frames around the ring lighting and gate sinking (%s): %d frame(s) over 22.2 ms" % [tag, over])


# --- the barred things --------------------------------------------------------


func _segment_distance(at: Vector3) -> float:
	var a := Vector2(stand.from_at.x, stand.from_at.z)
	var b := Vector2(stand.ring_at.x, stand.ring_at.z)
	var p := Vector2(at.x, at.z)
	var ab := b - a
	var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return (p - (a + ab * t)).length()


func _barred_checks() -> void:
	var def: Dictionary = game.island.definition
	var nearest_station := 999.0
	var station_name := ""
	for spec: Dictionary in def.stations + def.puzzles:
		if spec.has("at"):
			var arr: Array = spec.at
			var d := _segment_distance(Vector3(float(arr[0]), 0.0, float(arr[2])))
			if d < nearest_station:
				nearest_station = d
				station_name = String(spec.get("id", "?"))
	var nearest_portal := 999.0
	for spec: Dictionary in def.portals:
		if spec.has("at"):
			var arr: Array = spec.at
			nearest_portal = minf(nearest_portal, _segment_distance(Vector3(float(arr[0]), 0.0, float(arr[2]))))
	var nearest_secret := 999.0
	var secret_name := ""
	for spec: Dictionary in def.secrets:
		if spec.has("at"):
			var arr: Array = spec.at
			var d := _segment_distance(Vector3(float(arr[0]), 0.0, float(arr[2])))
			if d < nearest_secret:
				nearest_secret = d
				secret_name = String(spec.get("id", "?"))
	var nearest_gap := 999.0
	for g in root.get_tree().get_nodes_in_group("glide_gaps"):
		nearest_gap = minf(nearest_gap, _segment_distance(g.global_position))
	var nearest_home := 999.0
	if is_instance_valid(game.island.ambient_life):
		var al = game.island.ambient_life
		for list in [al._hare_home, al._bird_home]:
			for h: Vector3 in list:
				nearest_home = minf(nearest_home, _segment_distance(h))
	var hour_at: Vector3 = IslandHour.stand_position(def)
	var d_hour := _segment_distance(hour_at)
	print("ROLL688 barred station=%.1f (%s) portal=%.1f secret=%.1f (%s) glide_gap=%.1f ambient_home=%.1f hourglass=%.1f" % [
		nearest_station, station_name, nearest_portal, nearest_secret, secret_name, nearest_gap, nearest_home, d_hour])
	_check(nearest_station >= 8.0, "The stone's whole trough stays %.1f m from the nearest station/puzzle (%s; rule >= 8)" % [nearest_station, station_name])
	_check(nearest_portal >= 6.0, "The trough stays %.1f m from the nearest portal/arch (rule >= 6)" % nearest_portal)
	_check(nearest_secret >= 10.5, "The trough stays %.1f m from the nearest story prompt (%s; rule >= 10.5)" % [nearest_secret, secret_name])
	_check(nearest_gap >= 6.0, "The trough stays %.1f m from the 686 glide gap (rule >= 6)" % nearest_gap)
	_check(nearest_home >= 4.0, "The trough stays %.1f m from the nearest ambient-life home (rule >= 4)" % nearest_home)
	_check(d_hour >= 4.0, "The trough stays %.1f m from the hourglass bubble (rule >= 4)" % d_hour)


# --- touch, pad-equivalent and reduced motion ---------------------------------


func _input_and_reduced_motion() -> void:
	# Fresh stand, normal motion: the touch thumb pad pushes the stone and holds
	# on its face; the same thumb pad pushes it back to the head.
	await _reload_fresh()
	_check(stand != null and not stand.homed and absf(stand.s) < 0.001 and not stand.lit and stand.gate_fraction() == 0.0,
			"Reload with no flag: the stand is fresh again (stone at the head, ring dark, gate shut)")
	explorer.reduced_motion = false
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + hold_gap + 0.15, 0.0)
	await _seconds(0.2)
	var touch_rec: Dictionary = await _walk_push("touch", 1.0, 1.5, -1.0, false)
	await _seconds(0.3)
	print("ROLL688 touch_push s=%.2f spin=%.2f gap_min=%.2f gap_max=%.2f max_line=%.4f finger=%d thumb=(%.2f,%.2f)" % [
		stand.s, touch_rec.spin, touch_rec.gap_min, touch_rec.gap_max, touch_rec.max_line, explorer.move_finger, explorer.thumb.x, explorer.thumb.y])
	_check(explorer.move_finger == -1 and absf(explorer.thumb.x) < 0.01 and absf(explorer.thumb.y) < 0.01, "Touch push: the thumb pad released cleanly (finger %d, thumb %s)" % [explorer.move_finger, str(explorer.thumb)])
	_check(stand.s > 2.0 and float(touch_rec.spin) > 0.3, "Touch push: the thumb pad rolls the stone (s %.2f, spin %.2f rad)" % [stand.s, touch_rec.spin])
	_check(not _bad_gap(touch_rec) and float(touch_rec.max_line) < 0.01, "Touch push: the child stays on the stone's face, stone on the line (gap %.2f-%.2f m)" % [touch_rec.gap_min, touch_rec.gap_max])
	var s_touch: float = stand.s
	await _place_at(stand.ball_pos().x, stand.ball_pos().z - (hold_gap + 0.15), PI)
	await _seconds(0.2)
	var touch_back: Dictionary = await _walk_push("touch", 1.0, 2.0, -1.0, false)
	await _seconds(0.3)
	print("ROLL688 touch_back from_s=%.2f end_s=%.3f min_s=%.3f gap_min=%.2f" % [s_touch, stand.s, touch_back.min_s, touch_back.gap_min])
	_check(float(touch_back.min_s) <= s_touch - 0.8 and absf(stand.s) < 0.001, "Touch push-back: the thumb pad rolls the stone back to the head (%.2f -> %.2f)" % [s_touch, stand.s])
	_check(float(touch_back.gap_min) >= BALL_GAP - GAP_SLACK, "Touch push-back: the child stays on its face (closest %.2f m)" % touch_back.gap_min)
	# Pad-equivalent partial stick: the forward action at 0.35 (the pad stick
	# feeds the same move vector; 0.35 is inside a partial deflection, 13% travel).
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + hold_gap + 0.15, 0.0)
	await _seconds(0.2)
	var pad_rec: Dictionary = await _walk_push("action", 0.35, 1.2, -1.0, false)
	await _seconds(0.3)
	var pad_speed := _speed_since_touch(pad_rec, 0.0, stand.s)
	print("ROLL688 pad_partial s=%.3f speed=%.2f gap_min=%.2f gap_max=%.2f max_line=%.4f" % [stand.s, pad_speed, pad_rec.gap_min, pad_rec.gap_max, pad_rec.max_line])
	_check(stand.s > 0.4 and stand.s < 2.6, "Pad-equivalent partial stick (0.35): the stone moves at partial push (s %.2f in 1.2 s)" % stand.s)
	_check(pad_speed > 0.3 and pad_speed < 1.9, "Pad-equivalent partial stick: speed %.2f m/s is below the full 2.6 cap" % pad_speed)
	_check(not _bad_gap(pad_rec) and float(pad_rec.max_line) < 0.01 and float(pad_rec.spin) > 0.05, "Pad-equivalent partial push: held on the face, on the line, the stone rolls (gap %.2f-%.2f m)" % [pad_rec.gap_min, pad_rec.gap_max])
	# Normal motion: W push for the reduced-motion comparison; leave, reload ->
	# the stone's resting spot is not kept.
	await _reload_fresh()
	explorer.reduced_motion = false
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + hold_gap + 0.15, 0.0)
	var norm: Dictionary = await _walk_push("key", 1.0, 1.4, -1.0, false)
	await _seconds(0.5)
	var s_norm: float = stand.s
	await _reload_grove()
	_check(absf(stand.s) < 0.001 and not stand.lit and not stand.homed and stand.gate_fraction() == 0.0,
			"Reload before the seat: the stone returns to the trough head (was s %.2f); the save does not keep its resting spot" % s_norm)
	# Reduced motion (W): same travel, the roll is a slide (no spin).
	explorer.reduced_motion = true
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + hold_gap + 0.15, 0.0)
	var calm: Dictionary = await _walk_push("key", 1.0, 1.4, -1.0, false)
	await _seconds(0.5)
	var s_calm: float = stand.s
	print("ROLL688 reduced_motion s_normal=%.3f s_calm=%.3f spin_normal=%.2f spin_calm=%.3f" % [s_norm, s_calm, norm.spin, calm.spin])
	_check(s_calm > 1.0 and absf(s_calm - s_norm) <= 0.45, "Reduced motion: the push and travel are the same (%.2f m vs %.2f m in 1.4 s)" % [s_calm, s_norm])
	_check(float(norm.spin) > 0.3 and float(calm.spin) == 0.0, "Reduced motion: the roll is a slide (spin %.2f -> %.3f rad)" % [norm.spin, calm.spin])
	var v_calm := _steady_speed(calm)
	_check(v_calm > 1.5 and v_calm <= 2.66, "Reduced motion: push speed is still %.2f m/s, capped at 2.6" % v_calm)
	# Reduced motion: seat from here -> the ring lights and the gate opens in one step.
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + hold_gap + 0.15, 0.0)
	var rec: Dictionary = await _walk_push("key", 1.0, 9.0, -1.0, true, 0)
	_check(stand.homed and stand.lit and float(rec.first_lit_d) <= 0.25 and absf(stand.s - 9.0) < 0.001,
			"Reduced motion: the stone seats and the ring lights (%.3f m from the ring at lighting)" % rec.first_lit_d)
	_check(float(rec.gate_at_lit) <= 0.06, "Reduced motion: the gate is still shut at the lit frame (open %.3f)" % rec.gate_at_lit)
	var calm_open_frames := 0
	for i in 4:
		await physics_frame
		calm_open_frames += 1
		if float(stand.gate_fraction()) >= 0.999:
			break
	print("ROLL688 reduced_motion_gate open_frames=%d open=%.2f drop=%.3f layer=%d" % [calm_open_frames, stand.gate_fraction(), gate_closed_y - stand.gate_world_y(), stand.gate_body.collision_layer])
	_check(stand.gate_fraction() >= 0.999 and absf((gate_closed_y - stand.gate_world_y()) - GATE_SINK) < 0.03 and stand.gate_body.collision_layer == 0,
			"Reduced motion: the gate still opens (in one step, %d frame(s)), sunk 1.80 m, passable" % calm_open_frames)
	# Reduced motion on touch: the thumb pad slides the stone to the seat, the
	# ring lights and the gate opens in one step.
	await _reload_fresh()
	explorer.reduced_motion = true
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + hold_gap + 0.15, 0.0)
	var touch_calm: Dictionary = await _walk_push("touch", 1.0, 12.0, -1.0, true, 0)
	await _seconds(0.2)
	print("ROLL688 reduced_touch s=%.2f lit_at=%.2f spin=%.3f gap_min=%.2f gate=%.2f drop=%.3f layer=%d" % [
		stand.s, touch_calm.lit_at, touch_calm.spin, touch_calm.gap_min, stand.gate_fraction(), gate_closed_y - stand.gate_world_y(), stand.gate_body.collision_layer])
	_check(stand.homed and stand.lit and absf(stand.s - 9.0) < 0.001 and float(touch_calm.spin) == 0.0 and float(touch_calm.gap_min) >= BALL_GAP - GAP_SLACK,
			"Reduced motion on touch: the thumb pad slides the stone to the seat (spin %.3f rad, gap %.2f m)" % [touch_calm.spin, touch_calm.gap_min])
	_check(stand.gate_fraction() >= 0.999 and absf((gate_closed_y - stand.gate_world_y()) - GATE_SINK) < 0.03 and stand.gate_body.collision_layer == 0,
			"Reduced motion on touch: the gate opens in one step, sunk 1.80 m, passable")
	# Reduced motion on the pad-equivalent stick: full forward action slides the
	# stone to the seat, the ring lights and the gate opens in one step.
	await _reload_fresh()
	explorer.reduced_motion = true
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + hold_gap + 0.15, 0.0)
	var pad_calm: Dictionary = await _walk_push("action", 1.0, 12.0, -1.0, true, 0)
	await _seconds(0.2)
	print("ROLL688 reduced_pad s=%.2f lit_at=%.2f spin=%.3f gap_min=%.2f gate=%.2f drop=%.3f layer=%d" % [
		stand.s, pad_calm.lit_at, pad_calm.spin, pad_calm.gap_min, stand.gate_fraction(), gate_closed_y - stand.gate_world_y(), stand.gate_body.collision_layer])
	_check(stand.homed and stand.lit and absf(stand.s - 9.0) < 0.001 and float(pad_calm.spin) == 0.0 and float(pad_calm.gap_min) >= BALL_GAP - GAP_SLACK,
			"Reduced motion on the pad stick: the forward action slides the stone to the seat (spin %.3f rad, gap %.2f m)" % [pad_calm.spin, pad_calm.gap_min])
	_check(stand.gate_fraction() >= 0.999 and absf((gate_closed_y - stand.gate_world_y()) - GATE_SINK) < 0.03 and stand.gate_body.collision_layer == 0,
			"Reduced motion on the pad stick: the gate opens in one step, sunk 1.80 m, passable")


func _final_reload_and_stills() -> void:
	explorer.reduced_motion = false
	await _reload_grove()
	_check(stand != null and stand.homed and stand.lit and stand.s >= 8.999 and stand.gate_fraction() >= 0.999,
			"Final reload: the flag from the reduced-motion seat brings back the seated stone, lit ring and open gate")
	_check_lit_gold("Final reload")
	await _wait_save_written()
	var loaded: AdventureSave = AdventureSave.new(game.catalog, game.save_base)
	_check(bool(loaded.story.get(FLAG, false)), "The flag is in the save on disk at the end")
	if stills:
		await _stills_homed()


# --- 693: close-path save checks ------------------------------------------------


## 693: read the newest valid save slot for a base path (no game objects).
func _read_save_disk(base_path: String) -> Dictionary:
	var best_rev := -1
	var best: Variant = null
	var valid := 0
	var tmp := 0
	for slot in 2:
		var p := "%s-%d.json" % [base_path, slot]
		if FileAccess.file_exists(p + ".tmp"):
			tmp += 1
		var raw := FileAccess.get_file_as_string(p)
		if raw.is_empty():
			continue
		var parser := JSON.new()
		if parser.parse(raw) == OK and parser.data is Dictionary:
			valid += 1
			if int(parser.data.get("revision", -1)) > best_rev:
				best_rev = int(parser.data.revision)
				best = parser.data
	var flag := false
	if best != null:
		var story: Variant = best.get("story", [])
		flag = story is Array and FLAG in story
	return {"rev": best_rev, "flag": flag, "valid": valid, "tmp": tmp}


## 693: child process. Modes: early (close 0.2 s after the seat, inside the
## 1.5 s delay), late (close 1.8 s after the seat), idle (close with nothing
## pending), devquit (close through the developer console quit verb 0.2 s after
## the seat). Writes a sidecar with what it saw just before closing.
func _close_child(mode: String) -> void:
	await _settle()
	await _goto_zone("grove")
	stand = root.get_tree().get_first_node_in_group("roll_stands")
	if stand == null:
		return
	if mode == "early" or mode == "late" or mode == "devquit":
		stand._seat()
		await _seconds(0.2 if mode != "late" else 1.8)
	else:
		game.progress.write()
		await _seconds(0.2)
	var before := _read_save_disk(str(game.save_base))
	var f := FileAccess.open(str(game.save_base) + ".child", FileAccess.WRITE)
	if f != null:
		f.store_line("mode=%s" % mode)
		f.store_line("pending_before_close=%s" % str(game.progress.write_pending()))
		f.store_line("flag_before_close=%s" % str(before.flag))
		f.store_line("rev_before_close=%d" % int(before.rev))
		f.store_line("checkpoint=%d" % game.progress.checkpoint)
		f.store_line("dev_console_present=%s" % str(game.developer_console != null))
		f.close()
	print("ROLL693 close_child mode=%s pending=%s flag_disk=%s rev=%d lit_count=%d dev_console=%s" % [
		mode, str(game.progress.write_pending()), str(before.flag), int(before.rev), stand.lit_count, str(game.developer_console != null)])
	if mode == "devquit":
		if game.developer_console != null:
			# The same method the console `quit` verb runs (developer_console.gd).
			game.developer_console._quit_after_audio()
		else:
			print("ROLL693 close_child mode=devquit no developer console (profile is not dev); quitting without flush")
			quit()
	else:
		game.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	await _seconds(3.0)


## 693: run each close child in its own process and read the save from disk.
func _close_path_checks() -> void:
	var child_base: String = str(game.save_base) + "-close"
	for mode in ["early", "late", "idle", "devquit"]:
		for suffix in ["-0.json", "-1.json", "-0.json.tmp", "-1.json.tmp", ".child"]:
			DirAccess.remove_absolute("%s%s" % [child_base, suffix])
		var prev_env := OS.get_environment("STARLIGHT_QA_SAVE_BASE")
		OS.set_environment("STARLIGHT_QA_SAVE_BASE", child_base)
		var args: Array = ["--headless"]
		if mode == "devquit":
			args.append("--dev")
		args.append_array(["--audio-driver", "Dummy", "--qa-no-focus-pause",
			"--path", ProjectSettings.globalize_path("res://"),
			"--script", "res://tools/qa/qa_roll_stand.gd",
			"--", "--qa-roll-close-child=%s" % mode])
		var pid := OS.create_process(OS.get_executable_path(), args)
		OS.set_environment("STARLIGHT_QA_SAVE_BASE", prev_env)
		var until := Time.get_ticks_msec() + 90000
		while pid > 0 and OS.is_process_running(pid) and Time.get_ticks_msec() < until:
			await _seconds(0.1)
		var exited := pid > 0 and not OS.is_process_running(pid)
		var code := OS.get_process_exit_code(pid) if exited else -1
		if not exited and pid > 0:
			OS.kill(pid)
		var side: Dictionary = {}
		for line in FileAccess.get_file_as_string(child_base + ".child").split("\n", false):
			var kv := line.split("=", true, 1)
			if kv.size() == 2:
				side[kv[0]] = kv[1]
		var disk := _read_save_disk(child_base)
		print("ROLL693 close_path mode=%s child_exit=%d side=%s disk_rev=%d disk_flag=%s valid=%d tmp=%d" % [
			mode, code, str(side), int(disk.rev), str(disk.flag), int(disk.valid), int(disk.tmp)])
		match mode:
			"early":
				_check(code == 0 and String(side.get("pending_before_close", "")) == "true" and String(side.get("flag_before_close", "")) == "false",
					"Close inside the 1.5 s delay: the child closed with a write pending and the flag not yet on disk (exit %d)" % code)
				_check(bool(disk.flag) and int(disk.valid) >= 1 and int(disk.tmp) == 0,
					"Close inside the 1.5 s delay: the pending flag is on disk after the close (fresh process read, rev %d)" % int(disk.rev))
			"late":
				_check(code == 0 and String(side.get("flag_before_close", "")) == "true" and bool(disk.flag) and int(disk.tmp) == 0,
					"Close after the 1.5 s delay: the timer had written the flag and it is on disk (rev %d)" % int(disk.rev))
			"idle":
				_check(code == 0 and bool(disk.flag) == false and int(disk.rev) == int(String(side.get("checkpoint", "-1"))),
					"Close with nothing pending: no extra write (disk rev %d, child checkpoint %s)" % [int(disk.rev), String(side.get("checkpoint", "?"))])
			"devquit":
				_check(code == 0 and String(side.get("dev_console_present", "")) == "true" and String(side.get("pending_before_close", "")) == "true" and bool(disk.flag) and int(disk.tmp) == 0,
					"Developer console quit inside the 1.5 s delay: the pending flag is on disk after the quit (rev %d)" % int(disk.rev))
		for suffix in ["-0.json", "-1.json", "-0.json.tmp", "-1.json.tmp", ".child"]:
			DirAccess.remove_absolute("%s%s" % [child_base, suffix])


# --- stills -------------------------------------------------------------------


func _stills_open() -> void:
	game.island.hour.apply_hour(hour, false)
	await _seconds(0.5)
	# 01: from the trail-side arrival spot (see TRAIL_ARRIVAL), facing along the
	# trough: the stone at the head and the dark ring 9 m further are both in view.
	var mid: Vector3 = stand.from_at.lerp(stand.ring_at, 0.35) + Vector3(0.0, 0.35, 0.0)
	await _place_at(TRAIL_ARRIVAL.x, TRAIL_ARRIVAL.z, 0.0)
	_aim_shot_at(mid)
	await _frames(30)
	await _snap("690a-%s-01-trail-arrival" % hour)
	# 02: the dark ring from 2.6 m on the ring side (same spot as the lit shot 05).
	await _place_at(stand.ring_at.x, stand.ring_at.z + 2.6, 0.0)
	_aim_shot_at(stand.ring_at + Vector3(0.0, 0.25, 0.0))
	await _frames(20)
	await _snap("690a-%s-02-ring-unlit" % hour)


func _stills_homed() -> void:
	game.island.hour.apply_hour(hour, false)
	await _seconds(0.5)
	var mid: Vector3 = stand.from_at.lerp(stand.ring_at, 0.35) + Vector3(0.0, 0.35, 0.0)
	# 03: the same trail-side arrival spot with the ball at the ring and the ring lit.
	await _place_at(TRAIL_ARRIVAL.x, TRAIL_ARRIVAL.z, 0.0)
	_aim_shot_at(mid)
	await _frames(30)
	await _snap("690a-%s-03-trail-seated" % hour)
	# 04: walked in from the trail, 7 m from the trough mid.
	var from_trail := Vector3(mid.x, 0.0, mid.z) - Vector3(TRAIL_ARRIVAL.x, 0.0, TRAIL_ARRIVAL.z)
	from_trail = from_trail.normalized()
	var walk_to: Vector3 = Vector3(mid.x, 0.0, mid.z) + from_trail * 7.0
	await _place_at(walk_to.x, walk_to.z, 0.0)
	_aim_shot_at(Vector3(stand.ring_at.x, stand.ring_at.y + 0.6, stand.ring_at.z))
	await _frames(20)
	await _snap("690a-%s-04-walkin-seated" % hour)
	# 05: the lit ring from the same spot as 02.
	await _place_at(stand.ring_at.x, stand.ring_at.z + 2.6, 0.0)
	_aim_shot_at(stand.ring_at + Vector3(0.0, 0.25, 0.0))
	await _frames(20)
	await _snap("690a-%s-05-ring-lit" % hour)
	# 06 (690a): the open nook from the doorway with the normal chase camera
	# behind the child, aimed at the pedestal: pedestal, gold seed and floor
	# ring in view (the back-half awning leaves the front open to the camera).
	var nk: Vector3 = stand.nook_centre()
	var nr: Vector3 = stand.nook_to_ring()
	var at := nk + nr * 1.15
	await _place_at(at.x, at.z, 0.0)
	_aim_shot_at(Vector3(nk.x, nk.y + 0.30, nk.z))
	await _frames(24)
	await _snap("690a-%s-06-chase-doorway" % hour)
	# 07: the same open nook first person from 1.7 m in front of it.
	var at1 := nk + nr * 1.7
	await _place_at(at1.x, at1.z, 0.0)
	explorer.toggle_view()
	_aim_shot_at(Vector3(nk.x, nk.y + 0.45, nk.z))
	await _frames(20)
	_aim_shot_at(Vector3(nk.x, nk.y + 0.45, nk.z))
	await _frames(4)
	await _snap("690a-%s-07-nook-open" % hour)
	explorer.toggle_view()
	await _frames(6)


# --- cost (windowed only: draws, primitives, tick microseconds) ---------------


func _frame_cost(n: int) -> Array:
	var draws := 0.0
	var prims := 0.0
	for i in n:
		await RenderingServer.frame_post_draw
		draws += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prims += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	return [draws / float(n), prims / float(n)]


func _bench(batches: int, n: int) -> Dictionary:
	var means: Array = []
	var worst := 99999.0
	var best_mean := 99999.0
	for b in batches:
		var r: Dictionary = stand.bench_tick(1.0 / 60.0, explorer, n)
		means.append(float(r.mean))
		best_mean = minf(best_mean, float(r.mean))
		worst = minf(worst, float(r.worst))
	return {"means": means, "best_mean": best_mean, "best_worst": worst, "n": n}


func _cost_checks() -> void:
	await _prime_sampling()
	# Same camera for both readings: the child on the path north of the trough
	# head, looking down the trough to the ring. Stand visible, then hidden.
	await _place_at(stand.from_at.x, stand.from_at.z + 2.6, 0.0)
	explorer.look_pitch = -0.10
	game.hud.visible = false
	await _frames(40)
	# The rest of the scene breathes (ambient life, sparkles), so the same view is
	# read as pairs: stand on for 4 frames, stand off for 4 frames, 12 pairs.
	var add_draws := 0.0
	var add_prims := 0.0
	for k in 12:
		stand.visible = true
		for i in 4:
			await RenderingServer.frame_post_draw
		var on: Array = await _frame_cost(1)
		stand.visible = false
		for i in 4:
			await RenderingServer.frame_post_draw
		var off: Array = await _frame_cost(1)
		add_draws += float(on[0]) - float(off[0])
		add_prims += float(on[1]) - float(off[1])
	stand.visible = true
	await RenderingServer.frame_post_draw
	add_draws /= 12.0
	add_prims /= 12.0
	print("COST688 view pairs=12 add_draws=%.2f add_prims=%.1f (stand on minus off, same camera)" % [add_draws, add_prims])
	_check(add_draws <= 10.5, "Same view: the stand adds %.2f draw calls (budget +<= 10)" % add_draws)
	_check(add_prims <= 2000.0, "Same view: the stand adds %.1f primitives (budget +<= 2,000)" % add_prims)
	# Tick cost: the stand's own tick at the fixed 1/60 s physics delta, called
	# in real time with no frame waits between calls; 3 batches and the best
	# batch mean is the true cost. 690d: 20000 calls per batch (about 40 ms),
	# because 1000 calls (about 2 ms) read inside 1.52 us against outside 1.77
	# us in one trial: too close to mean anything. The tick is 1-3 us, so this
	# check is a range check for stand work outside 25 m; the bench prints the
	# batch means and the spread so the gap can be judged from the numbers.
	await _place_at(8.0, 24.0, 0.0)
	await _frames(6)
	var out: Dictionary = _bench(3, 20000)
	await _place_at(stand.from_at.x, stand.from_at.z + 2.6, 0.0)
	await _frames(6)
	var ins: Dictionary = _bench(3, 20000)
	print("COST688 tick outside_batches=[%.2f,%.2f,%.2f] outside_mean_us=%.2f outside_worst_us=%.2f inside_batches=[%.2f,%.2f,%.2f] inside_mean_us=%.2f inside_worst_us=%.2f" % [
		float(out.means[0]), float(out.means[1]), float(out.means[2]), float(out.best_mean), float(out.best_worst),
		float(ins.means[0]), float(ins.means[1]), float(ins.means[2]), float(ins.best_mean), float(ins.best_worst)])
	_check(int(ins.n) == 20000 and float(ins.best_mean) <= 50.0, "Tick inside 25 m: best-batch mean %.2f us, worst %.2f us (budget mean <= 50 us)" % [float(ins.best_mean), float(ins.best_worst)])
	_check(int(out.n) == 20000 and float(out.best_mean) <= 8.0, "Tick outside 25 m: best-batch mean %.2f us, worst %.2f us (range check only, no stand work)" % [float(out.best_mean), float(out.best_worst)])
	_check(float(out.best_mean) < float(ins.best_mean), "Tick work happens only within 25 m (outside %.2f us < inside %.2f us)" % [float(out.best_mean), float(ins.best_mean)])
	game.hud.visible = true
