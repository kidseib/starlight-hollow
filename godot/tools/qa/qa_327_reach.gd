extends "res://tools/qa/qa_base.gd"

## Piece 327: walk every FunPass pickup and every FoundSecret find the way a child
## does — stand on the ground near the path, face it with the look input, hold
## forward, and either walk into it (pickup) or stop when the hold prompt shows
## and hold the hand (find). Elevated pickups (base 1.60 m above their ground)
## must ignore the walk-in and answer the aimed zap instead.
##
##   <godot> --headless --audio-driver Dummy --qa-no-focus-pause --path godot \
##     --script res://tools/qa/qa_327_reach.gd -- <out-dir> [--zone=<id>]
##
## The out-dir gets `327-reach.csv`, one machine-readable row per item. The log
## gets one REACH327_ITEM line per item, a PASS/FAIL line per item, and the
## summary line `REACH327_SUMMARY taken=<X>/<Y> failures=<Z>`.

const PICKUP_ZONES := ["meadow", "grove", "words"]
const FIND_ZONES := ["meadow", "words", "falls", "peaks", "cove"]
const WALK_SPEED_SETTLE := 6
const MAX_PICKUP_FRAMES := 300
const MAX_FIND_FRAMES := 420
const MAX_HOLD_FRAMES := 180
## 329: after a walk-in take the child keeps walking this long, so a portal
## near the pickup has time to fire inside the pop if its placement is bad.
## The pop hides about 18 frames after the take; the old broken placements
## fired travel 5-7 frames after the take.
const POST_TAKE_FRAMES := 48
## Full pop rise is about 0.900 m; cut pops measured 0.373-0.654 m.
const FULL_POP_RISE := 0.85
## 627c: HUD prompt read for the hold finds. On a loaded machine the HUD text
## can trail the world prompt: the 627 smoke read hud='' on items whose every
## other field matched the passing run. The probe now waits for the HUD text to
## be non-empty and the same on this many consecutive physics frames (cap the
## wait) before it is read. Probe wait only; no bar changes.
const HUD_TEXT_STABLE_FRAMES := 3
const HUD_TEXT_WAIT_FRAMES := 40

var rows: Array = []
var taken_count := 0
var total_items := 0
var item_failures := 0
var zone_filter := ""
var table_path := ""
var hud_text_reads := 0
var hud_text_trailed := 0
var hud_text_waited_frames := 0


## 627c: wait for the HUD prompt text to be non-empty and stable, then return it.
## `at_prompt` is the HUD text recorded on the prompt frame (the read the old
## code used); it is logged, not used. The helper reads on the next physics
## frame and loops until the same non-empty text has been read on
## HUD_TEXT_STABLE_FRAMES consecutive physics frames (cap HUD_TEXT_WAIT_FRAMES)
## and returns the last text read. It only waits for the text; the item bar
## (non-empty prompt and non-empty hud text) is the same as before.
func _read_hud_prompt(at_prompt: String = "-") -> String:
	hud_text_reads += 1
	if at_prompt != "-" and at_prompt.is_empty():
		hud_text_trailed += 1
	var last := ""
	var same := 0
	var first_now := ""
	var waited := 0
	while true:
		await physics_frame
		waited += 1
		var now := ""
		if is_instance_valid(game.hud):
			now = str(game.hud.prompt_text)
		if waited == 1:
			first_now = now
		if now.is_empty():
			same = 0
		elif now == last:
			same += 1
		else:
			same = 1
		last = now
		if not last.is_empty() and same >= HUD_TEXT_STABLE_FRAMES:
			break
		if waited >= HUD_TEXT_WAIT_FRAMES:
			break
	hud_text_waited_frames += waited
	if at_prompt != "-":
		print("REACH327_HUD_READ at_prompt='%s' first='%s' text='%s' waited=%d frames stable=%d" % [at_prompt, first_now, last, waited, HUD_TEXT_STABLE_FRAMES])
	return last


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	for arg in OS.get_cmdline_user_args():
		if String(arg).begins_with("--zone="):
			zone_filter = String(arg).trim_prefix("--zone=")
	table_path = out_dir.path_join("327-reach.csv")
	await _wait_control()
	_ensure_playing()
	game.progress.story["opening-lantern-ask"] = false
	game.progress.story["star-lantern-lit"] = true
	game.progress.story["star-wick"] = true
	# 329: open the Hollow arch too, so a pickup near it is walked into a live
	# portal trigger and not into a locked one that can never fire.
	game.progress.wishes = 1
	game.progress.write()
	await _seconds(0.4)
	_unlock_all()
	for zone: String in PICKUP_ZONES:
		if not zone_filter.is_empty() and zone != zone_filter:
			continue
		await _zone_pickups(zone)
	for zone: String in FIND_ZONES:
		if not zone_filter.is_empty() and zone != zone_filter:
			continue
		await _zone_finds(zone)
	_write_table()
	print("REACH327_HUD reads=%d trailed_at_prompt=%d waited_frames=%d stable=%d cap=%d" % [hud_text_reads, hud_text_trailed, hud_text_waited_frames, HUD_TEXT_STABLE_FRAMES, HUD_TEXT_WAIT_FRAMES])
	print("REACH327_SUMMARY taken=%d/%d failures=%d" % [taken_count, total_items, item_failures])
	_check(item_failures == 0 and taken_count == total_items,
		"REACH327 summary: %d/%d taken, %d failures" % [taken_count, total_items, item_failures])
	_complete()


# --- pickups ---------------------------------------------------------------


