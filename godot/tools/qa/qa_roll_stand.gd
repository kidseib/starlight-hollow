extends "res://tools/qa/qa_base.gd"

## Piece 688: the Grove push-roll stand, driven through the real movement keys
## (W). No roll function is called: the child walks into the stone.
##
## The probe touches no new class or constant by name (the stand is read from
## the "roll_stands" group), so on a tree without the piece it fails at the
## first stand check for the right reason.
##
## Env:
##   STARLIGHT_QA_ROLL_STILLS=1  four stills at STARLIGHT_QA_HOUR into the out dir
##   STARLIGHT_QA_HOUR           green-noon (default) | dusk
## Prints measured lines with the tag ROLL688 / COST688.

const FLAG := "roll-grove"
const BALL_GAP := 0.88

var stand = null
var stills := false
var hour := "green-noon"
var gate_closed_y := 0.0


func _scenario() -> void:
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
	# --- the stand as built
	_check(stand.get_node_or_null("Ball") != null and stand.get_node_or_null("Ring") != null \
			and stand.get_node_or_null("Nook/Gate") != null and stand.get_node_or_null("Nook") != null,
			"The stand has its Ball, Ring, Gate and Nook")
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
	_check_trough_clear()
	if stills:
		await _stills_open()
	if DisplayServer.get_name() != "headless":
		await _cost_checks()
	await _wrong_side_and_nook_closed()
	await _push_stop_leave_and_seat()
	# --- the save
	_check(bool(game.progress.story.get(FLAG, false)), "Seating writes story[%s] = true" % FLAG)
	var loaded: AdventureSave = AdventureSave.new(game.catalog, game.save_base)
	_check(bool(loaded.story.get(FLAG, false)), "A save read back from disk keeps story[%s]" % FLAG)
	await _reload_grove()
	_check(stand != null and stand.homed and stand.lit and stand.s >= 8.999 and stand.gate_fraction() >= 0.999 \
			and stand.ring_distance() < 0.05 and stand.gate_body.collision_layer == 0,
			"Reload with the flag: stone seated at the ring, ring lit, gate open and passable")
	_barred_checks()
	await _reduced_motion_checks()
	await _final_reload_and_stills()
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


func _goto_zone(zone: String) -> bool:
	game._load_island(zone)
	await _seconds(0.4)
	var until := Time.get_ticks_msec() + 30000
	var steady := 0
	while Time.get_ticks_msec() < until:
		var now := Time.get_ticks_msec()
		var ready: bool = is_instance_valid(game.island) and game.island.id == zone \
			and explorer.active and not bool(game.warmup_running) and not bool(game.travel_queued) \
			and game.find_child("LoadingSplash", true, false) == null
		if ready:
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


func _reload_grove() -> void:
	game._load_island("grove")
	await _seconds(0.4)
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == "grove" and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(0.6)
	_force_play()
	stand = root.get_tree().get_first_node_in_group("roll_stands")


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


func _steady_speed(rec: Dictionary) -> float:
	## Speed between the 0.5 m and 2.5 m marks: 2 m of travel over wall-clock time.
	## Speed from the start of the hold to the farthest mark crossed (0.5, 2.5, 4.5 m).
	var mark := -1.0
	var at := -1.0
	if float(rec.t45) >= 0.0:
		mark = 4.5
		at = float(rec.t45)
	elif float(rec.t25) >= 0.0:
		mark = 2.5
		at = float(rec.t25)
	elif float(rec.t05) >= 0.0:
		mark = 0.5
		at = float(rec.t05)
	if mark < 0.0 or at <= 0.0 or mark <= float(rec.s_start):
		return -1.0
	return (mark - float(rec.s_start)) / (at / 1000.0)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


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
		"s_start": 0.0, "first_move_at": -1.0, "seconds": 0.0, "t05": -1.0, "t25": -1.0, "t45": -1.0,
	}


