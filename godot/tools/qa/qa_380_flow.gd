extends "res://tools/qa/qa_base.gd"

## Piece 380: fresh-save opening flow, child's eye.
##
## One natural run from a fresh save: the real title card, a real Play click,
## the opening cinematic (not skipped), first control, the opening story lines,
## the first ask, the first pickup, Mossy's vines, the three sunbeams, the
## Meadow's first lantern, the Grove portal and arrival in Letterleaf Grove.
## No debug shortcut, no teleport, no injected save. Every beat is timed from
## the game's own wall clock and gets one still under the output folder.

var watch: Node
var title_ticks := 0
var title_unix := 0.0
var play_ticks := 0
var play_unix := 0.0
var watch_log: Array = []


func boot_with_play() -> bool:
	# This probe presses the real Play button itself, after timing the title.
	return false


func _initialize() -> void:
	super._initialize()
	# A fresh save also needs fresh default comfort settings: the host's dev
	# settings file was left with captions off and sensitivity 1.2 by older QA
	# runs. Isolate settings under this run's own save base.
	StoragePaths.configure_test_root(base.path_join("root"))


func _ground_at(x: float, z: float) -> Vector3:
	return Vector3(x, game.world.height_at(x, z), z)


## Aim with injected mouse motion, not a direct rotation setter, so the route
## proves the child's look-then-zap path rather than a bot snap.
func _real_zap_at(point: Vector3) -> void:
	for attempt in 3:
		await _turn_to(point, 0.02)
		await _pitch_to(point)
		var forward := -explorer.camera.global_transform.basis.z
		var want := (point - explorer.camera.global_position).normalized()
		if forward.dot(want) > 0.995:
			break
		await _frames(2)
	await _frames(2)
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(16)


## A still that never changes gameplay state (the base `_capture` closes the
## title card through `_ensure_playing`, which would skip the real Play click).
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null:
		print("FLOW380 shot=%s failed=no_image" % name)
		return
	var path := out_dir.path_join(name + ".png")
	var err := image.save_png(path)
	print("FLOW380 shot=%s size=%dx%d err=%d" % [name, image.get_width(), image.get_height(), err])


func _stamp() -> float:
	return float(Time.get_ticks_msec() - play_ticks) / 1000.0 if play_ticks > 0 else -1.0


class FlowWatch:
	extends Node
	var probe
	var last_caption := ""
	var last_prompt := ""
	var last_hint := ""
	var last_zone := ""
	var last_pickups := -1
	var last_sparkles := -1
	var last_discoveries := -1
	var last_sunbeams := -1
	var last_lantern := false
	var last_star_lit := false
	var last_travel := false
	var last_active := false
	var last_entered := false
	var last_whisk := false
	var last_rescue := false

	func _process(_delta: float) -> void:
		if probe == null or not is_instance_valid(probe.game):
			return
		probe.poll(self)


func _ev(watch_obj: FlowWatch, what: String, value: String) -> void:
	var line := "FLOW380 ev=%s t_ms=%d since_play_s=%.2f unix=%.3f %s" % [
		what, Time.get_ticks_msec() - started_msec, _stamp(),
		Time.get_unix_time_from_system(), value,
	]
	watch_log.append(line)
	print(line)