func _zone_pickups(zone: String) -> void:
	var ok := await _go(zone)
	if not ok:
		_check(false, "reach327 travels to %s" % zone)
		return
	await _seconds(0.35)
	var fun = game.island.get("fun_pass")
	if not is_instance_valid(fun):
		_check(false, "reach327 %s has a FunPass layer" % zone)
		return
	var elevated := 0
	for item: Dictionary in fun.pickups:
		if not bool(item.walk_in):
			elevated += 1
	print("REACH327_INVENTORY zone=%s pickups=%d walk_in=%d elevated=%d" % [
		zone, fun.pickups.size(), fun.pickups.size() - elevated, elevated])
	for i: int in fun.pickups.size():
		var row := await _pickup_trial(zone, fun, i)
		rows.append(row)
		total_items += 1
		if bool(row.ok):
			taken_count += 1
		else:
			item_failures += 1
		print("REACH327_ITEM %s" % _row_text(row))
		_check(bool(row.ok), "reach327 %s" % _row_text(row))
		if game.island.id != zone or bool(game.travel_queued) or not is_instance_valid(fun):
			await _recover_zone(zone)
			fun = game.island.get("fun_pass")
			if not is_instance_valid(fun):
				_check(false, "reach327 %s has a FunPass layer after recovery" % zone)
				return


