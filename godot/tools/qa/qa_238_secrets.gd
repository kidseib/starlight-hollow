extends "res://tools/qa/qa_base.gd"

## Piece 238: six small things to find, one per place, and the proof that each is
## where it says, that its prompt shows only inside its own reach, that a held
## hand takes it, that the save keeps it over a quit and a relaunch, and that the
## Falls one can only be reached on the sail.
##
##   <godot> --path godot --resolution 1920x1080 --audio-driver Dummy \
##     --qa-no-focus-pause --script res://tools/qa/qa_238_secrets.gd -- <out>
##
## The second process (`STARLIGHT_QA_RESUME=1` on the same save base) reads every
## flag back and finds every prop gone.

const FINDS := [
	{"zone": "meadow", "flag": "find-meadow-rock", "shot": "238-01-meadow-rock"},
	{"zone": "meadow", "flag": "find-market-stall", "shot": "238-02-market-drop"},
	{"zone": "falls", "flag": "find-falls-wind", "shot": "238-03-falls-ledge"},
	{"zone": "peaks", "flag": "find-peaks-cairn", "shot": "238-04-peaks-cairn"},
	{"zone": "words", "flag": "find-words-shade", "shot": "238-05-words-shade"},
	{"zone": "cove", "flag": "find-cove-pool", "shot": "238-06-cove-pool"},
]
## Where a child stands when she spots it: six metres back, on the ground, from
## the trail side. The stills are all taken from there.
const SPOT_GAP := 6.0
## Inside the prop's own 2.2 m reach, and outside it.
const NEAR_GAP := 1.8
const FAR_GAP := 3.0
const DRAWN_MIN := 200
const LINE := "One sunbeam! Mossy Puff sneezed it out. Two more to find!"

var tag := "run"
var taken_flags: Array[String] = []
var still_card := true


func _scenario() -> void:
	tag = OS.get_environment("STARLIGHT_QA_TAG")
	if tag.is_empty():
		tag = "run"
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _wait_control()
	_ensure_playing()
	game.progress.story["opening-lantern-ask"] = false
	game.progress.story["star-lantern-lit"] = true
	game.progress.story["star-wick"] = true
	game.progress.write()
	await _seconds(0.4)
	print("S238_SAVE base=%s tag=%s" % [str(game.save_base), tag])
	if OS.get_environment("STARLIGHT_QA_RESUME") == "1":
		await _resume_check()
		_allow_early_exit()
		return
	if OS.get_environment("STARLIGHT_QA_MEASURE") == "1":
		await _glide_measure()
		print("S238_MEASURE_DONE")
		_allow_early_exit()
		return
	if OS.get_environment("STARLIGHT_QA_STILLS") == "1":
		for entry: Dictionary in FINDS:
			await _visit_still(entry)
		print("S238_STILLS_DONE")
		_allow_early_exit()
		return
	# The prompt rule first, on a find nobody has taken yet: its prompt only exists
	# while the thing is on the ground.
	await _prompt_rule()
	for entry: Dictionary in FINDS:
		await _visit_and_take(entry)
	await _glide_proof()
	print("S238_DONE taken=%s" % str(taken_flags))
	_complete()