## Hold W and record the ball every frame. stop_s >= 0 stops when s reaches it;
## stop_lit stops on the first lit frame; after_lit frames run on after lighting.
func _walk_push(seconds: float, stop_s: float, stop_lit: bool, after_lit: int = 0, render: bool = false) -> Dictionary:
	var rec := _new_rec()
	var t0 := Time.get_ticks_msec()
	var prev_t := Time.get_ticks_usec()
	var prev_s: float = stand.s
	rec.s_start = prev_s
	_key(KEY_W, true)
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
		var rel_ms := float(Time.get_ticks_msec() - t0)
		if float(rec.t05) < 0.0 and s_now >= 0.5:
			rec.t05 = rel_ms
		if float(rec.t25) < 0.0 and s_now >= 2.5:
			rec.t25 = rel_ms
		if float(rec.t45) < 0.0 and s_now >= 4.5:
			rec.t45 = rel_ms
		rec.frame_ms.append(ms)
		if absf(s_now) > 0.001:
			rec.spin = maxf(rec.spin, stand.ball.rotation.length())
		var gap := _flat(explorer.global_position, stand.ball_pos())
		if gap < 1.02:
			rec.gap_min = minf(rec.gap_min, gap)
			rec.gap_max = maxf(rec.gap_max, gap)
		var d: float = stand.ring_distance()
		if bool(stand.lit):
			if float(rec.lit_at) < 0.0:
				rec.lit_at = float(Time.get_ticks_msec() - t0) / 1000.0
				rec.lit_frame = int(rec.frames) - 1
				rec.first_lit_d = d
				rec.gate_at_lit = float(stand.gate_fraction())
			elif d > 0.30:
				rec.lit_while_far = true
		if stop_lit and float(rec.lit_at) >= 0.0 and int(rec.frames) - int(rec.lit_frame) >= after_lit:
			break
		if stop_s >= 0.0 and s_now >= stop_s:
			break
	_key(KEY_W, false)
	rec.seconds = float(Time.get_ticks_msec() - t0) / 1000.0
	return rec


# --- the site: clear of other colliders ---------------------------------------


func _check_trough_clear() -> void:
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
	for hit in space.intersect_shape(q, 32):
		var c = hit.collider
		if c == null or c.name == "Walkable_col" or not (c is Node3D):
			continue
		if stand.is_ancestor_of(c):
			continue
		n += 1
	_check(n == 0, "Clear trough corridor (1.8 x 9.4 m, layer 1): %d colliders besides the ground and the stand" % n)
	var nk: Vector3 = stand.nook_centre()
	var nbox := BoxShape3D.new()
	nbox.size = Vector3(1.7, 2.2, 1.7)
	var nq := PhysicsShapeQueryParameters3D.new()
	nq.shape = nbox
	nq.transform = Transform3D(Basis(), Vector3(nk.x, nk.y + 1.2, nk.z))
	nq.collision_mask = 1
	nq.collide_with_bodies = true
	var nn := 0
	for hit in space.intersect_shape(nq, 32):
		var c = hit.collider
		if c == null or c.name == "Walkable_col" or not (c is Node3D):
			continue
		if stand.is_ancestor_of(c):
			continue
		nn += 1
	_check(nn == 0, "Clear nook interior (1.7 x 1.7 m, layer 1): %d colliders besides the ground and the stand" % nn)


# --- wrong side, and the closed gate ------------------------------------------