func _pickup_trial(zone: String, fun, index: int) -> Dictionary:
	var item: Dictionary = fun.pickups[index]
	var node: Node3D = item.node
	var base: Vector3 = item.base
	var ground := float(fun._ground_at(base.x, base.z))
	var above := base.y - ground
	var terrain := float(GroundProbe.height(game.island, base.x, base.z, ground))
	var walk_above := base.y - terrain
	var on_walkable: bool = absf(walk_above - above) <= 0.25
	var walk_in := bool(item.walk_in)
	var crouch_only := bool(item.get("crouch_only", false))
	var big := bool(item.big)
	var kind := "walk_in" if walk_in else "elevated"
	var row := {
		"zone": zone, "kind": "pickup", "type": kind, "id": String(node.name), "index": index,
		"big": big, "above": above, "walk_above": walk_above, "walk_in": walk_in,
		"start": Vector3.ZERO, "start_gap": 0.0, "walk_min_flat": 0.0, "walk_frames": 0,
		"prompt_frame": -1, "prompt": "", "hold_frames": -1, "hold_seconds": 0.0,
		"taken": false, "walk_taken": false, "aimed": false, "zap_taken": false,
		"puff_taken": false, "interact": 0.0, "pop_rise": 0.0, "hidden": false,
		"interactions_gain": 0, "feedback_gain": 0, "final_flat": 0.0, "final_gap": 0.0,
		"ok": false, "note": "",
	}
	var tried: Array = []
	var last_note := "no clear stand found"
	var attempts: int = 6 if walk_in else 4
	for attempt in attempts:
		_reset_pickup(item)
		await _frames(2)
		var stand := await _choose_pickup_start(fun, base, terrain, walk_in, tried)
		if stand == Vector3.ZERO:
			if attempt == 0:
				last_note = "no clear stand found"
			break
		tried.append(stand)
		await _place_on_ground(stand, terrain)
		var at: Vector3 = explorer.global_position
		row.start = stand
		row.start_gap = Vector2(at.x - base.x, at.z - base.z).length()
		var inter0: int = int(fun.interactions)
		var fb0: int = int(fun.feedback_count)
		var flat_target := Vector3(base.x, explorer.global_position.y, base.z)
		await _turn_to(flat_target, 0.08)
		await _frames(2)
		var prev_y: float = node.global_position.y
		var frames := 0
		var stall := 0
		var last: Vector3 = explorer.global_position
		var min_gap := 1.0e9
		var stop_gap := 0.35 if walk_in else 0.55
		var taken_frame := -1
		var y_take := 0.0
		var peak := 0.0
		var hidden_frame := -1
		var pop_interrupted := false
		# 340: a crouch pickup is reached the same way: the child ducks
		# (holds the crouch key) and walks under the low cover. Standing still
		# refuses it; this only drives the probe's stand-in for the crouch input.
		if crouch_only:
			_key(KEY_SHIFT, true)
			await _frames(4)
			if not explorer.crouching:
				last_note = "crouch input did not engage for the crouch pickup"
				_key(KEY_SHIFT, false)
				continue
		_key(KEY_W, true)
		while frames < MAX_PICKUP_FRAMES:
			if not Input.is_action_pressed("forward"):
				Input.action_press("forward")
			if not explorer.active:
				_ensure_playing()
			await physics_frame
			frames += 1
			var here: Vector3 = explorer.global_position
			var flat := Vector2(here.x - base.x, here.z - base.z).length()
			if taken_frame < 0:
				min_gap = minf(min_gap, flat)
			if bool(game.travel_queued) or game.island.id != zone:
				_key(KEY_W, false)
				Input.action_release("forward")
				if crouch_only:
					_key(KEY_SHIFT, false)
				if walk_in and bool(item.taken):
					pop_interrupted = true
					break
				row.walk_frames = frames
				row.walk_min_flat = min_gap
				row.final_flat = flat
				row.final_gap = flat
				row.note = "walking to pickup triggers portal travel before pickup (flat %.2f, start %d)" % [flat, attempt + 1]
				return row
			if bool(item.taken):
				if walk_in:
					if taken_frame < 0:
						taken_frame = frames
						y_take = prev_y
						peak = prev_y
					if is_instance_valid(node):
						peak = maxf(peak, node.global_position.y)
						if hidden_frame < 0 and not bool(node.visible):
							hidden_frame = frames
					if hidden_frame >= 0 or frames >= taken_frame + POST_TAKE_FRAMES:
						break
					prev_y = node.global_position.y if is_instance_valid(node) else prev_y
					continue
				break
			var step := Vector2(here.x - last.x, here.z - last.z).length()
			last = here
			stall = 0 if step > 0.008 else stall + 1
			if flat <= stop_gap or stall > 70:
				prev_y = node.global_position.y
				break
			prev_y = node.global_position.y
		_key(KEY_W, false)
		Input.action_release("forward")
		if crouch_only:
			_key(KEY_SHIFT, false)
		var stand_after: Vector3 = explorer.global_position
		if walk_in and bool(item.taken):
			row.walk_frames = taken_frame if taken_frame > 0 else frames
			row.walk_min_flat = min_gap
			row.final_flat = Vector2(stand_after.x - base.x, stand_after.z - base.z).length()
			row.final_gap = stand_after.distance_to(base)
			row.walk_taken = true
			row.taken = true
			row.prompt_frame = -1
			row.interactions_gain = int(fun.interactions) - inter0
			row.feedback_gain = int(fun.feedback_count) - fb0
			row.pop_rise = peak - y_take
			row.hidden = hidden_frame >= 0 and is_instance_valid(node) and node.is_inside_tree() and not bool(node.visible)
			var still_here: bool = game.island.id == zone and not bool(game.travel_queued)
			var good: bool = on_walkable and int(row.interactions_gain) >= 1 and int(row.feedback_gain) >= 1 and float(row.pop_rise) >= FULL_POP_RISE and bool(row.hidden) and not pop_interrupted and still_here
			if not on_walkable:
				row.note = "pickup is off the walkable ground (walk_above %.2f vs placed %.2f)" % [walk_above, above]
			elif pop_interrupted or not still_here:
				row.note = "portal travel interrupted the reward/pop while the child kept walking (rise %.3f, hidden=%s)" % [float(row.pop_rise), str(hidden_frame >= 0)]
			elif float(row.pop_rise) < FULL_POP_RISE:
				row.note = "pop peak %.3f is short of full %.2f (hidden=%s)" % [float(row.pop_rise), FULL_POP_RISE, str(bool(row.hidden))]
			elif not bool(row.hidden):
				row.note = "pop did not complete within %d frames after the take" % POST_TAKE_FRAMES
			elif not good:
				row.note = "taken but reward/pop incomplete"
			row.ok = good
			return row
		await _frames(4)
		row.walk_frames = frames
		row.walk_min_flat = min_gap
		row.final_flat = Vector2(stand_after.x - base.x, stand_after.z - base.z).length()
		row.final_gap = stand_after.distance_to(base)
		row.walk_taken = bool(item.taken)
		if game.island.id != zone or bool(game.travel_queued):
			row.taken = bool(item.taken)
			row.note = "portal travel right after pickup interrupted the reward/pop (flat %.2f)" % float(row.final_flat)
			return row
		if walk_in:
			last_note = "walk-in did not take the pickup after %d frames (start %d, flat %.2f, min %.2f)" % [
				frames, attempt + 1, float(row.final_flat), min_gap]
			continue
		# Elevated: the walk-in must NOT take it. Below is the aimed side.
		if bool(item.taken):
			row.walk_taken = true
			row.taken = true
			row.note = "walk-in took the elevated pickup"
			return row
		if float(row.final_flat) > 1.2:
			last_note = "could not walk under the elevated pickup from start %d (flat %.2f, min %.2f)" % [
				attempt + 1, float(row.final_flat), min_gap]
			continue
		# Stand back on the clear spot we walked in from. The child aims and zaps
		# from there, not from directly under the orb where the aim pitch clamps.
		await _place_on_ground(stand, terrain)
		await _frames(4)
		var aim_here: Vector3 = explorer.global_position
		row.final_flat = Vector2(aim_here.x - base.x, aim_here.z - base.z).length()
		row.final_gap = aim_here.distance_to(base)
		# Aim at the orb with the look input, then check the game's current target.
		await _turn_to(node.global_position, 0.04)
		await _pitch_to(node.global_position)
		await _frames(4)
		var aimed: bool = explorer.current_target == item.target
		if not aimed:
			# 497: third-person shots now use the camera-centre ray (491).
			_aim_shot_at(node.global_position)
			await _frames(4)
			aimed = explorer.current_target == item.target
		row.aimed = aimed
		if not aimed:
			last_note = "could not aim at the elevated pickup from start %d" % (attempt + 1)
			continue
		# A wind puff (F) must not take it: by design a puff nudges and never takes.
		var before_puff := bool(item.taken)
		_key(KEY_F, true)
		await _frames(2)
		_key(KEY_F, false)
		await _frames(14)
		row.puff_taken = bool(item.taken) and not before_puff
		if bool(item.taken):
			row.taken = true
			row.note = "the wind puff took the elevated pickup"
			return row
		# Re-aim and zap it with the hand (E) on the camera-centre ray.
		_aim_shot_at(node.global_position)
		await _frames(3)
		aimed = aimed or explorer.current_target == item.target
		row.aimed = aimed
		var y_before: float = node.global_position.y
		var inter1: int = int(fun.interactions)
		var fb1: int = int(fun.feedback_count)
		_key(KEY_E, true)
		await _frames(2)
		row.interact = explorer.interact_timer
		await _frames(2)
		_key(KEY_E, false)
		for i in 20:
			await physics_frame
			if bool(item.taken):
				break
		row.zap_taken = bool(item.taken)
		row.taken = bool(item.taken)
		if not bool(item.taken):
			last_note = "aimed zap did not take the elevated pickup from start %d (aimed=%s)" % [attempt + 1, str(aimed)]
			continue
		row.interactions_gain = int(fun.interactions) - inter1
		row.feedback_gain = int(fun.feedback_count) - fb1
		var peak2 := y_before
		for i in 50:
			await physics_frame
			peak2 = maxf(peak2, node.global_position.y)
		row.pop_rise = peak2 - y_before
		await _seconds(0.35)
		row.hidden = not bool(node.visible)
		var end_here: Vector3 = explorer.global_position
		row.final_flat = Vector2(end_here.x - base.x, end_here.z - base.z).length()
		row.final_gap = end_here.distance_to(base)
		var ok: bool = on_walkable and (not bool(row.walk_taken)) and (not bool(row.puff_taken)) and aimed and bool(row.zap_taken) and int(row.interactions_gain) >= 1 and int(row.feedback_gain) >= 1 and float(row.pop_rise) >= 0.55 and bool(row.hidden)
		if not on_walkable:
			row.note = "pickup is off the walkable ground (walk_above %.2f vs placed %.2f)" % [walk_above, above]
		elif not ok:
			row.note = "elevated aimed zap incomplete (aimed=%s puff_taken=%s zap=%s pop=%.2f hidden=%s)" % [
				str(aimed), str(row.puff_taken), str(row.zap_taken), float(row.pop_rise), str(row.hidden)]
		row.ok = ok
		return row
	row.note = last_note
	if not on_walkable:
		row.note = "pickup is off the walkable ground (walk_above %.2f vs placed %.2f); %s" % [walk_above, above, last_note]
	row.final_flat = Vector2(explorer.global_position.x - base.x, explorer.global_position.z - base.z).length()
	row.final_gap = explorer.global_position.distance_to(base)
	return row