## One find: the still from where a child spots it, the prompt only inside its
## reach, the held hand, the flag, and the prop gone.
func _visit_and_take(entry: Dictionary) -> void:
	var zone := String(entry.zone)
	if zone != game.island.id:
		var ok := await _go(zone)
		_check(ok, "The child reaches %s" % zone)
		await _seconds(0.4)
	var node := _find_by_flag(String(entry.flag))
	_check(is_instance_valid(node), "The %s find stands in %s" % [entry.flag, zone])
	if not is_instance_valid(node):
		return
	var here: Vector3 = node.centre()
	print("S238_PLACE flag=%s zone=%s at=%s group=%d" % [
		entry.flag, zone, str(here.round()), root.get_tree().get_nodes_in_group("found_secret").size(),
	])
	# The still: six metres back, on the ground, aimed at it, from the side a
	# child walks in from. The wind ledge has no six-metre stand of its own, so
	# its still is taken from the perch rim, which is where the child first sees
	# it — and that stand is also its out-of-reach case.
	var away := _approach(here)
	var on_ledge := bool(node.spec.get("on_top", false))
	await _frame_find(node)
	await _pause_quiet()
	_report_aim(node)
	_report_size(node, String(entry.shot))
	await _capture("%s-%s" % [entry.shot, tag])
	_report_frame_size(String(entry.shot))
	_crop_find(node, String(entry.shot))
	# Outside its own reach: no line. On the ledge the far stand is the same ledge
	# stand, because there is nowhere off it to stand.
	var far_spot := here + away * FAR_GAP
	if on_ledge:
		far_spot = here - _outward(node) * 3.2
	await _stand_at(far_spot, here + Vector3.UP * 0.25, on_ledge)
	await _frames(3)
	var far_prompt := str(game.hud.prompt_text)
	print("S238_RANGE flag=%s gap=%.2f far_prompt='%s'" % [entry.flag, FAR_GAP, far_prompt])
	_check(far_prompt == "", "At %.1f m the %s find shows no prompt ('%s')" % [FAR_GAP, entry.flag, far_prompt])
	# Inside its reach: one line, four words.
	await _stand_at(here + away * NEAR_GAP if not on_ledge else here - _outward(node) * NEAR_GAP, here + Vector3.UP * 0.20, on_ledge)
	await _frames(4)
	var near_prompt := str(game.hud.prompt_text)
	print("S238_PROMPT flag=%s gap=%.2f prompt='%s'" % [entry.flag, NEAR_GAP, near_prompt])
	_check(near_prompt.contains("Hold"), "At %.1f m the %s find asks for a hold ('%s')" % [NEAR_GAP, entry.flag, near_prompt])
	_check(near_prompt.split(" ", false).size() <= 12, "The line stays short (%d words)" % near_prompt.split(" ", false).size())
	# A tap is not enough; a held hand takes it.
	await _tap(KEY_E)
	await _seconds(0.2)
	_check(not bool(node.taken), "A tap does not take the %s find" % entry.flag)
	# The lift fires 0.8 s into the hold, so the chime is read on the frame it
	# answers and not after it has already finished.
	# 637: Godot releases every pressed key and action when the window loses
	# focus (`scene_tree.cpp`, NOTIFICATION_APPLICATION_FOCUS_OUT ->
	# `Input.release_pressed_events()`), so a desktop focus-out during the hold
	# drops this injected key press and the game's hold decays (`found_secret.
	# _process` reads `explorer.zap_held()`). The probe still holds the key:
	# each frame it reads the game's own hold state (`node.holding()`, `node.
	# hold`) and, if the game no longer sees the hand as held, sends the same
	# key down again and keeps holding until the lift fires. The loop cap is
	# 600 physics frames (10 s) of waiting for the game's own hold to reach 1.0
	# (0.8 s of pressed time); it is not a wider tolerance and a miss still
	# fails the check below.
	await _key(KEY_E, true)
	var chime_playing := false
	var chime_length := 0.0
	var max_hold := 0.0
	var held_frames := 0
	var represses := 0
	for i in 600:
		await physics_frame
		max_hold = maxf(max_hold, float(node.hold))
		if bool(node.taken):
			chime_playing = bool(game.sound.effects.playing)
			if is_instance_valid(game.sound.effects.stream):
				chime_length = game.sound.effects.stream.get_length()
			break
		if bool(node.holding()):
			held_frames += 1
		else:
			_key(KEY_E, true)
			represses += 1
	await _key(KEY_E, false)
	await _seconds(0.25)
	print("S238_HOLD flag=%s held_frames=%d max_hold=%.2f represses=%d taken=%s" % [
		entry.flag, held_frames, max_hold, represses, str(bool(node.taken))])
	_check(bool(node.taken), "A held hand takes the %s find" % entry.flag)
	_check(bool(game.progress.story.get(String(entry.flag), false)), "The save holds %s" % entry.flag)
	_check(_disk_has(String(entry.flag)), "The save file on disk holds %s" % entry.flag)
	# The pop takes 0.38 s, so the prop is still on screen just after the lift.
	await _seconds(0.6)
	_check(not bool(node.visible), "The %s find leaves the ground" % entry.flag)
	# One small pleasant thing: the chime. The effects player was asked, on the
	# frame it answered, which clip it was playing — so this is the sound and not
	# a flag.
	print("S238_CHIME flag=%s playing=%s length=%.2f" % [entry.flag, str(chime_playing), chime_length])
	_check(chime_playing and absf(chime_length - 0.55) < 0.06, "The find answers with the chime (%.2f s, playing=%s)" % [chime_length, str(chime_playing)])
	taken_flags.append(String(entry.flag))
	await _seconds(0.2)