func poll(w: FlowWatch) -> void:
	if not is_instance_valid(game) or not is_instance_valid(game.hud):
		return
	var hud = game.hud
	var cap := str(hud.caption.text) if is_instance_valid(hud.caption) else ""
	var cap_time := float(hud.caption_time)
	var cap_vis: bool = is_instance_valid(hud.caption_card) and hud.caption_card.visible
	if cap_time > 0.01 and cap != "" and cap != w.last_caption:
		w.last_caption = cap
		var words := cap.strip_edges().split(" ", false).size()
		_ev(w, "caption", "words=%d shown=%s text=%s" % [words, str(cap_vis), cap])
	if str(hud.prompt_text) != w.last_prompt:
		w.last_prompt = str(hud.prompt_text)
		# 581 reversed the old rule: the prompt is drawn under a caption too.
		var shown: bool = w.last_prompt != ""
		var card_up: bool = is_instance_valid(hud.caption_card) and hud.caption_card.visible
		_ev(w, "prompt", "prompt=[%s] shown_now=%s card_up=%s" % [w.last_prompt, str(shown), str(card_up)])
	if str(hud.hint_text) != w.last_hint:
		w.last_hint = str(hud.hint_text)
		_ev(w, "hint", "hint=[%s]" % w.last_hint)
	if is_instance_valid(explorer) and explorer.active != w.last_active:
		w.last_active = explorer.active
		_ev(w, "active", "active=%s time_to_control_ms=%d" % [str(w.last_active), int(game.time_to_control_ms)])
	if bool(game.entered) != w.last_entered:
		w.last_entered = bool(game.entered)
		_ev(w, "entered", "entered=%s" % str(w.last_entered))
	if is_instance_valid(game.island) and str(game.island.id) != w.last_zone:
		w.last_zone = str(game.island.id)
		_ev(w, "zone", "zone=%s" % w.last_zone)
	var sparkles := int(game.progress.sparkles())
	if sparkles != w.last_sparkles:
		w.last_sparkles = sparkles
		_ev(w, "sparkles", "count=%d" % sparkles)
	var disc: int = int(game.progress.discoveries.size())
	if disc != w.last_discoveries:
		w.last_discoveries = disc
		_ev(w, "discovery", "count=%d last=%s" % [disc, ",".join(game.progress.discoveries.keys())])
	var sun := int(game.progress.sunbeam_count())
	if sun != w.last_sunbeams:
		w.last_sunbeams = sun
		_ev(w, "sunbeams", "count=%d opening_ready=%s" % [sun, str(game.progress.opening_ready())])
	if is_instance_valid(game.island) and is_instance_valid(game.island.fun_pass):
		var taken := int(game.island.fun_pass.taken_count)
		if taken != w.last_pickups:
			w.last_pickups = taken
			_ev(w, "fun_pickups", "taken=%d zone=%s" % [taken, str(game.island.id)])
	if is_instance_valid(game.island) and is_instance_valid(game.island.zone_lantern):
		var lit := bool(game.island.zone_lantern.is_lantern_lit())
		if lit != w.last_lantern:
			w.last_lantern = lit
			_ev(w, "zone_lantern_lit", "lit=%s zone=%s" % [str(lit), str(game.island.id)])
	if is_instance_valid(game.star_lantern):
		var star_lit := bool(game.star_lantern.lit)
		if star_lit != w.last_star_lit:
			w.last_star_lit = star_lit
			_ev(w, "star_lantern_lit", "lit=%s" % str(star_lit))
	var travel := bool(game.travel_queued)
	if travel != w.last_travel:
		w.last_travel = travel
		_ev(w, "travel", "queued=%s" % str(travel))
	if is_instance_valid(explorer) and bool(explorer.using_whisk) != w.last_whisk:
		w.last_whisk = bool(explorer.using_whisk)
		_ev(w, "whisk", "using=%s" % str(w.last_whisk))
	if is_instance_valid(game.opening) and bool(game.opening.rescue_ready) != w.last_rescue:
		w.last_rescue = bool(game.opening.rescue_ready)
		_ev(w, "rescue", "ready=%s" % str(w.last_rescue))


func _wait_caption_text(prefix: String, timeout_s: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout_s * 1000.0)
	while Time.get_ticks_msec() < deadline:
		await process_frame
		if is_instance_valid(game.hud) and float(game.hud.caption_time) > 0.0 and str(game.hud.caption.text).begins_with(prefix):
			return true
	return false