func _reset_pickup(item: Dictionary) -> void:
	var node: Node3D = item.node
	item.taken = false
	node.visible = true
	node.scale = Vector3.ONE
	node.rotation = Vector3.ZERO
	node.position = item.base
	if is_instance_valid(item.target):
		item.target.collision_layer = 2


func _choose_pickup_start(fun, base: Vector3, ground: float, walk_in: bool, skip: Array = []) -> Vector3:
	var rp: Array = fun.route_points
	var nearest := 0
	var best_d := 1.0e9
	for i: int in rp.size():
		var p: Vector3 = rp[i]
		var d := Vector2(p.x - base.x, p.z - base.z).length()
		if d < best_d:
			best_d = d
			nearest = i
	var tangent := Vector3(0.0, 0.0, 1.0)
	var before_side := tangent
	var after_side := tangent
	if rp.size() >= 2:
		var a: Vector3 = rp[maxi(nearest - 1, 0)]
		var b: Vector3 = rp[mini(nearest + 1, rp.size() - 1)]
		var flat := Vector3(b.x - a.x, 0.0, b.z - a.z)
		if flat.length() > 0.1:
			tangent = flat.normalized()
		before_side = tangent
		after_side = tangent
		if nearest > 0:
			var pa: Vector3 = rp[nearest - 1]
			var v := Vector3(pa.x - base.x, 0.0, pa.z - base.z)
			if v.length() > 0.4:
				before_side = v.normalized()
		if nearest < rp.size() - 1:
			var pb: Vector3 = rp[nearest + 1]
			var v2 := Vector3(pb.x - base.x, 0.0, pb.z - base.z)
			if v2.length() > 0.4:
				after_side = v2.normalized()
	var candidates: Array = []
	if rp.size() > nearest:
		var anchor: Vector3 = rp[nearest]
		for dir: Vector3 in [before_side, after_side, tangent,
				Vector3(-tangent.z, 0.0, tangent.x), Vector3(tangent.z, 0.0, -tangent.x)]:
			candidates.append(anchor + dir * 3.5)
			candidates.append(base + dir * 3.5)
	# Then the 24 compass directions around the item at three radii, ordered
	# toward the path side so a fallback still stands near the path.
	var radial: Array = []
	for radius: float in [3.4, 2.6, 4.2]:
		for i in 24:
			var angle := TAU * float(i) / 24.0
			var dir := Vector3(cos(angle), 0.0, sin(angle))
			var spot := base + dir * radius
			var g := float(GroundProbe.height(game.island, spot.x, spot.z, -9999.0))
			if g < -9000.0:
				continue
			var align := maxf(dir.dot(before_side), dir.dot(after_side))
			radial.append({"pos": Vector3(spot.x, g, spot.z), "score": align * 2.0 - absf(g - ground) * 0.3 - absf(radius - 3.4) * 0.1})
	radial.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.score) > float(b.score))
	for r: Dictionary in radial:
		candidates.append(r.pos)
	var portal_stop := 1.50 if walk_in else 0.55
	var reasons := {"height": 0, "gap": 0, "prop": 0, "portal": 0, "line": 0, "stand": 0, "path": 0}
	var fallback := Vector3.ZERO
	for c: Vector3 in candidates:
		var g2 := float(GroundProbe.height(game.island, c.x, c.z, -9999.0))
		if g2 < -9000.0 or absf(g2 - ground) > 1.8:
			reasons["height"] = int(reasons["height"]) + 1
			continue
		var gap := Vector2(c.x - base.x, c.z - base.z).length()
		if gap < 2.3 or gap > 4.5:
			reasons["gap"] = int(reasons["gap"]) + 1
			continue
		if _is_skipped(c, skip):
			continue
		var raw_c := float(fun._ground_at(c.x, c.z))
		if absf(raw_c - g2) > 0.35:
			reasons["prop"] = int(reasons.get("prop", 0)) + 1
			continue
		if _near_portal(Vector3(c.x, g2, c.z), 2.45):
			reasons["portal"] = int(reasons["portal"]) + 1
			continue
		var eye := Vector3(c.x, g2 + 1.42, c.z)
		var target := Vector3(base.x, base.y + 0.05, base.z)
		if not _clear_line(eye, target):
			reasons["line"] = int(reasons["line"]) + 1
			continue
		if not await _can_stand(c, g2):
			reasons["stand"] = int(reasons["stand"]) + 1
			continue
		if _segment_portal_safe(c, base, portal_stop, g2):
			return c
		reasons["path"] = int(reasons["path"]) + 1
		if fallback == Vector3.ZERO:
			fallback = c
	if fallback != Vector3.ZERO:
		return fallback
	print("REACH327_NO_STAND base=(%.2f,%.2f,%.2f) ground=%.2f candidates=%d reasons=%s" % [
		base.x, base.y, base.z, ground, candidates.size(), str(reasons)])
	return Vector3.ZERO