## The glide-only find, measured against the ledge's own geometry.
##
## The nearest standing spot is the wind perch's top, two metres above the ledge.
## Two flights are measured with the ledge's stone switched off first, so nothing
## can stop either one: the distance at which a plain jump's feet pass the ledge's
## height, and the distance at which the sail's do. The ledge then has to stand
## beyond the first and inside the second — and a third flight, with the stone\n## switched back on, has to land on it.
func _glide_proof() -> void:
	var ok := await _go("falls")
	_check(ok, "The child reaches the Falls for the ledge proof")
	await _seconds(0.5)
	var ledge: Node3D = game.island.get("find_ledge")
	var perch: Node3D = game.island.get("wind_perch")
	_check(is_instance_valid(ledge), "The wind ledge is built in the Falls")
	_check(is_instance_valid(perch), "The wind perch is there to jump from")
	if not is_instance_valid(ledge) or not is_instance_valid(perch):
		return
	var geo := _ledge_geometry(ledge, perch)
	# The two reaches in open air, with the stone switched off so nothing can
	# stop either flight: where each one's feet pass the ledge's height.
	set_ledge_solid(false)
	var plain := await _flight(geo, false, 0.0)
	var sailed := await _flight(geo, true, 0.0)
	set_ledge_solid(true)
	# And the landing itself: the sail carried over the gap and let go above the
	# ledge, which is how every glide in this game ends.
	var release := float(geo.near) + (float(geo.far) - float(geo.near)) * 0.45
	var landed := await _flight(geo, true, release)
	_check(not bool(plain.glided), "A plain jump never opens the sail")
	_check(bool(sailed.glided), "Holding the jump opens the sail")
	_check(float(plain.cross) < float(geo.near) - 1.0, "A plain jump crosses the ledge height %.2f m short of its near edge" % [float(geo.near) - float(plain.cross)])
	_check(float(plain.land_y) < float(geo.top) - 1.0, "A plain jump lands %.2f m below the ledge top, on the Falls floor" % [float(geo.top) - float(plain.land_y)])
	_check(float(sailed.cross) > float(geo.near), "The sail is still %.2f m above the ledge top when it crosses the near edge" % [float(geo.top) - 0.0])
	_check(bool(landed.on_ledge), "Let go above the ledge, the sail lands on it (y=%.2f, top=%.2f)" % [float(landed.land_y), float(geo.top)])
	print("S238_GLIDE top=%.2f near=%.2f far=%.2f release=%.2f | plain cross=%.2f land_y=%.2f glided=%s | sail cross=%.2f land_y=%.2f | sail_landed_on=%s" % [
		float(geo.top), float(geo.near), float(geo.far), release,
		float(plain.cross), float(plain.land_y), str(plain.glided),
		float(sailed.cross), float(sailed.land_y), str(landed.on_ledge),
	])


## Measure-only run: the two crossings with the stone switched off, so the ledge
## width can be set from numbers instead of from arithmetic.
func _glide_measure() -> void:
	var ok := await _go("falls")
	_check(ok, "The child reaches the Falls for the measurement")
	await _seconds(0.5)
	var ledge: Node3D = game.island.get("find_ledge")
	var perch: Node3D = game.island.get("wind_perch")
	if not is_instance_valid(ledge) or not is_instance_valid(perch):
		return
	var geo := _ledge_geometry(ledge, perch)
	set_ledge_solid(false)
	var plain := await _flight(geo, false, 0.0)
	var sailed := await _flight(geo, true, 0.0)
	set_ledge_solid(true)
	print("S238_MEASURE top=%.2f near=%.2f far=%.2f plain_cross=%.2f plain_y=%.2f sail_cross=%.2f sail_y=%.2f" % [
		float(geo.top), float(geo.near), float(geo.far),
		float(plain.cross), float(plain.land_y), float(sailed.cross), float(sailed.land_y),
	])


