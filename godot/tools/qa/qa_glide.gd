extends "res://tools/qa/qa_base.gd"

## Piece 686: the Wind Glide, driven through the real inputs (held jump, press,
## release), and the Grove glide gap.
##
## Everything is measured while it runs. Chosen numbers, from Explorer:
##   GLIDE_FALL  -1.35 m/s sink      GLIDE_CARRY 7.8 m/s forward
##   GLIDE_MAX_TIME 2.4 s of glide per air time (2.4 x 7.8 = 18.7 m from apex)
##   GLIDE_MIN_AIR 0.18 s airborne before the leaf can open
## 689a (audit of 686, point 9): the probe DOES name items of the piece it
## tests: gap.TOP, gap.take_edge_z, gap.land_edge_z, gap.LAND_D, gap.LAND_W,
## gap.LAMP_BACK, gap.lantern_point(), gap.lit, gap.chain_c, gap.chain_point,
## gap.climb_yaw, gap.climb_marks, gap.climb_bands, gap.climb_tops,
## explorer.glide_motes. It calls lesson._pick_up(idx) directly and sets
## gliding, glide_hinted, reduced_motion and carrying directly in a few
## checks. Every glide input (Space, pad A, touch) and the whole climb (W and
## Space from the ground) are real input events. On a tree without the piece
## it stops at "The Grove glide gap is in the world" (red run: 18 checks).
##
## 689a: the climb checks run first, from the ground: a tap climb (2-frame
## Space presses at gap.climb_marks("tap")) and a held climb (Space held to
## the apex at gap.climb_marks("held")), both with W held throughout.
##
## Env: STARLIGHT_QA_GLIDE_STILLS=1 takes five stills at STARLIGHT_QA_HOUR
## (green-noon | dusk) into the out dir: 00-climb, 01-takeoff, 02-glide,
## 03-landed, 04-reward.

const SINK_MIN := 1.15
const SINK_MAX := 1.55
const CARRY_MIN := 7.0
const CARRY_MAX := 8.6
const LIMIT := 2.4
const JUMP_KEY := KEY_SPACE

var hint_events := 0
var gap: Node3D = null
var stills := false
var hour := "green-noon"


func _scenario() -> void:
	stills = OS.get_environment("STARLIGHT_QA_GLIDE_STILLS") == "1"
	hour = OS.get_environment("STARLIGHT_QA_HOUR")
	if hour.is_empty():
		hour = "green-noon"
	await _settle()
	explorer.glide_hint.connect(func() -> void: hint_events += 1)
	_check(explorer.active, "The child is in control")
	await _meadow_checks()
	var ok := await _goto_zone("grove")
	_check(ok, "Letterleaf Grove is loaded for the gap run")
	gap = root.get_tree().get_first_node_in_group("glide_gaps")
	_check(gap != null, "The Grove glide gap is in the world")
	if gap == null:
		_complete()
		return
	await _climb_checks()
	await _gap_checks()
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
	for i in 240:
		if is_instance_valid(explorer) and explorer.is_on_floor() and explorer.velocity.length() < 0.6:
			break
		await _frames(2)
	explorer.velocity = Vector3.ZERO
	explorer.gliding = false
	for i in 12:
		await physics_frame