# --- finds -----------------------------------------------------------------


func _zone_finds(zone: String) -> void:
	var ok := await _go(zone)
	if not ok:
		_check(false, "reach327 travels to %s for its finds" % zone)
		return
	await _seconds(0.4)
	var flags: Array = []
	for node in root.get_tree().get_nodes_in_group("found_secret"):
		if not is_instance_valid(node) or not node.is_inside_tree():
			continue
		if String(node.spec.get("zone", "")) == zone and not bool(node.taken):
			var flag := str(node.flag)
			if not flags.has(flag):
				flags.append(flag)
	for flag: String in flags:
		if game.island.id != zone or bool(game.travel_queued):
			await _recover_zone(zone)
		var node: Node3D = _find_node_by_flag(flag)
		var row: Dictionary
		if node == null:
			row = _missing_find_row(zone, flag)
		elif bool(node.spec.get("on_top", false)):
			row = await _ledge_find_trial(zone, node)
		else:
			row = await _find_trial(zone, node)
		rows.append(row)
		total_items += 1
		if bool(row.ok):
			taken_count += 1
		else:
			item_failures += 1
		print("REACH327_ITEM %s" % _row_text(row))
		_check(bool(row.ok), "reach327 %s" % _row_text(row))
		if game.island.id != zone or bool(game.travel_queued):
			await _recover_zone(zone)


func _find_node_by_flag(flag: String) -> Node3D:
	for node in root.get_tree().get_nodes_in_group("found_secret"):
		if is_instance_valid(node) and node.is_inside_tree() and str(node.flag) == flag:
			return node
	return null


func _missing_find_row(zone: String, flag: String) -> Dictionary:
	return {
		"zone": zone, "kind": "find", "type": "hold", "id": flag, "index": 0,
		"big": false, "above": 0.0, "walk_in": false, "start": Vector3.ZERO,
		"start_gap": 0.0, "walk_min_flat": 0.0, "walk_frames": 0, "prompt_frame": -1,
		"prompt": "", "hud_prompt": "", "hold_frames": -1, "hold_seconds": 0.0,
		"taken": false, "walk_taken": false, "aimed": false, "zap_taken": false,
		"puff_taken": false, "interact": 0.0, "pop_rise": 0.0, "hidden": false,
		"interactions_gain": 0, "feedback_gain": 0, "final_flat": 0.0, "final_gap": 0.0,
		"ok": false, "note": "find missing after zone recovery", "on_top": false, "glide": "",
	}


func _find_trial(zone: String, node: Node3D) -> Dictionary:
	var here: Vector3 = node.centre()
	var row := _find_row(zone, node)
	var island_before: Node = game.island
	var candidates: Array = _find_candidates(here)
	var last_note := "no clear stand found"
	for cand: Vector3 in candidates.slice(0, 8):
		var g := float(GroundProbe.height(game.island, cand.x, cand.z, -9999.0))
		await _place_on_ground(cand, g)
		if game.island != island_before or bool(game.travel_queued):
			row.note = "walking to find triggers portal travel"
			return row
		if not explorer.is_on_floor():
			continue
		var walked := await _walk_to_find(node, here, false)
		if game.island != island_before or bool(game.travel_queued):
			row.note = "walking to find triggers portal travel"
			return row
		if not bool(walked.prompt):
			last_note = str(walked.note)
			continue
		_fill_find_walk(row, cand, here, node, walked)
		await _take_find(row, node, here)
		return row
	row.note = last_note
	return row


func _find_row(zone: String, node: Node3D) -> Dictionary:
	return {
		"zone": zone, "kind": "find", "type": "hold", "id": str(node.flag), "index": 0,
		"big": false, "above": 0.0, "walk_in": false, "start": Vector3.ZERO,
		"start_gap": 0.0, "walk_min_flat": 0.0, "walk_frames": 0, "prompt_frame": -1, "prompt": "",
		"hud_prompt": "", "hold_frames": -1, "hold_seconds": 0.0, "taken": false, "walk_taken": false,
		"aimed": false, "zap_taken": false, "puff_taken": false, "interact": 0.0,
		"pop_rise": 0.0, "hidden": false, "interactions_gain": 0, "feedback_gain": 0,
		"final_flat": 0.0, "final_gap": 0.0, "ok": false, "note": "",
		"on_top": bool(node.spec.get("on_top", false)), "glide": "",
	}