## The ledge's own distances from the take-off on the perch's rim, and its top.
func _ledge_geometry(ledge: Node3D, perch: Node3D) -> Dictionary:
	var top := float(ledge.get_meta("top", 0.0))
	var perch_top: float = perch.position.y + 6.45
	var centre := Vector2(ledge.position.x - perch.position.x, ledge.position.z - perch.position.z)
	var span := centre.length()
	var dir := centre.normalized()
	var depth := float(game.island.FIND_LEDGE_SIZE.y)
	# The rim is 1.55 m out from the perch's centre, along the line to the ledge.
	return {
		"top": top,
		"perch_top": perch_top,
		"rim": Vector3(perch.position.x + dir.x * 1.55, perch_top + 0.05, perch.position.z + dir.y * 1.55),
		"dir": dir,
		"target": Vector3(ledge.position.x, top, ledge.position.z),
		"near": span - depth * 0.5 - 1.55,
		"far": span + depth * 0.5 - 1.55,
		"span": span,
	}


## Switch the ledge's stone off, or back on, without rebuilding the zone: the
## mesh is hidden and its body leaves the collision world.
func set_ledge_solid(on: bool) -> void:
	var ledge: Node3D = game.island.get("find_ledge")
	if not is_instance_valid(ledge):
		return
	ledge.visible = on
	var body := ledge.get_node_or_null("FindLedgeBody") as StaticBody3D
	if body != null:
		body.collision_layer = 1 if on else 0


## One flight from the perch's rim: run up, press the jump at the rim, and record
## the distance at which the child's feet pass the ledge's height, plus where she
## finally lands. `hold` keeps the jump down for the whole flight (the sail); a
## 10-frame press is a jump, because the sail needs 0.18 s of a held button.
func _flight(geo: Dictionary, hold: bool, release_at := 0.0) -> Dictionary:
	var rim: Vector3 = geo.rim
	var dir: Vector2 = geo.dir
	var top := float(geo.top)
	var back := Vector3(rim.x - dir.x * 1.5, rim.y, rim.z - dir.y * 1.5)
	explorer.global_position = back
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _frames(8)
	_aim_at(geo.target)
	await _frames(4)
	_key(KEY_W, true)
	var pressed := false
	var space_held := false
	var glided := false
	var cross := -1.0
	var land_y := -99.0
	var frames := 0
	var rekeys := 0
	while frames < 210:
		await physics_frame
		frames += 1
		# 637: a desktop focus-out makes Godot release every pressed key
		# (`scene_tree.cpp`, NOTIFICATION_APPLICATION_FOCUS_OUT ->
		# `Input.release_pressed_events()`). The probe still means to hold W
		# and, once the jump is pressed, jump: put a dropped key back down.
		if not Input.is_action_pressed("forward"):
			_key(KEY_W, true)
			rekeys += 1
		if space_held and not Input.is_action_pressed("jump"):
			_key(KEY_SPACE, true)
			rekeys += 1
		var from_rim := Vector2(explorer.global_position.x - rim.x, explorer.global_position.z - rim.z)
		if bool(explorer.gliding):
			glided = true
		if cross < 0.0 and from_rim.length() > 0.01 and explorer.global_position.y < top:
			cross = from_rim.length()
		if not pressed and from_rim.length() < 0.40:
			_key(KEY_SPACE, true)
			pressed = true
			space_held = true
			if not hold:
				await _frames(10)
				_key(KEY_SPACE, false)
				space_held = false
		if hold and release_at > 0.0 and from_rim.length() > release_at:
			_key(KEY_SPACE, false)
			space_held = false
			hold = false
		if explorer.is_on_floor() and frames > 24:
			land_y = explorer.global_position.y
			break
	_key(KEY_SPACE, false)
	_key(KEY_W, false)
	await _frames(6)
	if land_y < -90.0:
		land_y = explorer.global_position.y
	var landed := Vector2(explorer.global_position.x - geo.target.x, explorer.global_position.z - geo.target.z).length()
	var on_ledge := absf(land_y - top) < 0.45 and landed < float(game.island.FIND_LEDGE_SIZE.y)
	print("S238_FLIGHT hold=%s pressed=%s glided=%s cross=%.2f land_y=%.2f on_ledge=%s end=%s rekeys=%d" % [
		str(hold), str(pressed), str(glided), cross, land_y, str(on_ledge),
		str(explorer.global_position.round()), rekeys,
	])
	return {"cross": cross, "land_y": land_y, "on_ledge": on_ledge, "glided": glided}