func _wrong_side_and_nook_closed() -> void:
	# Walk into the stone from the ring side: it must not go past the trough head
	# nor leave the line.
	var ball0: Vector3 = stand.ball_pos()
	await _place_at(ball0.x, ball0.z - 1.15, PI)
	var rec: Dictionary = await _walk_push(1.4, -1.0, false)
	await _seconds(0.4)
	print("ROLL688 wrong_side min_s=%.3f end_s=%.3f max_line=%.4f gap_min=%.2f" % [rec.min_s, stand.s, rec.max_line, rec.gap_min])
	_check(float(rec.min_s) >= -0.001 and absf(stand.s) < 0.001, "Wrong-side push: the stone stays at the trough head (min s %.3f, end s %.3f)" % [rec.min_s, stand.s])
	_check(float(rec.max_line) < 0.01, "Wrong-side push: the stone stays on the trough line (max %.4f m off)" % rec.max_line)
	_check(float(rec.gap_min) >= BALL_GAP - 0.06 and float(rec.gap_min) < 1.0, "Wrong-side push: the child is held at the stone's face, not through it (closest %.2f m)" % rec.gap_min)
	_check(not stand.lit and stand.gate_fraction() == 0.0, "Wrong-side push: the ring stays dark and the gate stays shut")
	# The closed gate: walk straight at the nook from the ring side.
	var nk: Vector3 = stand.nook_centre()
	await _place_at(nk.x + 2.0, nk.z, PI * 0.5)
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
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + 1.15, 0.0)
	var first: Dictionary = await _walk_push(6.0, 3.0, false)
	_key(KEY_W, false)
	var v_first := _steady_speed(first)
	print("ROLL688 push_a first_move_at=%.2f s end_s=%.2f steady_speed=%.2f max_line=%.4f gap_min=%.2f gap_max=%.2f spin=%.2f t05=%.0f t25=%.0f" % [
		first.first_move_at, stand.s, v_first, first.max_line, first.gap_min, first.gap_max, first.spin, first.t05, first.t25])
	_check(float(first.first_move_at) >= 0.0 and float(first.first_move_at) < 1.0, "Walk-in push: the stone moves on touch (first move at %.2f s)" % first.first_move_at)
	_check(v_first > 1.5 and v_first <= 2.66, "Push speed %.2f m/s (max 2.6)" % v_first)
	_check(float(first.max_line) < 0.01, "The stone follows the trough line (max %.4f m off)" % first.max_line)
	_check(float(first.spin) > 0.3, "The stone rolls (turn %.2f rad while it travels)" % first.spin)
	_check(float(first.gap_min) >= BALL_GAP - 0.06 and float(first.gap_max) <= 1.05, "While pushing, the child stays on the stone's back face (gap %.2f-%.2f m)" % [first.gap_min, first.gap_max])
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
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + 1.15, 0.0)
	var windowed := DisplayServer.get_name() != "headless"
	var rec: Dictionary = await _walk_push(9.0, -1.0, true, 45, windowed)
	var v_seat := _steady_speed(rec)
	print("ROLL688 seat lit_at=%.2f s first_lit_d=%.3f gate_at_lit=%.3f lit_while_far=%s gap_min=%.2f gap_max=%.2f end_s=%.3f steady_speed=%.2f t45=%.0f" % [
		rec.lit_at, rec.first_lit_d, rec.gate_at_lit, str(rec.lit_while_far), rec.gap_min, rec.gap_max, stand.s, v_seat, rec.t45])
	_check(float(rec.gap_min) >= BALL_GAP - 0.06 and float(rec.gap_max) <= 1.05, "While pushing to the ring, the child stays on the stone's back face (gap %.2f-%.2f m)" % [rec.gap_min, rec.gap_max])
	_check(float(rec.lit_at) >= 0.0 and stand.homed and stand.lit, "At the ring: the stone seats and the ring lights (at %.2f s)" % rec.lit_at)
	_check(not bool(rec.lit_while_far), "The ring lights only when the stone is seated")
	_check(float(rec.first_lit_d) <= 0.25, "Measured by distance: %.3f m from the ring centre when it lights (<= 0.25)" % rec.first_lit_d)
	_check(float(rec.gate_at_lit) <= 0.06, "The gate has not moved when the ring lights (open %.3f)" % rec.gate_at_lit)
	_check(absf(stand.s - 9.0) < 0.001 and stand.ring_distance() < 0.01, "The stone comes to rest in the ring (ring distance %.3f m)" % stand.ring_distance())
	_check(int(stand.lit_count) == 1, "The seat happens once (lit %d time)" % int(stand.lit_count))
	# The gate after the ring: time, drop, and the collision going off.
	var lit_msec: int = int(stand.lit_msec)
	var gate_msec: int = int(stand.gate_start_msec)
	_check(lit_msec > 0 and gate_msec >= lit_msec, "The gate starts only after the ring lights (lit %d ms, gate %d ms)" % [lit_msec, gate_msec])
	var open_ms := -1.0
	var t_open := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t_open < 2500:
		await physics_frame
		if float(stand.gate_fraction()) >= 0.999:
			open_ms = float(Time.get_ticks_msec() - lit_msec)
			break
	var drop: float = gate_closed_y - float(stand.gate_world_y())
	print("ROLL688 gate open_ms=%d drop=%.3f layer=%d" % [int(open_ms), drop, stand.gate_body.collision_layer])
	_check(open_ms > 600 and open_ms < 1200, "The gate sinks over about 0.9 s after the ring lights (measured %d ms)" % int(open_ms))
	_check(absf(drop - 1.65) < 0.03, "The gate sinks %.3f m (chosen 1.65 m)" % drop)
	_check(stand.gate_body.collision_layer == 0, "The open gate no longer blocks the nook")
	# Frame timing around the lighting and the sinking (windowed only; clean run).
	if windowed and not rec.frame_ms.is_empty():
		_frame_report("seat", rec)
	# The open nook: she walks in, and the nook has something in it.
	var nk: Vector3 = stand.nook_centre()
	_check(stand.nook_gold != null and stand.nook_gold.visible, "The nook is not empty: it has its warm gold floor ring and seed on the pedestal")
	await _place_at(nk.x + 1.6, nk.z, PI * 0.5)
	var closest := 99.0
	_key(KEY_W, true)
	for i in 72:
		await physics_frame
		closest = minf(closest, _flat(explorer.global_position, nk))
	_key(KEY_W, false)
	await _seconds(0.3)
	print("ROLL688 nook_open closest_to_nook=%.2f" % closest)
	_check(closest < 0.85, "Open gate: the child walks into the nook (reaches %.2f m from its centre)" % closest)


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
	print("COST688 frames_%s frames=%d before_mean_ms=%.2f lit_frame_ms=%.2f after_mean_ms=%.2f p95_ms=%.2f max_ms=%.2f over_22_2=%d" % [
		tag, ms.size(), pre, lit_ms, post, p95, float(sorted[sorted.size() - 1]) if not sorted.is_empty() else 0.0, over])
	_check(p95 <= 22.2, "Frames around the ring lighting and gate sinking (%s): p95 %.2f ms (<= 22.2), max %.2f ms" % [tag, p95, float(sorted[sorted.size() - 1])])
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