func _find_candidates(here: Vector3) -> Array:
	var out: Array = []
	for i in 24:
		var angle := TAU * float(i) / 24.0
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var spot := here + dir * 4.0
		var g := float(GroundProbe.height(game.island, spot.x, spot.z, -9999.0))
		if g < -9000.0 or absf(g - here.y) > 1.8:
			continue
		if _near_portal(Vector3(spot.x, g, spot.z), 2.45) or not _segment_portal_safe(spot, here, 2.25, g):
			continue
		var eye := Vector3(spot.x, g + 1.42, spot.z)
		if not _clear_line(eye, here + Vector3(0.0, 0.10, 0.0)):
			continue
		var to_middle := Vector2(spot.x, spot.z).distance_to(Vector2(0.0, 14.0))
		var score := absf(g - here.y) * 3.0 + to_middle * 0.04
		out.append({"pos": Vector3(spot.x, g, spot.z), "score": score})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.score) < float(b.score))
	var result: Array = []
	for entry: Dictionary in out:
		result.append(entry.pos)
	return result


func _walk_to_find(node: Node3D, here: Vector3, on_top: bool) -> Dictionary:
	var out := {"prompt": false, "prompt_frame": -1, "walk_frames": 0, "prompt_text": "", "hud_prompt": "", "hud_first": "", "stuck": false, "note": ""}
	var island_before: Node = game.island
	var start: Vector3 = explorer.global_position
	out.walk_frames = 0
	var prompt_seen := false
	var frames := 0
	if not on_top:
		await _turn_to(Vector3(here.x, explorer.global_position.y, here.z), 0.08)
		await _frames(2)
	else:
		await _turn_to(Vector3(here.x, explorer.global_position.y, here.z), 0.08)
		await _frames(2)
	_key(KEY_W, true)
	var last: Vector3 = explorer.global_position
	var stall := 0
	while frames < MAX_FIND_FRAMES:
		if not Input.is_action_pressed("forward"):
			Input.action_press("forward")
		if not explorer.active:
			_ensure_playing()
		await physics_frame
		frames += 1
		if bool(game.travel_queued) or game.island != island_before:
			out.note = "walking to find triggers portal travel"
			break
		if not on_top:
			var p := str(node.prompt_text())
			if not p.is_empty():
				prompt_seen = true
				out.prompt_frame = frames
				out.prompt_text = p
				out.hud_first = str(game.hud.prompt_text)
				break
		else:
			if node.flat_gap() <= 2.2:
				prompt_seen = true
				out.prompt_frame = 0
				out.prompt_text = str(node.prompt_text())
				out.hud_first = str(game.hud.prompt_text)
				break
		if bool(node.taken):
			break
		var step: float = Vector2(explorer.global_position.x - last.x, explorer.global_position.z - last.z).length()
		last = explorer.global_position
		stall = 0 if step > 0.008 else stall + 1
		if stall > 70:
			break
	_key(KEY_W, false)
	Input.action_release("forward")
	await _frames(4)
	out.prompt = prompt_seen
	out.walk_frames = frames
	if prompt_seen:
		# 627c: the old read on the prompt frame is in hud_first; read the settled text.
		out.hud_prompt = await _read_hud_prompt(str(out.hud_first))
	if not prompt_seen and str(out.note).is_empty():
		var flat := Vector2(explorer.global_position.x - here.x, explorer.global_position.z - here.z).length()
		out.note = "walk stopped before the prompt at flat %.2f after %d frames" % [flat, frames]
	return out


func _fill_find_walk(row: Dictionary, start: Vector3, here: Vector3, node: Node3D, walked: Dictionary) -> void:
	row.start = start
	var at: Vector3 = explorer.global_position
	row.start_gap = Vector2(start.x - here.x, start.z - here.z).length()
	row.walk_frames = int(walked.walk_frames)
	row.prompt_frame = int(walked.prompt_frame)
	row.prompt = str(walked.prompt_text)
	row["hud_prompt"] = str(walked.get("hud_prompt", ""))
	row.final_flat = node.flat_gap()
	row.final_gap = at.distance_to(here)


func _take_find(row: Dictionary, node: Node3D, here: Vector3) -> void:
	var y_before: float = node.global_position.y
	var flag := str(node.flag)
	var was_taken := bool(node.taken)
	_key(KEY_E, true)
	var hold_frames := 0
	var t0 := Time.get_ticks_msec()
	while hold_frames < MAX_HOLD_FRAMES and not bool(node.taken):
		await physics_frame
		hold_frames += 1
	var hold_ms := Time.get_ticks_msec() - t0
	_key(KEY_E, false)
	await _frames(2)
	row.hold_frames = hold_frames
	row.hold_seconds = float(hold_ms) / 1000.0
	row.taken = bool(node.taken)
	var peak := y_before
	for i in 34:
		await physics_frame
		peak = maxf(peak, node.global_position.y)
	row.pop_rise = peak - y_before
	await _frames(8)
	row.hidden = not bool(node.visible)
	var saved := bool(game.progress.story.get(flag, false))
	row["flag"] = saved
	var reduced: bool = bool(explorer.reduced_motion)
	var pop_ok: bool = bool(row.hidden) and (float(row.pop_rise) >= 0.30 or reduced)
	var prompt_ok: bool = str(row.prompt) != "" and str(row.get("hud_prompt", "")) != ""
	var good: bool = (not was_taken) and bool(row.taken) and saved and pop_ok and prompt_ok
	if not good:
		row.note = "hold prompt/take incomplete (prompt='%s' hud='%s' taken=%s flag=%s pop=%.2f hidden=%s hold=%d)" % [
			str(row.prompt), str(row.get("hud_prompt", "")), str(bool(row.taken)), str(saved),
			float(row.pop_rise), str(bool(row.hidden)), hold_frames]
	if bool(row.on_top):
		row.ok = good and str(row.glide).contains("landed=true")
	else:
		row.ok = good