func _pad_jump(pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 0
	event.button_index = JOY_BUTTON_A
	event.pressed = pressed
	event.pressure = 1.0 if pressed else 0.0
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _touch_jump(pressed: bool, index := 0) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = _window_point(Vector2(explorer.controls().jump))
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _press_jump(kind: String) -> void:
	match kind:
		"keyboard":
			_key(JUMP_KEY, true)
		"pad":
			_pad_jump(true)
		"touch":
			_touch_jump(true)


func _release_jump(kind: String) -> void:
	match kind:
		"keyboard":
			_key(JUMP_KEY, false)
		"pad":
			_pad_jump(false)
		"touch":
			_touch_jump(false)
			explorer.touch_mode = false


func _place(at: Vector3, yaw: float) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.gliding = false
	explorer.global_position = at
	explorer.rotation.y = yaw
	explorer.look_pitch = -0.10
	explorer._chase_started = false
	for i in 14:
		await physics_frame


func _goto_zone(zone: String) -> bool:
	game._load_island(zone)
	await _seconds(0.4)
	var wait_until := Time.get_ticks_msec() + 30000
	var steady_since := 0
	while Time.get_ticks_msec() < wait_until:
		var now := Time.get_ticks_msec()
		var ready: bool = is_instance_valid(game.island) and game.island.id == zone \
			and explorer.active and not bool(game.warmup_running) and not bool(game.travel_queued) \
			and game.find_child("LoadingSplash", true, false) == null
		if ready:
			if steady_since == 0:
				steady_since = now
			elif now - steady_since >= 1500:
				break
		else:
			steady_since = 0
		await process_frame
	await _seconds(0.5)
	_force_play()
	return is_instance_valid(game.island) and game.island.id == zone and explorer.active


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _local(at: Vector3) -> Vector3:
	return gap.global_transform.affine_inverse() * at


func _hud_on() -> void:
	game.hud.visible = true
	game.hud.caption_time = 0.0
	if is_instance_valid(game.hud.caption_card):
		game.hud.caption_card.visible = false


func _snap(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var png := out_dir.path_join(name + ".png")
	for i in 6:
		_hud_on()
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	_check(result == OK, "Saved %s.png" % name)


# --- A: the meadow checks (flat grass, before a zone load) --------------------


func _meadow_checks() -> void:
	_force_play()
	var spawn := AdventureContent.vec(game.island.definition.spawn)
	await _place(Vector3(spawn.x, spawn.y + 0.06, spawn.z + 1.5), 0.0)
	await _stand_still()
	# Walk speed without gliding.
	_key(KEY_W, true)
	await _seconds(0.50)
	# Steady horizontal speed in the engine own m/s over ten physics frames.
	var walked := 0.0
	for i in 10:
		await physics_frame
		walked += Vector2(explorer.velocity.x, explorer.velocity.z).length()
	walked /= 10.0
	_key(KEY_W, false)
	await _stand_still()
	print("GLIDE686 walk=%.2f m/s" % walked)
	_check(walked > 6.3 and walked < 7.2, "Walk speed on the ground is unchanged at %.2f m/s" % walked)

	# No glide from standing / on the ground: hold jump from a standstill.
	await _stand_still()
	var starts0: int = explorer.glide_starts
	_press_jump("keyboard")
	await _frames(2)
	var grounded_glide := false
	var rising_glide := false
	var opened := false
	for i in 150:
		await physics_frame
		if explorer.gliding:
			opened = true
			if explorer.is_on_floor():
				grounded_glide = true
			if explorer.velocity.y > 0.05:
				rising_glide = true
			break
	_check(opened, "A held jump from standing jumps and opens the leaf once she falls")
	_check(not grounded_glide, "No glide while her feet are on the ground")
	_check(not rising_glide, "No glide while she still rises")
	_release_jump("keyboard")
	await _stand_still()
	_check(not explorer.gliding and not explorer.sail.visible, "On landing with the button held the leaf is shut")
	starts0 = explorer.glide_starts
	# Jump, land with jump still held: no new glide on the ground.
	_press_jump("keyboard")
	await _seconds(0.9)
	_release_jump("keyboard")
	await _stand_still()
	_check(not explorer.gliding, "Holding jump on the ground after a landing does not glide")

	# First-time prompt on pad and touch: a plain hop (tap, no hold) shows the hint once per device.
	for kind in ["pad", "touch"]:
		explorer.glide_hinted = false
		game.hud.clear_hint()
		var before: int = hint_events
		await _stand_still()
		_press_jump(kind)
		await _frames(8)
		_release_jump(kind)
		var shown := false
		for i in 120:
			await physics_frame
			if hint_events > before:
				shown = true
			if explorer.is_on_floor() and i > 20:
				break
		await _frames(4)
		var text: String = game.hud.hint_text
		print("GLIDE686 hint device=%s shown=%s text='%s' touch_mode=%s" % [kind, str(shown), text, str(explorer.touch_mode)])
		_check(shown and not text.is_empty(), "%s: the first fall shows the glide prompt (on screen)" % kind)
		_check(game.hud.hint_time > 0.0 or shown, "%s: the prompt badge is up" % kind)
		_check(explorer.glide_hinted, "%s: the prompt is marked as taught" % kind)
	await _stand_still()

	# A carry-lesson stone in hand: the glide is not offered.
	var lesson: LessonStation = null
	for item: LessonStation in game.island.lessons:
		if item.definition != null and str(item.definition.get("physical", "")) == "carry" and not item.solved and item.carrying < 0:
			lesson = item
			break
	if lesson == null:
		_check(false, "An unsolved carry lesson is in the world")
		return
	game.opening.rescue_ready = true
	for beam: String in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
		game.opening.collect(beam)
	game._set_opening_visibility()
	var hollow := lesson.fixture.global_position
	var idx := -1
	for i in lesson.choices.size():
		if str(lesson.choices[i].key) == str(lesson.answers[0]):
			idx = i
	if idx < 0:
		_check(false, "The right loose stone is in the world")
		return
	# Stand at the right loose stone, not at the hollow: the hollow would take
	# the stone straight back on the next tick.
	var stone: Vector3 = lesson.item_nodes[idx].global_position
	await _place(Vector3(stone.x, hollow.y + 0.05, stone.z + 0.55), 0.0)
	game._cancel_narration("probe686")
	await _seconds(0.4)
	lesson._pick_up(idx)
	await _frames(6)
	print("GLIDE686 carry_probe idx=%d solved=%s visible=%s placed=%s carrying=%d" % [idx, str(lesson.solved), str(lesson.item_nodes[idx].visible if idx >= 0 else false), str(lesson.item_placed[idx] if idx >= 0 else false), lesson.carrying])
	_check(lesson.carrying >= 0, "A loose stone is in her hand")
	var starts_carry: int = explorer.glide_starts
	# 689a: the hands-full hint. The one-time glide hint is reset to false so
	# the test can see that the blocked fall does not spend it.
	explorer.glide_hinted = false
	game.hud.clear_hint()
	_press_jump("keyboard")
	var glided_while_carrying := false
	var blocked_hint := ""
	for i in 120:
		await physics_frame
		if explorer.gliding:
			glided_while_carrying = true
		if blocked_hint.is_empty() and str(game.hud.hint_text).contains("Hands full"):
			blocked_hint = str(game.hud.hint_text)
	_check(not glided_while_carrying and explorer.glide_starts == starts_carry, "No glide while a carry-lesson stone is in her hand")
	print("GLIDE689 carry_hint='%s' glide_hinted=%s glide_blocked=%s" % [blocked_hint, str(explorer.glide_hinted), str(explorer.glide_blocked)])
	_check(not blocked_hint.is_empty(), "Carrying a stone: one short hint line says why the leaf stays shut ('%s')" % blocked_hint)
	_check(not explorer.glide_hinted, "Carrying a stone: the hands-full hint does not spend the one-time glide hint")
	_release_jump("keyboard")
	await _stand_still()
	lesson.carrying = -1
	print("GLIDE686 carry_blocked=%s carrying=%d" % [str(not glided_while_carrying), lesson.carrying])


# --- B: the Grove gap ---------------------------------------------------------


func _run_case(hold_w: bool, hold_jump: bool, release_on_apex: bool, max_frames := 700) -> Dictionary:
	## Jump from 1.0 m behind the take-off edge (or the platform centre when
	## hold_w is false the child still carries forward on the leaf).
	var start_local := Vector3(0.0, gap.TOP + 0.06, gap.take_edge_z + 1.0)
	await _place(gap.to_world(start_local), gap.rotation.y)
	await _stand_still()
	if hold_w:
		_key(KEY_W, true)
		await _frames(6)
	var t0 := Time.get_ticks_usec()
	_press_jump("keyboard")
	var samples: Array = []
	var released := false
	var open_t := -1.0
	var close_t := -1.0
	var airborne_frames := 0
	var landed_at := Vector3.ZERO
	for f in max_frames:
		await physics_frame
		var t := (Time.get_ticks_usec() - t0) / 1000000.0
		var at: Vector3 = explorer.global_position
		var v: Vector3 = explorer.velocity
		var g: bool = explorer.gliding
		if g and open_t < 0.0:
			open_t = t
		if not g and open_t >= 0.0 and close_t < 0.0:
			close_t = t
		samples.append({"t": t, "y": at.y, "vy": v.y, "vh": Vector2(v.x, v.z).length(), "g": g, "floor": explorer.is_on_floor(), "z": _local(at).z})
		if not explorer.is_on_floor():
			airborne_frames += 1
		if release_on_apex and not released and v.y <= 0.0:
			released = true
			_release_jump("keyboard")
		if f > 4 and airborne_frames > 8 and explorer.is_on_floor():
			landed_at = at
			break
	if hold_w:
		_key(KEY_W, false)
	if hold_jump:
		_release_jump("keyboard")
	else:
		_release_jump("keyboard")
	print("RUN689 blocked=%s spent=%s hinted=%s rose_glide=%s" % [str(explorer.glide_blocked), str(explorer.glide_spent), str(explorer.glide_hinted), str(open_t >= 0.0)])
	var land_local := _local(landed_at)
	var sink_sum := 0.0
	var carry_sum := 0.0
	var n := 0
	for s in samples:
		if s.g and s.t - open_t > 0.35:
			sink_sum += -s.vy
			carry_sum += s.vh
			n += 1
	return {
		"ok": landed_at != Vector3.ZERO,
		"land_local": land_local,
		"land_y": land_local.y,
		"cross_from_edge": gap.take_edge_z - land_local.z,
		"glided": open_t >= 0.0,
		"glide_open_t": open_t,
		"glide_close_t": close_t,
		"glide_time": (close_t - open_t) if (open_t >= 0.0 and close_t >= 0.0) else -1.0,
		"sink": sink_sum / float(n) if n > 0 else 0.0,
		"carry": carry_sum / float(n) if n > 0 else 0.0,
		"samples": samples,
		"total_time": samples[samples.size() - 1].t if not samples.is_empty() else 0.0,
	}


## --- C: the climb from the ground (689a) ------------------------------------


func _climb(kind: String) -> Array:
	## Drives W and Space only: stands on the ground by the approach point,
	## holds W up the chain and presses Space at each of the gap's five marks.
	## "tap": a 2-frame press. "held": Space held until the arc starts to fall
	## (the apex), then let go. Records each landing.
	var marks: Array = gap.climb_marks(kind)
	var bands: Array = gap.climb_bands()
	var tops: Array = gap.climb_tops()
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.gliding = false
	explorer.glide_hinted = true
	explorer.global_position = gap.chain_point(gap.chain_c(marks[0]) + 1.0, 1.0)
	explorer.rotation.y = gap.climb_yaw()
	explorer.look_pitch = -0.10
	explorer._chase_started = false
	for i in 60:
		await physics_frame
		if i > 12 and explorer.is_on_floor() and explorer.velocity.length() < 0.6:
			break
	_force_play()
	var out: Array = []
	_key(KEY_W, true)
	for i in marks.size():
		var mark_c: float = gap.chain_c(marks[i])
		var pressed := false
		var released := false
		var opened := false
		var air := 0
		var held_frames := 0
		var rose := false
		for f in 300:
			await physics_frame
			if explorer.gliding:
				opened = true
			if not pressed:
				if explorer.is_on_floor() and gap.chain_c(explorer.global_position) <= mark_c:
					pressed = true
					_press_jump("keyboard")
					continue
				continue
			if explorer.is_on_floor():
				if air > 3:
					break
				continue
			air += 1
			held_frames += 1
			if not released and kind == "tap" and held_frames >= 2:
				released = true
				_release_jump("keyboard")
			if explorer.velocity.y > 1.0:
				rose = true
			if not released and kind == "held" and rose and explorer.velocity.y <= 0.0:
				released = true
				_release_jump("keyboard")
		if not released:
			_release_jump("keyboard")
		var v: Vector3 = explorer.global_position
		out.append({"landed": explorer.is_on_floor(), "y": v.y, "want": float(tops[i]), "c": gap.chain_c(v), "lo": bands[i].x, "hi": bands[i].y, "leaf": opened})
		for f in 3:
			await physics_frame
	_key(KEY_W, false)
	await _stand_still()
	return out


func _climb_checks() -> void:
	_force_play()
	game.island.hour.apply_hour(hour, false)
	await _seconds(0.3)
	for kind in ["tap", "held"]:
		var res: Array = await _climb(kind)
		var clean := 0
		for i in res.size():
			var r: Dictionary = res[i]
			var inside: float = minf(r.c - float(r.lo), float(r.hi) - r.c)
			var ok: bool = r.landed and absf(r.y - float(r.want)) < 0.12 and inside >= 0.1
			print("CLIMB689 kind=%s jump=%d landed=%s y=%.2f want=%.2f c=%.2f band=%.1f..%.1f inside=%.2f leaf=%s" % [kind, i + 1, str(r.landed), r.y, r.want, r.c, r.lo, r.hi, inside, str(r.leaf)])
			_check(ok, "%s climb: jump %d lands on tread %d, %.2f m inside its near edge (y %.2f, wanted %.2f)" % [kind, i + 1, i + 1, inside, r.y, r.want])
			_check(not r.leaf, "%s climb: jump %d needs no leaf" % [kind, i + 1])
			if ok:
				clean += 1
		_check(clean == res.size() and clean == 5, "%s climb: all %d jumps from the ground land cleanly and she stands on the take-off ledge" % [kind, clean])


func _on_terrace(c: Dictionary) -> bool:
	var ll: Vector3 = c.land_local
	return c.ok and absf(ll.y - gap.TOP) < 0.18 and ll.z <= gap.land_edge_z + 0.05 and ll.z >= gap.land_edge_z - gap.LAND_D - 0.05 \
		and absf(ll.x) <= gap.LAND_W * 0.5 + 0.05


func _print_arc(label: String, c: Dictionary) -> void:
	var s: Array = c.samples
	var step := maxi(1, s.size() / 14)
	var parts: Array[String] = []
	for i in range(0, s.size(), step):
		parts.append("%.2f:%.2f:%.2f:%.2f" % [s[i].t, s[i].y - gap.ground_y, s[i].vy, s[i].vh])
	print("ARC686 case=%s t:y:vy:vh %s" % [label, " ".join(parts)])
	print("GLIDE686 case=%s land_from_edge=%.2f m land_above_ground=%.2f m glide_time=%.2f s total_time=%.2f s sink=%.2f m/s carry=%.2f m/s glided=%s" % [
		label, c.cross_from_edge, c.land_y, c.glide_time, c.total_time, c.sink, c.carry, str(c.glided)])


func _gap_checks() -> void:
	_force_play()
	var why := ""
	if is_instance_valid(game.star_lantern) and game.star_lantern.carrying:
		why += "lantern "
	for item: LessonStation in game.island.lessons:
		if item.carrying >= 0:
			why += "lesson:%s at %s " % [str(item.definition.get("id", "?")), str(item.global_position)]
	if is_instance_valid(game.entry_beat):
		why += "entry "
	if why != "":
		print("GLIDE689 carrying at gap start: %s" % why)
	game.island.hour.apply_hour(hour, false)
	await _seconds(0.5)
	# --- still 0: the climb chain from the ground (689a)
	if stills:
		_force_play()
		explorer.velocity = Vector3.ZERO
		explorer.gliding = false
		explorer.global_position = gap.approach_point()
		explorer.rotation.y = gap.climb_yaw()
		explorer.look_pitch = 0.06
		explorer._chase_started = false
		for i in 40:
			await physics_frame
		await _frames(10)
		await _snap("689a-%s-00-climb" % hour)
	# --- still 1: the take-off point
	await _place(gap.to_world(Vector3(0.0, gap.TOP + 0.06, gap.take_edge_z + 0.6)), gap.rotation.y)
	explorer.look_pitch = -0.16
	await _frames(30)
	if stills:
		await _snap("689a-%s-01-takeoff" % hour)

	# --- plain jump: the maximum ordinary jump (held to the apex, then let go)
	var plain := await _run_case(true, false, true)
	_print_arc("plain", plain)
	await _stand_still()
	_check(plain.glided == false, "Plain jump: no leaf opens when the button is let go at the apex")
	_check(not _on_terrace(plain), "Plain jump: the gap is not clearable (lands %.2f m past the edge, %.2f m below the terrace top)" % [
		plain.cross_from_edge, gap.TOP - plain.land_y])
	_check(plain.ok and plain.land_y < gap.TOP - 1.0, "Plain jump: the fall below the gap ends safely on the ground (y %.2f)" % plain.land_y)

	# --- the glide across, with the arc sampled
	await _stand_still()
	var glide := await _run_case(true, true, false)
	_print_arc("glide", glide)
	await _stand_still()
	_check(glide.glided, "Glide: a held jump over the gap opens the leaf")
	_check(_on_terrace(glide), "Glide: the gap is cleared and she lands on the terrace (%.2f m from the take-off edge)" % glide.cross_from_edge)
	_check(glide.sink > SINK_MIN and glide.sink < SINK_MAX, "Glide: sink %.2f m/s inside %.2f-%.2f" % [glide.sink, SINK_MIN, SINK_MAX])
	_check(glide.carry > CARRY_MIN and glide.carry < CARRY_MAX, "Glide: forward %.2f m/s inside %.2f-%.2f" % [glide.carry, CARRY_MIN, CARRY_MAX])
	_check(glide.glide_time > 0.0 and glide.glide_time <= LIMIT + 0.08, "Glide: the glide lasted %.2f s, inside the %.1f s limit" % [glide.glide_time, LIMIT])
	# 689a: the lantern stands clear of the landing line, and the leaf reads.
	var lp: Vector3 = _local(gap.lantern_point())
	_check(absf(lp.x) >= 1.0 and lp.z <= gap.land_edge_z - 3.99 - 1.0, "The lantern stands clear of the landing line (%.2f m to the side, %.2f m behind the 3.99 m landing)" % [absf(lp.x), absf(lp.z - (gap.land_edge_z - 3.99))])
	_check(explorer.GLIDE_LEAF_FORWARD <= -0.5, "The leaf is carried %.2f m ahead of her feet so it shows in the glide" % absf(explorer.GLIDE_LEAF_FORWARD))
	var motes = explorer.get("glide_motes")
	if stills:
		# --- still 4: the reward on the far side (lantern zap through the real key)
		var lamp: Vector3 = gap.lantern_point()
		var face_local := Vector3(gap.LAMP_SIDE, gap.TOP + 0.06, gap.land_edge_z - gap.LAMP_BACK + 2.6)
		await _place(gap.to_world(face_local), gap.rotation.y + PI)
		game.hud.clear_hint()
		await _seconds(0.3)
		_aim_shot_at(lamp)
		await _frames(6)
		_key(KEY_E, true)
		await _frames(5)
		_key(KEY_E, false)
		await _frames(30)
		await _snap("689a-%s-04-reward" % hour)
		_check(bool(gap.lit), "Reward: the wind lantern lights on a real zap (%s)" % hour)
	else:
		# Real zap: stand 2.6 m in front of the lantern, aim the shot, press E.
		var lamp: Vector3 = gap.lantern_point()
		var face_local := Vector3(gap.LAMP_SIDE, gap.TOP + 0.06, gap.land_edge_z - gap.LAMP_BACK + 2.6)
		await _place(gap.to_world(face_local), gap.rotation.y + PI)
		game.hud.clear_hint()
		await _seconds(0.3)
		_aim_shot_at(lamp)
		await _frames(6)
		_key(KEY_E, true)
		await _frames(5)
		_key(KEY_E, false)
		await _frames(30)
		_check(bool(gap.lit), "Reward: the wind lantern lights on a real zap")

	# --- the time limit: jump from the take-off platform, steer off the side, hold jump
	await _place(gap.to_world(Vector3(0.0, gap.TOP + 0.06, 0.0)), gap.rotation.y)
	await _stand_still()
	_press_jump("keyboard")
	var open_t := -1.0
	var close_t := -1.0
	var opened := false
	_key(KEY_D, true)
	var t0 := Time.get_ticks_usec()
	for i in 400:
		await physics_frame
		var t := (Time.get_ticks_usec() - t0) / 1000000.0
		if explorer.gliding and not opened:
			opened = true
			open_t = t
		if opened and not explorer.gliding and close_t < 0.0:
			close_t = t
			break
	var limit_floor: bool = explorer.is_on_floor()
	_key(KEY_D, false)
	_release_jump("keyboard")
	var limit_glide := close_t - open_t
	print("GLIDE686 limit glide_s=%.2f ended_in_air=%s floor_at_end=%s" % [limit_glide, str(not limit_floor), str(limit_floor)])
	_check(opened and not limit_floor, "Time limit: the leaf opens and closes while she is still in the air")
	_check(limit_glide > LIMIT - 0.08 and limit_glide < LIMIT + 0.12, "Time limit: the glide ends after %.2f s (chosen %.1f s)" % [limit_glide, LIMIT])
	# Holding jump through the rest of the fall must not open it again.
	var reopened := false
	for i in 40:
		await physics_frame
		if explorer.gliding:
			reopened = true
	_release_jump("keyboard")
	_check(not reopened, "Time limit: a spent leaf does not open again in the same air time")
	await _stand_still()
	_check(not explorer.gliding and not explorer.sail.visible, "Landing ends the glide and closes the leaf")

	# --- release ends the glide
	await _place(gap.to_world(Vector3(0.0, gap.TOP + 0.06, gap.take_edge_z + 1.0)), gap.rotation.y)
	await _stand_still()
	_press_jump("keyboard")
	for i in 120:
		if explorer.gliding:
			break
		await physics_frame
	_check(explorer.gliding, "Release: the leaf is open before letting go")
	_release_jump("keyboard")
	await _frames(2)
	var released_open: bool = explorer.gliding
	var released_sail: bool = explorer.sail.visible
	_check(not released_open and not released_sail, "Release: letting go of jump ends the glide at once (gliding=%s sail=%s)" % [str(released_open), str(released_sail)])
	_press_jump("keyboard")
	await _frames(20)
	var reopened2: bool = explorer.gliding
	_release_jump("keyboard")
	_check(not reopened2, "Release: pressing jump again in the same fall does not reopen the leaf")
	await _stand_still()

	# --- reduced motion: same sink, same carry, no lean, no motes
	await _stand_still()
	if motes != null:
		explorer.reduced_motion = true
		await _stand_still()
		var calm := await _run_case(true, true, false)
		_print_arc("calm", calm)
		await _stand_still()
		var calm_motes: bool = is_instance_valid(motes) and motes.visible
		explorer.reduced_motion = false
		await _stand_still()
		_check(calm.glided and _on_terrace(calm), "Reduced motion: the glide still crosses the gap (%.2f m)" % calm.cross_from_edge)
		_check(calm.sink > SINK_MIN and calm.sink < SINK_MAX and absf(calm.sink - glide.sink) < 0.12, "Reduced motion: sink %.2f m/s against %.2f m/s" % [calm.sink, glide.sink])
		_check(calm.carry > CARRY_MIN and calm.carry < CARRY_MAX and absf(calm.carry - glide.carry) < 0.5, "Reduced motion: forward %.2f m/s against %.2f m/s" % [calm.carry, glide.carry])
		var calm_lean := 0.0
		var still_motes := false
		for s in calm.samples:
			pass
		# Re-run a short calm glide to read the body lean while it is held.
		await _place(gap.to_world(Vector3(0.0, gap.TOP + 0.06, 0.0)), gap.rotation.y)
		explorer.reduced_motion = true
		_press_jump("keyboard")
		for i in 120:
			await physics_frame
			if explorer.gliding:
				break
		if explorer.gliding:
			await _frames(12)
			calm_lean = absf(explorer.body.rotation.x)
			still_motes = is_instance_valid(motes) and motes.visible
		_release_jump("keyboard")
		explorer.reduced_motion = false
		await _stand_still()
		_check(calm_lean < 0.03, "Reduced motion: no lean on the body (%.3f rad)" % calm_lean)
		_check(not still_motes and is_instance_valid(motes), "Reduced motion: no motes are drawn")
		# And motes are drawn when motion is on.
		await _place(gap.to_world(Vector3(0.0, gap.TOP + 0.06, 0.0)), gap.rotation.y)
		_press_jump("keyboard")
		for i in 120:
			await physics_frame
			if explorer.gliding:
				break
		await _frames(8)
		var live_motes: bool = is_instance_valid(motes) and motes.visible and explorer.gliding
		var live_lean: float = absf(explorer.body.rotation.x)
		_release_jump("keyboard")
		await _stand_still()
		_check(live_motes, "The leaf motes are drawn while gliding with motion on")
		_check(live_lean > 0.08, "The body leans while gliding with motion on (%.3f rad)" % live_lean)
	else:
		_check(false, "Reduced motion: the explorer has no glide motes node (glide_motes)")
		_check(false, "The leaf motes are drawn while gliding with motion on")

	# --- pad and touch held jump glide too
	for kind in ["pad", "touch"]:
		await _place(gap.to_world(Vector3(0.0, gap.TOP + 0.06, 0.0)), gap.rotation.y)
		await _stand_still()
		var before: int = explorer.glide_starts
		_press_jump(kind)
		for i in 120:
			if explorer.gliding:
				break
			await physics_frame
		var on_sail: bool = explorer.gliding and explorer.sail.visible
		_check(explorer.gliding and explorer.glide_starts == before + 1 and on_sail, "%s: a held jump opens the glide and the leaf" % kind)
		_release_jump(kind)
		await _frames(3)
		_check(not explorer.gliding, "%s: releasing ends the glide" % kind)
		await _stand_still()

	# --- stills 2 and 3: mid-glide over the gap, and the landing
	if stills:
		await _place(gap.to_world(Vector3(0.0, gap.TOP + 0.06, gap.take_edge_z + 1.0)), gap.rotation.y)
		await _stand_still()
		_key(KEY_W, true)
		await _frames(6)
		_press_jump("keyboard")
		var mid_done := false
		var land_done := false
		for i in 400:
			await physics_frame
			if explorer.gliding and not mid_done and _local(explorer.global_position).z < gap.take_edge_z - 4.2:
				mid_done = true
				explorer.camera_push = Vector3.ZERO
				await _snap("689a-%s-02-glide" % hour)
			if not explorer.is_on_floor():
				continue
			if mid_done and i > 30:
				land_done = true
				break
		_key(KEY_W, false)
		_release_jump("keyboard")
		await _frames(4)
		await _snap("689a-%s-03-landed" % hour)
		print("GLIDE686 stills hour=%s takeoff=1 mid=%s landed=%s report=%s" % [hour, str(mid_done), str(land_done), str(_on_terrace({"ok": true, "land_local": _local(explorer.global_position)}))])