## 232's rule, as 581 item 4 amended it, measured on a find's own prompt: a caption
## timer with no card on screen must not hold it, and a card that is really up must
## not hold it down either (the card now sits above the prompt band).
func _prompt_rule() -> void:
	var ok := await _go("meadow")
	_check(ok, "The child reaches the Meadow for the prompt rule")
	await _seconds(0.4)
	var node := _find_by_flag("find-meadow-rock")
	if not is_instance_valid(node):
		_check(false, "The meadow stone is in the tree for the prompt rule")
		return
	await _stand_at(node.centre() + _approach(node.centre()) * 2.0, node.centre() + Vector3.UP * 0.2)
	# A. Captions off: the timer runs, no card can be up, and the prompt is drawn.
	game.hud.captions_enabled = false
	game.hud.caption_time = 0.0
	game.hud.say(LINE, 3.0)
	await _frames(3)
	_check(not str(game.hud.prompt_text).is_empty(), "A: the find still offers its line")
	_check(float(game.hud.caption_time) > 0.0, "A: a caption timer is running")
	_check(not game.hud.caption_card.visible, "A: no caption card is on screen")
	var blocked: int = await _prompt_pixels("")
	print("S238_DRAW tag=blocked caption_time=%.2f card=%s px=%d drawn=%s" % [
		float(game.hud.caption_time), str(game.hud.caption_card.visible), blocked, str(blocked > DRAWN_MIN),
	])
	_check(blocked > DRAWN_MIN, "A: the prompt is drawn while no caption is on screen (%d px)" % blocked)
	# B. A real card on screen leaves the prompt drawn (581 item 4: the card sits
	# above the prompt band and the prompt stays up under it).
	game.hud.captions_enabled = true
	game.hud.caption_time = 0.0
	game.hud.say(LINE, 3.0)
	for i in 30:
		await _frames(1)
		if game.hud.caption_card.visible:
			break
	_check(game.hud.caption_card.visible, "B: the caption card is on screen")
	var carded: int = await _prompt_pixels("")
	print("S238_DRAW tag=card_up caption_time=%.2f card=%s px=%d drawn=%s" % [
		float(game.hud.caption_time), str(game.hud.caption_card.visible), carded, str(carded > DRAWN_MIN),
	])
	_check(carded > DRAWN_MIN, "B: the prompt is still drawn while a visible caption is up (%d px; 581 reversed the old rule)" % carded)
	# C. The card goes and the prompt comes back, with a still of the frame.
	game.hud.advance_caption()
	for i in 420:
		if not game.hud.caption_card.visible:
			break
		await _frames(1)
	var drained: int = await _prompt_pixels("238-07-prompt-card-%s" % tag)
	print("S238_DRAW tag=drained caption_time=%.2f card=%s px=%d drawn=%s" % [
		float(game.hud.caption_time), str(game.hud.caption_card.visible), drained, str(drained > DRAWN_MIN),
	])
	_check(drained > DRAWN_MIN, "C: the prompt is drawn again once the card is gone (%d px)" % drained)
	_check(not still_card, "C: the frame the still was taken on had no card")


func _resume_check() -> void:
	await _seconds(0.8)
	var all_kept := true
	for entry: Dictionary in FINDS:
		var flag := String(entry.flag)
		var kept := bool(game.progress.story.get(flag, false))
		var node := _find_by_flag(flag)
		var gone: bool = (not is_instance_valid(node)) or (not bool(node.visible)) or bool(node.taken)
		_check(kept, "A resumed save still holds %s" % flag)
		_check(gone, "A resumed boot finds no %s on the ground" % flag)
		all_kept = all_kept and kept and gone
		print("S238_RESUME flag=%s kept=%s node=%s gone=%s" % [
			flag, str(kept), str(is_instance_valid(node)), str(gone),
		])
	_check(all_kept, "All six finds survive the quit and the relaunch")


# --- helpers ---------------------------------------------------------------