## The Falls wind shell sits on the ledge a plain jump cannot reach. Start on the
## perch rim (the same standing spot 238 and 241 fly from), run and hold jump so
## the sail carries her over, land on the ledge, then walk in and hold.
func _ledge_find_trial(zone: String, node: Node3D) -> Dictionary:
	var here: Vector3 = node.centre()
	var row := _find_row(zone, node)
	row.on_top = true
	var ledge: Node3D = game.island.get("find_ledge")
	var perch: Node3D = game.island.get("wind_perch")
	if not is_instance_valid(ledge) or not is_instance_valid(perch):
		row.note = "ledge or perch missing"
		return row
	var top := float(ledge.get_meta("top", 0.0))
	var perch_top: float = perch.position.y + 6.45
	var centre := Vector2(ledge.position.x - perch.position.x, ledge.position.z - perch.position.z)
	var span := centre.length()
	var dir := centre.normalized()
	var depth := float(game.island.FIND_LEDGE_SIZE.y)
	var rim := Vector3(perch.position.x + dir.x * 1.55, perch_top + 0.05, perch.position.z + dir.y * 1.55)
	var target := Vector3(ledge.position.x, top, ledge.position.z)
	var near := span - depth * 0.5 - 1.55
	var far := span + depth * 0.5 - 1.55
	var release_at := near + (far - near) * 0.45
	var landed := false
	var glide_frames := 0
	var land_y := -99.0
	for attempt in 2:
		explorer.global_position = Vector3(rim.x - dir.x * 1.5, rim.y, rim.z - dir.y * 1.5)
		explorer.velocity = Vector3.ZERO
		_ensure_playing()
		await _frames(8)
		_aim_at(target)
		await _frames(4)
		_key(KEY_W, true)
		_key(KEY_SPACE, true)
		var released := false
		glide_frames = 0
		while glide_frames < 280:
			await physics_frame
			glide_frames += 1
			var from_rim := Vector2(explorer.global_position.x - rim.x, explorer.global_position.z - rim.z).length()
			if not released and from_rim > release_at:
				_key(KEY_SPACE, false)
				released = true
			if explorer.is_on_floor() and glide_frames > 24:
				land_y = explorer.global_position.y
				break
		_key(KEY_SPACE, false)
		_key(KEY_W, false)
		await _frames(6)
		if land_y < -90.0:
			land_y = explorer.global_position.y
		var at: Vector3 = explorer.global_position
		var on_ledge := absf(land_y - top) < 0.45 and absf(at.x - ledge.position.x) <= 3.0 + 0.4 and absf(at.z - ledge.position.z) <= 3.75 + 0.4
		if on_ledge:
			landed = true
			row.start = at
			row.glide = "frames=%d land=(%.2f,%.2f,%.2f) top=%.2f landed=true" % [glide_frames, at.x, at.y, at.z, top]
			break
		row.glide = "frames=%d land_y=%.2f top=%.2f land=(%.2f,%.2f,%.2f) landed=false" % [glide_frames, land_y, top, at.x, at.y, at.z]
	if not landed:
		row.note = "glide did not land on the ledge: %s" % str(row.glide)
		return row
	# Walk from the landing spot to the find and stop when its prompt is up.
	var start_here := explorer.global_position
	row.start_gap = Vector2(start_here.x - here.x, start_here.z - here.z).length()
	var already_prompt: bool = float(node.flat_gap()) <= 2.2
	var walked := {"prompt": false, "prompt_frame": 0, "walk_frames": 0, "prompt_text": "", "note": ""}
	if already_prompt:
		walked.prompt = true
		walked.prompt_text = str(node.prompt_text())
		walked.prompt_frame = 0
		walked["hud_prompt"] = await _read_hud_prompt()
	else:
		walked = await _walk_to_find(node, here, true)
	if not bool(walked.prompt):
		row.note = str(walked.note)
		return row
	row.walk_frames = int(walked.walk_frames)
	row.prompt_frame = int(walked.prompt_frame)
	row.prompt = str(walked.prompt_text)
	row["hud_prompt"] = str(walked.get("hud_prompt", ""))
	row.final_flat = node.flat_gap()
	row.final_gap = explorer.global_position.distance_to(here)
	await _take_find(row, node, here)
	return row


# --- shared helpers --------------------------------------------------------


func _is_skipped(c: Vector3, skip: Array) -> bool:
	for prev: Vector3 in skip:
		if Vector2(c.x - prev.x, c.z - prev.z).length() < 0.6:
			return true
	return false


func _recover_zone(zone: String) -> void:
	_key(KEY_W, false)
	Input.action_release("forward")
	for i in 240:
		await physics_frame
		if game.island.id != zone and not bool(game.travel_queued):
			break
	if game.island.id != zone:
		for i in 16:
			await physics_frame
		await _go(zone)
		await _seconds(0.4)
	_ensure_playing()


func _near_portal(point: Vector3, radius: float) -> bool:
	for portal in game.island.portals:
		var p: Vector3 = portal.global_position
		if point.distance_to(p) < radius:
			return true
	return false