# --- reduced motion and the save rule ----------------------------------------


func _reduced_motion_checks() -> void:
	# Rebuild the Grove stand without the flag: it must start at the trough head.
	game.progress.story.erase(FLAG)
	game.progress.write()
	await _reload_grove()
	_check(stand != null and not stand.homed and absf(stand.s) < 0.001 and not stand.lit and stand.gate_fraction() == 0.0,
			"Reload with no flag: the stand is fresh again (stone at the head, ring dark, gate shut)")
	# Normal motion: push 1.4 s, note the roll, leave, reload -> the stone's spot is not kept.
	explorer.reduced_motion = false
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + 1.15, 0.0)
	var norm: Dictionary = await _walk_push(1.4, -1.0, false)
	await _seconds(0.5)
	var s_norm: float = stand.s
	await _reload_grove()
	_check(absf(stand.s) < 0.001 and not stand.lit and not stand.homed and stand.gate_fraction() == 0.0,
			"Reload before the seat: the stone returns to the trough head (was s %.2f); the save does not keep its resting spot" % s_norm)
	# Reduced motion: same push, the roll is a slide (no spin).
	explorer.reduced_motion = true
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + 1.15, 0.0)
	var calm: Dictionary = await _walk_push(1.4, -1.0, false)
	await _seconds(0.5)
	var s_calm: float = stand.s
	print("ROLL688 reduced_motion s_normal=%.3f s_calm=%.3f spin_normal=%.2f spin_calm=%.3f" % [
		s_norm, s_calm, norm.spin, calm.spin])
	_check(s_calm > 1.0 and absf(s_calm - s_norm) <= 0.45, "Reduced motion: the push and travel are the same (%.2f m vs %.2f m in 1.4 s)" % [s_calm, s_norm])
	_check(float(norm.spin) > 0.3 and float(calm.spin) == 0.0, "Reduced motion: the roll is a slide (spin %.2f -> %.3f rad)" % [norm.spin, calm.spin])
	var v_calm := _steady_speed(calm)
	_check(v_calm > 1.5 and v_calm <= 2.66, "Reduced motion: push speed is still %.2f m/s, capped at 2.6" % v_calm)
	# Reduced motion: seat from here -> the ring lights and the gate opens in one step.
	await _place_at(stand.ball_pos().x, stand.ball_pos().z + 1.15, 0.0)
	var rec: Dictionary = await _walk_push(9.0, -1.0, true, 0)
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
	_check(stand.gate_fraction() >= 0.999 and absf((gate_closed_y - stand.gate_world_y()) - 1.65) < 0.03 and stand.gate_body.collision_layer == 0,
			"Reduced motion: the gate still opens (in one step, %d frame(s)), sunk 1.65 m, passable" % calm_open_frames)