func _find_by_flag(flag: String) -> Node3D:
	for node in root.get_tree().get_nodes_in_group("found_secret"):
		if not is_instance_valid(node) or not node.is_inside_tree():
			continue
		if str(node.flag) == flag and String(node.spec.get("zone", "")) == game.island.id:
			return node
	return null


## The direction a child walks in from. Level ground first, then the side the
## zone's middle is: the first stand tried was up a bank five metres above the
## Meadow stone, so the still looked down into a dip and the thing read at half
## the size it has from the trail.
func _approach(here: Vector3, radius := 5.5) -> Vector3:
	var best := Vector3(0.0, 0.0, 1.0)
	var best_score := 1.0e9
	for i in 24:
		var angle := TAU * float(i) / 24.0
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var p := here + dir * radius
		var ground := float(GroundProbe.height(game.island, p.x, p.z, here.y))
		var slope := absf(ground - here.y)
		var to_middle := Vector2(p.x, p.z).distance_to(Vector2(0.0, 14.0))
		var score := slope * 3.0 + to_middle * 0.04
		if score < best_score:
			best_score = score
			best = dir
	return best


## Stand on the ground at a point, or on the ledge top when the find is up there,
## and aim at it.
func _stand_at(spot: Vector3, look: Vector3, on_top := false) -> void:
	var place := spot
	if on_top:
		place.y = spot.y + 0.10
	else:
		place.y = float(GroundProbe.height(game.island, spot.x, spot.z, spot.y)) + 0.10
	explorer.global_position = place
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(look)
	await _seconds(0.5)
	await _frames(6)


## A still must not carry a caption card over the thing it is a still of. An
## arrival line can be up for four seconds, so this waits for the HUD to be quiet
## rather than for half a second.
func _pause_quiet() -> void:
	for i in 400:
		if not game.hud.caption_card.visible and float(game.hud.caption_time) <= 0.0:
			break
		await _frames(1)
	await _frames(3)


## Only the six stills: the quick loop used while their framing is set.
func _visit_still(entry: Dictionary) -> void:
	var zone := String(entry.zone)
	if zone != game.island.id:
		var ok := await _go(zone)
		_check(ok, "The child reaches %s" % zone)
		await _seconds(0.4)
	var node := _find_by_flag(String(entry.flag))
	if not is_instance_valid(node):
		_check(false, "The %s find stands in %s" % [entry.flag, zone])
		return
	var here: Vector3 = node.centre()
	await _frame_find(node)
	await _pause_quiet()
	_report_aim(node)
	_report_size(node, String(entry.shot))
	await _capture("%s-%s" % [entry.shot, tag])
	_report_frame_size(String(entry.shot))
	_crop_find(node, String(entry.shot))


## Stand where a child stands when she spots it: on the ground, level with it,
## five and a half metres back, aimed at it. On the wind ledge there is no ground
## to stand on, so the stand is on the ledge itself, three metres past the find,
## which frames the find with the perch across the gap behind it.
func _frame_find(node: Node3D) -> void:
	var here: Vector3 = node.centre()
	if bool(node.spec.get("on_top", false)):
		await _stand_at(here - _outward(node) * 3.2, here + Vector3.UP * 0.25, true)
		return
	var away := _approach(here)
	await _stand_at(here + away * SPOT_GAP, here + Vector3.UP * 0.25, false)


## On the wind ledge: away from the perch, so the still shows the find with the
## perch and the gap behind it.
func _outward(node: Node3D) -> Vector3:
	var perch: Node3D = game.island.get("wind_perch")
	if not is_instance_valid(perch):
		return Vector3(1.0, 0.0, 0.0)
	var here: Vector3 = node.centre()
	return Vector3(here.x - perch.position.x, 0.0, here.z - perch.position.z).normalized()


## What the frame is actually pointed at, and how big the thing is in it.
func _report_aim(node: Node3D) -> void:
	var cam := explorer.camera
	var fwd := -cam.global_transform.basis.z
	var to: Vector3 = (node.centre() + Vector3.UP * 0.25) - cam.global_position
	print("S238_AIM flag=%s dot=%.3f cam=%s find=%s dist=%.2f visible=%s" % [
		str(node.flag), fwd.dot(to.normalized()), str(cam.global_position.round()),
		str(node.centre().round()), to.length(), str(node.is_visible_in_tree()),
	])