func _scenario() -> void:
	# --- launch -> title ---------------------------------------------------
	var guard := 0
	while guard < 3600:
		await process_frame
		guard += 1
		if is_instance_valid(game) and is_instance_valid(game.hud) and is_instance_valid(game.hud.start_card):
			if game.hud.start_card.visible and game.hud.enter_button.is_visible_in_tree():
				break
	title_ticks = Time.get_ticks_msec()
	title_unix = Time.get_unix_time_from_system()
	print("FLOW380 beat=title tick_ms=%d since_init_ms=%d unix=%.3f window=%s screen=%s" % [
		title_ticks, title_ticks - started_msec, title_unix,
		str(DisplayServer.window_get_size()), str(DisplayServer.screen_get_size()),
	])
	watch = FlowWatch.new()
	watch.probe = self
	watch.name = "Flow380Watch"
	root.add_child(watch)
	await _frames(30)
	await _shot("01-title")

	# --- title -> play (real Play button click) ----------------------------
	await _press_play()
	play_ticks = int(game.play_started_ms)
	if play_ticks <= 0:
		play_ticks = Time.get_ticks_msec()
	play_unix = Time.get_unix_time_from_system()
	print("FLOW380 beat=play tick_ms=%d title_to_play_ms=%d unix=%.3f hud_title_visible=%s cinematic_playing=%s" % [
		play_ticks, play_ticks - title_ticks, play_unix,
		str(game.hud.start_card.visible), str(is_instance_valid(game.cinematic) and game.cinematic.playing),
	])

	# --- first story line (cinematic cover) --------------------------------
	guard = 0
	while guard < 600:
		await process_frame
		guard += 1
		if is_instance_valid(game.cinematic) and game.cinematic.lines_spoken.has("story-open-one"):
			break
	await _seconds(0.15)
	print("FLOW380 beat=first_story_line since_play_s=%.2f caption=[%s] cinematic=%s" % [
		_stamp(), str(game.hud.caption.text), str(is_instance_valid(game.cinematic) and game.cinematic.playing),
	])
	await _shot("02-first-story-line")

	# --- play -> first control ---------------------------------------------
	guard = 0
	while guard < 1800:
		await physics_frame
		guard += 1
		if is_instance_valid(explorer) and explorer.active:
			break
	print("FLOW380 beat=control since_play_s=%.2f time_to_control_ms=%d active=%s" % [
		_stamp(), int(game.time_to_control_ms), str(explorer.active),
	])
	_check(explorer.active, "The opening cinematic hands control to the explorer")
	# The first in-control word from Moss.
	var got_open_three := await _wait_caption_text("The way north is shut", 3.0)
	print("FLOW380 check=control_caption got=%s caption=[%s]" % [str(got_open_three), str(game.hud.caption.text)])
	await _seconds(0.35)
	await _shot("03-first-control")

	# --- route: First Spark sapling, first pickup on the way ----------------
	var opening = game.opening
	var sapling: Node3D = opening.spark_sapling
	var spark: Node3D = opening.spark
	var arrived := await _walk_to(sapling.global_position + Vector3(0, 0, 2.2), 1.2, 30.0)
	print("FLOW380 route=spark_sapling arrived=%s pos=%s" % [str(arrived), str(explorer.global_position)])
	if is_instance_valid(spark):
		await _turn_to(spark.global_position, 0.05)
		await _pitch_to(spark.global_position)
		await _frames(10)
		await _shot("04-first-ask")
		for attempt in 5:
			await _real_zap_at(spark.global_position)
			if game.progress.discoveries.has("meadow-first-spark"):
				break
		await _frames(12)
		await _shot("04b-first-spark")
	_check(game.progress.discoveries.has("meadow-first-spark"), "The First Spark is freed with a real zap")

	# --- route: Mossy's vines, first pickup on the way ----------------------
	var tangle := _ground_at(-7.8, 15.2)
	var taken_before := int(game.island.fun_pass.taken_count) if is_instance_valid(game.island) and is_instance_valid(game.island.fun_pass) else 0
	arrived = await _walk_to(tangle, 2.2, 40.0, func() -> bool: return is_instance_valid(game.island) and is_instance_valid(game.island.fun_pass) and int(game.island.fun_pass.taken_count) > taken_before)
	if is_instance_valid(game.island) and is_instance_valid(game.island.fun_pass) and int(game.island.fun_pass.taken_count) > taken_before:
		await _seconds(0.20)
		await _shot("05-first-pickup")
		await _seconds(0.10)
		arrived = await _walk_to(tangle, 2.2, 40.0)
	print("FLOW380 route=vines arrived=%s pos=%s" % [str(arrived), str(explorer.global_position)])
	await _frames(20)
	await _shot("06-mossy-vines")
	await _tap(KEY_Q)
	await _frames(3)
	_check(explorer.using_whisk, "Q switches to the Leafwhisk")
	var holds := 0
	var tangles_cleared := 0
	var guard2 := 0
	while not opening.rescue_ready and guard2 < 12:
		guard2 += 1
		if opening.tangles.is_empty():
			break
		var vine_node: Node3D = opening.tangles[0]
		await _walk_to(vine_node.global_position, 1.5, 10.0)
		await _turn_to(vine_node.global_position, 0.15)
		if guard2 == 1:
			print("FLOW380 diag=tangle cam=%s vine=%s dist=%.2f whisk=%s zap=%s" % [
				str(explorer.camera.global_position), str(vine_node.global_position),
				explorer.camera.global_position.distance_to(vine_node.global_position),
				str(explorer.using_whisk), str(explorer.zap_held()),
			])
		_key(KEY_E, true)
		var before: int = opening.tangles.size()
		var inner := 0
		while inner < 150 and not opening.rescue_ready and opening.tangles.size() == before:
			await physics_frame
			inner += 1
		_key(KEY_E, false)
		holds += inner
		if opening.tangles.size() < before:
			tangles_cleared += before - opening.tangles.size()
		await _frames(4)
	await _frames(10)
	print("FLOW380 route=rescue ready=%s hold_frames=%d cleared=%d attempts=%d" % [str(opening.rescue_ready), holds, tangles_cleared, guard2])
	_check(opening.rescue_ready, "Holding the Leafwhisk frees Mossy Puff")
	# --- Mossy Puff and the first sunbeam ---------------------------------
	# 588: piece 509 puts the Leafwhisk away when the rescue ends, so the child
	# already holds the Starbolt that zaps Mossy. The old route tapped Q here to
	# stow it; on the 509 rule that tap takes the whisk back out and every later
	# zap (Mossy, the golden bud, the held lantern) only swings the whisk. Assert
	# the auto-stow and tap Q only if some build ever leaves the whisk in hand.
	_check(not explorer.using_whisk, "The Leafwhisk is put away when the rescue ends")
	if explorer.using_whisk:
		await _tap(KEY_Q)
	await _frames(150)
	var mossy: Vector3 = game.mossy_creature.global_position + Vector3.UP * 0.68
	arrived = await _walk_to(mossy, 3.4, 30.0)
	print("FLOW380 route=mossy arrived=%s pos=%s" % [str(arrived), str(explorer.global_position)])
	for attempt in 6:
		mossy = game.mossy_creature.global_position + Vector3.UP * 0.68
		await _real_zap_at(mossy)
		if game.progress.discoveries.has("meadow-sunbeam-mossy"):
			break
		await _walk_to(mossy, 2.6, 8.0)
	_check(game.progress.discoveries.has("meadow-sunbeam-mossy"), "The route wakes the first sunbeam")
	await _seconds(0.5)
	await _shot("07-sunbeam-one")

	# --- the floating trail sunbeam ---------------------------------------
	var trail := _ground_at(5.6, 13.2)
	arrived = await _walk_to(trail, 1.4, 40.0)
	print("FLOW380 route=trail arrived=%s pos=%s" % [str(arrived), str(explorer.global_position)])
	await _turn_to(trail, 0.1)
	for attempt in 6:
		await _jump()
		await _frames(30)
		if game.progress.discoveries.has("meadow-sunbeam-trail"):
			break
		await _walk_to(trail, 0.9, 6.0)
	_check(game.progress.discoveries.has("meadow-sunbeam-trail"), "The route catches the floating sunbeam")

	# --- the golden bud, looking up ---------------------------------------
	# 641: the golden bud sits above the Star Tree at (-8, -5). The trunk collider
	# is 1.45 m and the up-look limit 1.32 rad, so the route stands 5.9 m south
	# of the trunk (as qa_third_person does): pitch 1.19 rad, clear of the collider.
	var bud := _ground_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z + 4.9)
	arrived = await _walk_to(bud + Vector3(0, 0, 1.0), 1.6, 40.0)
	print("FLOW380 route=bud arrived=%s pos=%s" % [str(arrived), str(explorer.global_position)])
	var beam: Node3D = opening.beams.get("meadow-sunbeam-root")
	var bud_point: Vector3 = beam.global_position if is_instance_valid(beam) else bud + Vector3.UP * 6.2
	await _turn_to(bud_point, 0.06)
	await _pitch_to(bud_point)
	await _frames(12)
	await _shot("08-golden-bud")
	for attempt in 6:
		await _real_zap_at(bud_point)
		if game.progress.discoveries.has("meadow-sunbeam-root"):
			break
	_check(game.progress.discoveries.has("meadow-sunbeam-root"), "The route looks up and wakes the third sunbeam")
	_check(game.progress.opening_ready(), "Three sunbeams complete the opening on the route")
	print("FLOW380 beat=opening_ready since_play_s=%.2f sunbeams=%d" % [_stamp(), game.progress.sunbeam_count()])
	await _seconds(1.0)
	await _shot("09-opening-complete")

	# --- the first lantern (Meadow zone lantern, past the market) ---------
	await _seconds(1.5)
	var lantern = game.island.zone_lantern
	if not is_instance_valid(lantern):
		_check(false, "The Meadow carries its first lantern")
		_complete()
		return
	var lat: Vector3 = lantern.global_position
	print("FLOW380 route=lantern at=%s lit_before=%s" % [str(lat), str(lantern.is_lantern_lit())])
	var toward_spawn := Vector3(0.0, 0.0, 30.0) - lat
	toward_spawn.y = 0.0
	toward_spawn = toward_spawn.normalized()
	arrived = await _walk_to(lat + toward_spawn * 3.0, 1.0, 60.0)
	print("FLOW380 route=lantern_arrived arrived=%s pos=%s" % [str(arrived), str(explorer.global_position)])
	var lamp_point: Vector3 = lat + Vector3(0, 1.72, 0)
	# 588: since 491 the third-person shot travels along the chase camera's
	# centre ray, not the child's head ray. Aim the shot the way the game aims
	# it so the reticle is on the lantern target, then hold a real E.
	_aim_shot_at(lamp_point)
	await _frames(10)
	print("FLOW380 route=lantern_aim collider=%s blocked=%s whisk=%s" % [
		str(explorer.aim.get_collider().name) if explorer.aim.get_collider() != null else "none",
		str(explorer.aim_blocked), str(explorer.using_whisk),
	])
	await _shot("10-lantern-dark")
	_key(KEY_E, true)
	guard = 0
	while guard < 180 and not lantern.is_lantern_lit():
		await physics_frame
		guard += 1
	_key(KEY_E, false)
	await _frames(14)
	print("FLOW380 route=lantern_hold frames=%d lit=%s" % [guard, str(lantern.is_lantern_lit())])
	_check(lantern.is_lantern_lit(), "The first lantern catches on a real held zap")
	await _seconds(0.5)
	await _shot("11-first-lantern")

	# --- the Grove portal ---------------------------------------------------
	var arch: Node3D = null
	for portal: Node3D in game.island.portals:
		if String(portal.get_meta("destination", "")) == "grove":
			arch = portal
	if arch == null:
		_check(false, "Meadow has a Grove portal")
		_complete()
		return
	print("FLOW380 route=grove_arch at=%s locked=%s" % [str(arch.global_position), str(arch.get_meta("locked"))])
	var view := arch.global_position + toward_spawn * 5.8
	view.x = arch.global_position.x + toward_spawn.x * 5.8
	view.z = arch.global_position.z + toward_spawn.z * 5.8
	arrived = await _walk_to(view, 1.2, 25.0)
	print("FLOW380 route=portal_view arrived=%s pos=%s" % [str(arrived), str(explorer.global_position)])
	await _turn_to(arch.global_position + Vector3(0, 1.6, 0), 0.06)
	await _pitch_to(arch.global_position + Vector3(0, 1.6, 0))
	await _frames(10)
	await _shot("12-first-portal")
	await _walk_to(arch.global_position, 1.4, 14.0, func() -> bool: return game.travel_queued or str(game.island.id) != "meadow")
	# --- first new zone -----------------------------------------------------
	guard = 0
	while guard < 1800:
		await process_frame
		guard += 1
		if str(game.island.id) == "grove" and not game.travel_queued:
			break
	print("FLOW380 beat=first_new_zone since_play_s=%.2f zone=%s" % [_stamp(), str(game.island.id)])
	# Let the entry veil lower and the arrival line land.
	guard = 0
	while guard < 600:
		await process_frame
		guard += 1
		if game.travel_veil == null:
			break
	await _seconds(1.2)
	await _shot("13-first-new-zone")
	_check(str(game.island.id) == "grove", "The Grove portal arrives in Letterleaf Grove")
	_check(game.progress.story.get("lantern-meadow", false), "The Meadow lantern is saved in the story flags")
	print("FLOW380 done sortie_s=%.1f since_init_s=%.1f zone=%s sunbeams=%d saved_lantern=%s" % [
		_stamp(), float(Time.get_ticks_msec() - started_msec) / 1000.0,
		str(game.island.id), game.progress.sunbeam_count(), str(game.progress.story.get("lantern-meadow", false)),
	])
	_complete()