func _segment_portal_safe(start: Vector3, base: Vector3, stop_gap: float, start_ground: float) -> bool:
	var dir := Vector3(base.x - start.x, 0.0, base.z - start.z)
	if dir.length() < 0.05:
		return true
	var end := Vector3(base.x, 0.0, base.z) - dir.normalized() * stop_gap
	var a := Vector2(start.x, start.z)
	var b := Vector2(end.x, end.z)
	for portal in game.island.portals:
		var p: Vector3 = portal.global_position
		var pp := Vector2(p.x, p.z)
		var cp := Geometry2D.get_closest_point_to_segment(pp, a, b)
		var gy := float(GroundProbe.height(game.island, cp.x, cp.y, -9999.0))
		if gy < -9000.0:
			gy = start_ground
		if Vector3(cp.x, gy, cp.y).distance_to(p) < 2.45:
			return false
	return true


func _place_on_ground(spot: Vector3, ground: float) -> void:
	explorer.global_position = Vector3(spot.x, ground + 0.12, spot.z)
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _frames(8)


func _can_stand(spot: Vector3, ground: float) -> bool:
	explorer.global_position = Vector3(spot.x, ground + 0.12, spot.z)
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _frames(12)
	if not explorer.is_on_floor():
		return false
	var at: Vector3 = explorer.global_position
	return Vector2(at.x - spot.x, at.z - spot.z).length() < 0.45 and absf(at.y - ground) < 0.45


func _clear_line(eye: Vector3, target: Vector3) -> bool:
	var space: PhysicsDirectSpaceState3D = game.island.get_world_3d().direct_space_state
	if space == null:
		return true
	var query := PhysicsRayQueryParameters3D.create(eye, target, 1 | 4)
	query.exclude = [explorer.get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return true
	var target_dist := eye.distance_to(target)
	var hit_dist := eye.distance_to(hit.position)
	return hit_dist >= target_dist - 0.20


func _write_table() -> void:
	var cols := [
		"zone", "kind", "type", "id", "index", "big", "above", "walk_above", "walk_in", "on_top",
		"start_x", "start_y", "start_z", "start_gap", "walk_min_flat", "walk_frames", "prompt_frame",
		"prompt", "hud_prompt", "hold_frames", "hold_seconds", "taken", "walk_taken",
		"aimed", "zap_taken", "puff_taken", "interact", "pop_rise", "hidden",
		"interactions_gain", "feedback_gain", "final_flat", "final_gap", "ok", "note", "glide",
	]
	var lines: Array = [",".join(cols)]
	for row: Dictionary in rows:
		var vals: Array = []
		for col: String in cols:
			if col == "start":
				continue
			var v: Variant = row.get(col, "")
			if v is bool:
				vals.append("true" if bool(v) else "false")
			elif v is float:
				vals.append("%.3f" % float(v))
			elif v is Vector3:
				vals.append("(%.2f,%.2f,%.2f)" % [v.x, v.y, v.z])
			else:
				vals.append(_csv_field(str(v)))
		# start_x/y/z were expanded from the start vector.
		var start: Vector3 = row.get("start", Vector3.ZERO)
		var rebuilt: Array = []
		for pos: int in cols.size():
			var c := str(cols[pos])
			if c == "start_x":
				rebuilt.append("%.3f" % start.x)
			elif c == "start_y":
				rebuilt.append("%.3f" % start.y)
			elif c == "start_z":
				rebuilt.append("%.3f" % start.z)
			else:
				rebuilt.append(vals[pos])
		lines.append(",".join(rebuilt))
	var text := "\n".join(lines) + "\n"
	var file := FileAccess.open(table_path, FileAccess.WRITE)
	if file == null:
		_check(false, "reach327 writes its table to %s" % table_path)
		return
	file.store_string(text)
	file.close()
	# A stable copy in the QA folder, because a suite entry gets no out-dir
	# argument and would otherwise write under build/qa/shots only.
	var published := ProjectSettings.globalize_path("res://build/qa/327-reach/327-reach.csv")
	DirAccess.make_dir_recursive_absolute(published.get_base_dir())
	if published != table_path:
		var copy := FileAccess.open(published, FileAccess.WRITE)
		if copy != null:
			copy.store_string(text)
			copy.close()
	print("REACH327_TABLE rows=%d file=%s published=%s" % [rows.size(), table_path, published])


func _csv_field(value: String) -> String:
	if value.contains(",") or value.contains("\"") or value.contains("\n"):
		return "\"" + value.replace("\"", "\"\"") + "\""
	return value


func _row_text(row: Dictionary) -> String:
	return "zone=%s kind=%s type=%s id=%s big=%s above=%.3f walk_above=%.3f walk_in=%s start=%s start_gap=%.2f walk_min_flat=%.2f walk_frames=%d prompt_frame=%d prompt='%s' hud='%s' hold_frames=%d hold_seconds=%.2f taken=%s walk_taken=%s aimed=%s zap_taken=%s puff_taken=%s interact=%.2f pop_rise=%.3f hidden=%s interactions=%d feedback=%d final_flat=%.2f final_gap=%.2f ok=%s note='%s'%s" % [
		str(row.zone), str(row.kind), str(row.type), str(row.id), str(row.big),
		float(row.above), float(row.get("walk_above", row.above)), str(row.walk_in), str(row.start.round()), float(row.start_gap),
		float(row.get("walk_min_flat", 0.0)),
		int(row.walk_frames), int(row.prompt_frame), str(row.prompt), str(row.get("hud_prompt", "")),
		int(row.hold_frames), float(row.hold_seconds), str(row.taken), str(row.walk_taken),
		str(row.aimed), str(row.zap_taken), str(row.puff_taken), float(row.interact),
		float(row.pop_rise), str(row.hidden), int(row.interactions_gain), int(row.feedback_gain),
		float(row.final_flat), float(row.final_gap), str(row.ok), str(row.note),
		(" glide='%s'" % str(row.glide)) if str(row.get("glide", "")) != "" else "",
	]