func _final_reload_and_stills() -> void:
	explorer.reduced_motion = false
	await _reload_grove()
	_check(stand != null and stand.homed and stand.lit and stand.s >= 8.999 and stand.gate_fraction() >= 0.999,
			"Final reload: the flag from the reduced-motion seat brings back the seated stone, lit ring and open gate")
	var loaded: AdventureSave = AdventureSave.new(game.catalog, game.save_base)
	_check(bool(loaded.story.get(FLAG, false)), "The flag is in the save on disk at the end")
	if stills:
		await _stills_homed()


# --- stills -------------------------------------------------------------------


func _stills_open() -> void:
	game.island.hour.apply_hour(hour, false)
	await _seconds(0.5)
	await _place_at(stand.from_at.x, stand.from_at.z + 3.4, 0.0)
	explorer.look_pitch = -0.08
	await _frames(30)
	await _snap("688-%s-01-trough-from-path" % hour)
	explorer.look_pitch = -0.10


func _stills_homed() -> void:
	game.island.hour.apply_hour(hour, false)
	await _seconds(0.5)
	var ball: Vector3 = stand.ball_pos()
	# From the path behind the trough: the seated stone, the lit ring, the nook.
	await _place_at(stand.from_at.x, stand.from_at.z + 2.6, 0.0)
	explorer.look_pitch = -0.10
	await _frames(30)
	await _snap("688-%s-02-stone-at-ring" % hour)
	# Close on the ring and the seated stone.
	await _place_at(ball.x, ball.z + 3.4, 0.0)
	explorer.look_pitch = -0.24
	_aim_shot_at(ball)
	await _frames(20)
	await _snap("688-%s-03-ring-lit" % hour)
	# The open gate and the nook.
	var nk: Vector3 = stand.nook_centre()
	await _place_at(nk.x + 2.1, nk.z, PI * 0.5)
	explorer.look_pitch = -0.12
	_aim_shot_at(Vector3(nk.x, nk.y + 0.7, nk.z))
	await _frames(20)
	await _snap("688-%s-04-gate-open-nook" % hour)


# --- cost (windowed only: draws, primitives, tick microseconds) ---------------


func _frame_cost(n: int) -> Array:
	var draws := 0.0
	var prims := 0.0
	for i in n:
		await RenderingServer.frame_post_draw
		draws += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prims += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	return [draws / float(n), prims / float(n)]


func _cost_checks() -> void:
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
	# Tick cost: outside 25 m (no work) and inside 25 m with the stand live.
	await _place_at(8.0, 24.0, 0.0)
	await _frames(6)
	stand.reset_tick_cost()
	await _frames(90)
	var out: Dictionary = stand.tick_cost()
	await _place_at(stand.from_at.x, stand.from_at.z + 2.6, 0.0)
	await _frames(6)
	stand.reset_tick_cost()
	await _frames(90)
	var ins: Dictionary = stand.tick_cost()
	print("COST688 tick outside_n=%d outside_mean_us=%.2f outside_worst_us=%.2f inside_n=%d inside_mean_us=%.2f inside_worst_us=%.2f" % [
		int(out.n), float(out.mean), float(out.worst), int(ins.n), float(ins.mean), float(ins.worst)])
	_check(int(ins.n) > 0 and float(ins.mean) <= 50.0, "Tick inside 25 m: mean %.2f us, worst %.2f us (budget mean <= 50 us)" % [float(ins.mean), float(ins.worst)])
	_check(int(out.n) > 0 and float(out.mean) <= 8.0, "Tick outside 25 m: mean %.2f us, worst %.2f us (range check only, no stand work)" % [float(out.mean), float(out.worst)])
	_check(float(out.mean) < float(ins.mean), "Tick work happens only within 25 m (outside %.2f us < inside %.2f us)" % [float(out.mean), float(ins.mean)])
	game.hud.visible = true