## The thing's height in the child's own frame, in the pixels of the saved still.
func _report_size(node: Node3D, name: String) -> void:
	var cam := explorer.camera
	var low: Vector2 = cam.unproject_position(node.centre() + Vector3.UP * 0.02)
	var high: Vector2 = cam.unproject_position(node.centre() + Vector3.UP * 0.95)
	var ratio: float = 1050.0 / game.hud.size.y
	print("S238_SIZE name=%s px=%.1f of 1050" % [name, absf(low.y - high.y) * ratio])


## A crop of the saved still, centred on the find, so the thing can be looked at
## in the frame it is supposed to be in. The full still is the piece's evidence;
## this is how the note's author reads it.
func _crop_find(node: Node3D, name: String) -> void:
	var path := out_dir.path_join("%s-%s.png" % [name, tag])
	var img := Image.load_from_file(path)
	if img == null:
		return
	var cam := explorer.camera
	var point: Vector2 = cam.unproject_position(node.centre() + Vector3.UP * 0.30)
	var ratio: Vector2 = Vector2(img.get_size()) / game.hud.size
	var at := point * ratio
	var w := 620
	var h := 460
	var x := clampi(int(at.x) - w / 2, 0, img.get_width() - w)
	var y := clampi(int(at.y) - h / 2, 0, img.get_height() - h)
	var region := img.get_region(Rect2i(x, y, w, h))
	region.save_png(out_dir.path_join("%s-find-%s.png" % [name, tag]))
	print("S238_AT name=%s px=%s crop=%s" % [name, str(at.round()), str(Vector2i(x, y))])


func _report_frame_size(name: String) -> void:
	var path := out_dir.path_join("%s-%s.png" % [name, tag])
	var image := Image.load_from_file(path)
	if image == null:
		return
	print("S238_SHOT name=%s size=%s hud=%s" % [name, str(image.get_size()), str(game.hud.size)])


func _disk_has(flag: String) -> bool:
	# The save writes to the slot of `revision % 2`, so both are read.
	for slot in 2:
		var file := FileAccess.open(game.progress._slot_path(slot), FileAccess.READ)
		if file == null:
			continue
		var text := file.get_as_text()
		file.close()
		if text.contains(flag):
			return true
	return false


func _prompt_pixels(shot: String) -> int:
	await _frames(1)
	var kept: String = str(game.hud.prompt_text)
	var differing: int = await _freeze_diff(kept, "", shot)
	game.hud.set_prompt(kept)
	return differing


func _freeze_diff(before: String, after: String, shot: String) -> int:
	Engine.time_scale = 0.0
	game.set_process(false)
	await _frames(2)
	game.hud.set_prompt(before)
	game.hud.queue_redraw()
	var a: Image = await _grab()
	if not shot.is_empty() and a != null:
		still_card = game.hud.caption_card.visible
		a.save_png(out_dir.path_join(shot + ".png"))
		print("S238_SHOT name=%s size=%s card=%s" % [shot, str(a.get_size()), str(still_card)])
	game.hud.set_prompt(after)
	game.hud.queue_redraw()
	var b: Image = await _grab()
	game.set_process(true)
	Engine.time_scale = 1.0
	if a == null or b == null or a.get_size() != b.get_size():
		return -1
	var box := _badge_box(a)
	var differing := 0
	for y in range(box.position.y, min(box.end.y, a.get_height())):
		for x in range(box.position.x, min(box.end.x, a.get_width())):
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				differing += 1
	return differing


## The badge is counted in pixels, so this probe needs a drawn frame: under the
## headless renderer no frame is ever presented and the grab would wait forever
## (the suite entry is marked `window` for that reason). If it is started
## headless anyway it returns null and the pixel checks fail loudly instead of
## hanging the suite.
func _grab() -> Image:
	if DisplayServer.get_name() == "headless":
		return null
	for i in 3:
		await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _badge_box(frame: Image) -> Rect2i:
	var hud_size: Vector2 = game.hud.size
	var ratio: Vector2 = Vector2(frame.get_size()) / hud_size
	var centre := Vector2(hud_size.x * 0.5, hud_size.y - 76.0) * ratio
	var half := Vector2(460.0, 26.0) * ratio
	return Rect2i(int(centre.x - half.x), int(centre.y - half.y), int(half.x * 2.0), int(half.y * 2.0))
