extends "res://tools/qa/qa_base.gd"

class FrameProbe:
	extends Node
	var watching := false
	var last_usec := 0
	var samples: Array[Dictionary] = []
	var seen_meshes := {}
	var seen_materials := {}
	var report_pending := false
	var hide_ring := false
	var game: Node
	var mark_usec := 0
	# 669: per-frame trace details (only read on slow or lit frames, deferred, so
	# the monitor reads never sit inside the measured frame).
	var extra_pending := false
	# 669: probe-only experiment switches (never in the shipped game).
	# dark_look: on the first lit frame put the dark look back before the frame is
	# drawn, so the frame keeps the payoff CPU work but not the lit picture.
	var dark_look := false
	var dark_done := false
	# prewarm_lit: draw the lit look for two frames a few seconds before the
	# payoff, then put it back, so the lit picture's first draw is not on the beat.
	var prewarm_lit := false
	# quiet_before: stop the voice channel 9 m before the payoff, so the payoff
	# line takes a quiet channel and `_cut_line_for` does not call voice.stop().
	var quiet_before := false
	var quiet_gap := 9.0
	var quiet_done := false

	func _process(_delta: float) -> void:
		if not is_instance_valid(game) or not is_instance_valid(game.explorer) or not game.explorer.active:
			last_usec = 0
			return
		var now := Time.get_ticks_usec()
		if watching and last_usec > 0:
			var frame_ms := float(now - last_usec) / 1000.0
			var star_lit := false
			var star_payoff := false
			if is_instance_valid(game) and is_instance_valid(game.star_lantern):
				star_lit = game.star_lantern.lit
				star_payoff = game.star_lantern.payoff_started
				if hide_ring:
					var sl = game.star_lantern
					if is_instance_valid(sl.plinth_ring):
						sl.plinth_ring.visible = false
					for hoop in sl.plinth_halo:
						if is_instance_valid(hoop):
							hoop.visible = false
				if dark_look and star_lit and not dark_done:
					dark_done = true
					var sl2 = game.star_lantern
					sl2.lit = false
					sl2._apply_lit()
					sl2.lit = true
			if quiet_before and not quiet_done and is_instance_valid(game.star_lantern) and is_instance_valid(game.explorer):
				var slq = game.star_lantern
				if not slq.lit and slq.carrying:
					var dq: Vector3 = slq.destination_ground()
					var qgap := Vector2(game.explorer.global_position.x - dq.x, game.explorer.global_position.z - dq.z).length()
					if qgap < quiet_gap:
						quiet_done = true
						var was_playing: bool = game.voice.playing
						var sup_before = game.get("suppress_finish")
						game.set("suppress_finish", true)
						var stop_usec := Time.get_ticks_usec()
						if game.voice.playing:
							game.voice.stop()
						var stop_ms := float(Time.get_ticks_usec() - stop_usec) / 1000.0
						game.set("suppress_finish", sup_before)
						print("F669_QUIET_BEFORE was_playing=%s gap=%.2f stop_ms=%.2f post_playing=%s" % [str(was_playing), qgap, stop_ms, str(game.voice.playing)])
			samples.append({"ms": frame_ms, "lit": star_lit, "payoff": star_payoff, "t": float(now - mark_usec) / 1000.0})
			if (star_lit or frame_ms > 17.8) and not extra_pending:
				extra_pending = true
				_read_extra.call_deferred(samples.size() - 1)
			# Never walk the scene on the measured frame: that inflated the next
			# frame's process time in 11.21. Record the frame now and name its new
			# meshes after the frame has been submitted.
			if (frame_ms > 100.0 or (star_lit and frame_ms > 22.2)) and not report_pending:
				report_pending = true
				_report_slow.call_deferred(frame_ms, star_lit, star_payoff)
		last_usec = now

	func _read_extra(idx: int) -> void:
		extra_pending = false
		if idx < 0 or idx >= samples.size() or not is_instance_valid(game):
			return
		var s: Dictionary = samples[idx]
		s["draws"] = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		s["proc"] = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		s["setup"] = RenderingServer.get_frame_setup_time_cpu()
		if is_instance_valid(game.hud):
			s["card"] = game.hud.caption_card.visible
			s["caplen"] = game.hud.caption.text.length()
			if is_instance_valid(game.hud.caption):
				s["caph"] = int(game.hud.caption_card.size.y)
		if is_instance_valid(game.voice):
			s["vplay"] = game.voice.playing
			s["clip"] = game.voice.stream.resource_path.get_file().get_basename() if game.voice.stream != null else ""
		s["q"] = game.line_queue.size()
		s["now_lit"] = game.star_lantern.lit if is_instance_valid(game.star_lantern) else false
		if is_instance_valid(game):
			s["guide"] = str(game.hud.get("guide_active")) if is_instance_valid(game.hud) else "?"
			s["gtime"] = snappedf(float(game.get("guide_time")) if game.get("guide_time") != null else -1.0, 0.01)

	## 669: print the frame timeline around the first lit frame (diagnostic only:
	## no check reads these rows).
	func dump_trace(before: int, after: int) -> void:
		var first := -1
		for i in samples.size():
			if bool(samples[i].lit):
				first = i
				break
		if first < 0:
			return
		print("F669_TRACE first_lit=%d total=%d window=[%d..%d]" % [first, samples.size(), maxi(0, first - before), mini(samples.size() - 1, first + after)])
		for i in range(maxi(0, first - before), mini(samples.size(), first + after + 1)):
			var s: Dictionary = samples[i]
			var tag := "LIT" if bool(s.lit) else "   "
			if s.has("draws"):
				print("F669 %d %s t=%.3f ms=%.2f draws=%d setup=%.2f card=%s caplen=%d caph=%d vplay=%s clip=%s q=%d guide=%s gtime=%.2f" % [i, tag, float(s.t), float(s.ms), int(s.draws), float(s.setup), str(s.card), int(s.caplen), int(s.caph), str(s.vplay), str(s.clip), int(s.q), str(s.get("guide", "?")), float(s.get("gtime", -1.0))])
			else:
				print("F669 %d %s t=%.3f ms=%.2f" % [i, tag, float(s.t), float(s.ms)])

	func _seed_seen() -> void:
		# Frustum-aware: a stall is the first frame that rasterizes a mesh, and a
		# mesh that is visible in the tree but off screen has not drawn yet. The
		# in-tree-only seed reported "new" geometry that had been warm for
		# minutes and hid the real 250-mesh first draw on a 137 ms frame.
		var seed_camera: Camera3D = game.explorer.camera if is_instance_valid(game) and is_instance_valid(game.explorer) else null
		for node: Node in game.find_children("*", "MeshInstance3D", true, false):
			var mesh := node as MeshInstance3D
			if mesh == null or not mesh.is_visible_in_tree():
				continue
			if seed_camera != null and not seed_camera.is_position_in_frustum(mesh.global_position):
				continue
			seen_meshes[mesh.get_instance_id()] = true
			var material: Material = mesh.material_override
			if material == null and mesh.mesh != null and mesh.mesh.get_surface_count() > 0:
				material = mesh.get_active_material(0)
			if material != null:
				seen_materials[material.get_instance_id()] = true

	func _report_slow(frame_ms: float, star_lit: bool, star_payoff: bool) -> void:
		report_pending = false
		print("FRAME_SLOW ms=%.2f process=%.2f draws=%d setup_cpu=%.2f game_clock=%.2f samples=%d zone=%s lit=%s payoff=%s caption='%s'" % [frame_ms, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_frame_setup_time_cpu(), game.clock, samples.size(), game.island.id if is_instance_valid(game) and is_instance_valid(game.island) else "?", star_lit, star_payoff, game.hud.caption.text if is_instance_valid(game) and is_instance_valid(game.hud) and is_instance_valid(game.hud.caption) else "?"])
		var fresh_meshes: Array[String] = []
		var fresh_materials: Array[String] = []
		var camera: Camera3D = game.explorer.camera
		for node: Node in game.find_children("*", "MeshInstance3D", true, false):
			var mesh := node as MeshInstance3D
			if mesh == null or not mesh.is_visible_in_tree() or not camera.is_position_in_frustum(mesh.global_position):
				continue
			var id := mesh.get_instance_id()
			if not seen_meshes.has(id):
				fresh_meshes.append(str(mesh.get_path()))
			var material: Material = mesh.material_override
			if material == null and mesh.mesh != null and mesh.mesh.get_surface_count() > 0:
				material = mesh.get_active_material(0)
			if material != null:
				var mat_id := material.get_instance_id()
				if not seen_materials.has(mat_id):
					fresh_materials.append("%s mat=%s" % [str(mesh.get_path()), material.resource_name])
				seen_materials[mat_id] = true
			seen_meshes[id] = true
		if not fresh_materials.is_empty():
			print("FRAME_NEW_MATERIALS count=%d %s" % [fresh_materials.size(), ", ".join(fresh_materials.slice(0, 12))])
		if not fresh_meshes.is_empty():
			print("FRAME_NEW_MESHES count=%d %s" % [fresh_meshes.size(), ", ".join(fresh_meshes.slice(0, 12))])

	func mark() -> void:
		samples.clear()
		seen_meshes.clear()
		seen_materials.clear()
		if is_instance_valid(game):
			_seed_seen()
		last_usec = Time.get_ticks_usec()
		mark_usec = last_usec
		watching = true

	func lit_max_ms() -> float:
		var worst := 0.0
		for sample in samples:
			if bool(sample.lit):
				worst = maxf(worst, float(sample.ms))
		return worst

	func lit_over_budget() -> int:
		var count := 0
		for sample in samples:
			if bool(sample.lit) and float(sample.ms) > 22.2:
				count += 1
		return count

	func lit_over_ms() -> String:
		var parts: Array[String] = []
		for sample in samples:
			if bool(sample.lit) and float(sample.ms) > 22.2:
				parts.append("%.1f" % float(sample.ms))
		return ", ".join(parts)

	func lit_samples() -> int:
		var n := 0
		for sample in samples:
			if bool(sample.lit):
				n += 1
		return n

	func lit_avg_ms() -> float:
		var sum := 0.0
		var n := 0
		for sample in samples:
			if bool(sample.lit):
				sum += float(sample.ms)
				n += 1
		return sum / float(n) if n > 0 else 0.0

	func lit_p95_ms() -> float:
		var vals: Array[float] = []
		for sample in samples:
			if bool(sample.lit):
				vals.append(float(sample.ms))
		vals.sort()
		if vals.is_empty():
			return 0.0
		return vals[clampi(int(ceil(float(vals.size()) * 0.95)) - 1, 0, vals.size() - 1)]


## Honest cold-start measure for the 11.19 opening loop.
##
## A fresh save is started with the real Play path. Every metre after that is
## walked with injected W/A/S/D and look motion: the harness never writes the
## explorer position, never calls _travel, and never sets active itself. If a
## window loses focus and the game pauses, the route fails rather than forcing
## control.
##
## The three checkpoints are the three opening spaces:
##   spawn (0/3) -> Grove arrival (1/3) -> Words arrival (2/3) -> payoff.
## The destination sample uses the live camera projection plus a ray test, then
## writes a still so the visibility claim has a frame behind it.

const DESTINATION := Vector3(-38.0, 34.0, -38.0)
const FORBIDDEN_OPENING_TEXT := [
	"Explore this island",
	"Find a glowing sign",
	"Zap a sign",
	"Find the three missing pages",
	"Put the sun first",
	"Step on the",
]

var route_start := 0
var route_seconds := 0.0
var payoff_seconds := -1.0
var on_screen := {}
var fun_seen := {}
var frame_probe: FrameProbe
var fun_total := 0
var destination_samples := []
var initial_sunbeams := 0
var route_live := false
var route_island := ""
var last_route_position := Vector3.INF
var max_horizontal_step := 0.0
var teleport_frames := 0
## The game's own fall rescue: a child who walks off the island rim drops below
## the ground and is returned to the zone spawn. That is a real move, but it is
## the game saving the child, not a route teleport. Count it on its own.
var fall_rescues := 0
var forced_control_frames := 0
## Simulation seconds since the route started: the sum of physics deltas, so a
## stalled machine shows up as a gap between this and the wall clock. Printed
## beside the wall number; the bar and the check still read the wall clock.
var sim_seconds := 0.0


func _physics_process(_delta: float) -> bool:
	# The route's own counter, not a printed constant: a real teleport is a
	# horizontal jump no walking speed can make, and forcing control shows up as
	# a frame where the explorer is inactive after play has begun.
	if not route_live or not is_instance_valid(game) or not is_instance_valid(explorer) or not is_instance_valid(game.island):
		return false
	sim_seconds += _delta
	var position := explorer.global_position
	if game.island.id != route_island:
		route_island = game.island.id
		last_route_position = position
		return false
	if last_route_position != Vector3.INF:
		var step := Vector2(position.x - last_route_position.x, position.z - last_route_position.z).length()
		max_horizontal_step = maxf(max_horizontal_step, step)
		if step > 1.0:
			# The islands sit near y 0; a sample ten metres down is under the world.
			if last_route_position.y < -2.0:
				# The previous sample was below the ground: this jump is the rescue.
				fall_rescues += 1
				print("OPENING_LOOP_FALL island=%s from=%s to=%s step=%.2f" % [route_island, str(last_route_position.round()), str(position.round()), step])
			else:
				teleport_frames += 1
				print("OPENING_LOOP_JUMP island=%s from=%s to=%s step=%.2f frame=%d" % [route_island, str(last_route_position.round()), str(position.round()), step, Engine.get_physics_frames()])
	last_route_position = position
	if not explorer.active:
		forced_control_frames += 1
	return false


func _ensure_playing() -> void:
	# Deliberately empty. The base harness uses this to force the child active
	# after a focus-out; this measure must report that failure, not paper over it.
	pass


func _scenario() -> void:
	if not await _wait_for_control():
		return
	await _seconds(1.5)
	initial_sunbeams = game.progress.sunbeam_count()
	# The product default. Keep the hand-off still honest if an earlier QA run
	# happened to leave captions disabled in the shared settings file.
	game.hud.captions_enabled = true
	# 637: this probe drives the keyboard and mouse path (KEY_E hold, mouse
	# look). A host that reports a touchscreen boots the explorer in touch mode,
	# where a key hold does not zap; pin the desktop mode like qa_340 does.
	explorer.touch_mode = false
	# A child may solve an optional lesson before the lantern. That must not
	# switch the opening's quiet rule off halfway through the first ten minutes.
	var solved_backup: Dictionary = game.progress.solved.duplicate()
	game.progress.solved["qa-opening-solve"] = true
	_check(game._opening_arc(), "Solving a lesson does not end the opening's quiet rule")
	game.progress.solved = solved_backup
	_check_wick_reload()
	_assert_opening_quiet("spawn")
	await _sample_destination("spawn")
	await _capture("11.20-opening-spawn")
	_harvest_fun()
	route_start = Time.get_ticks_msec()
	route_live = true
	route_island = game.island.id
	last_route_position = explorer.global_position

	# --- Meadow: the existing opening route, walked for real -----------------
	var tangle := Vector3(-7.8, game.world.height_at(-7.8, 15.2), 15.2)
	if not await _walk_to(tangle, 3.0, 45.0):
		_check(false, "The measure walks from spawn to Mossy's tangled vines")
		return
	_key(KEY_Q, true)
	await _frames(2)
	_key(KEY_Q, false)
	await _frames(4)
	if not explorer.using_whisk:
		_check(false, "The measure switches to the Leafwhisk with Q")
		return
	await _turn_to(game.opening.tangles[0].global_position, 0.15)
	# Diagnostic only, not a check: name the child's own distance to each vine at
	# the moment the whisk is held, so a failed measure can be read as distance
	# instead of guessed at.
	var nearest := 99.0
	var nearest_plan := 99.0
	for vine: Node3D in game.opening.tangles:
		var eye: Vector3 = explorer.camera.global_position
		nearest = minf(nearest, eye.distance_to(vine.global_position))
		nearest_plan = minf(nearest_plan, Vector2(eye.x - vine.global_position.x, eye.z - vine.global_position.z).length())
	print("LEAFWHISK at=%s tangles=%d nearest=%.2f plan=%.2f range=5.80" % [
		str(explorer.global_position.round()), game.opening.tangles.size(), nearest, nearest_plan])
	_key(KEY_E, true)
	await _seconds(5.0)
	_key(KEY_E, false)
	await _frames(10)
	print("LEAFWHISK after rescue=%s tangles=%d" % [str(game.opening.rescue_ready), game.opening.tangles.size()])
	if not game.opening.rescue_ready:
		_check(false, "Holding the Leafwhisk frees Mossy Puff on the measure")
		return
	# 589: piece 509 puts the Leafwhisk away when the rescue ends; tap Q only if
	# some build leaves it in hand (588 fixed the same stale tap in the routes).
	_check(not explorer.using_whisk, "The Leafwhisk is put away when the rescue ends")
	if explorer.using_whisk:
		await _tap(KEY_Q)
	await _seconds(1.6)

	var mossy: Vector3 = game.mossy_creature.global_position + Vector3.UP * 0.68
	if not await _walk_to(mossy, 3.2, 35.0):
		_check(false, "The measure walks to Mossy Puff")
		return
	for attempt in 6:
		await _real_zap_at(mossy)
		if game.progress.discoveries.has("meadow-sunbeam-mossy"):
			break
		mossy = game.mossy_creature.global_position + Vector3.UP * 0.68
		await _walk_to(mossy, 2.5, 8.0)
	if not game.progress.discoveries.has("meadow-sunbeam-mossy"):
		_check(false, "A real zap wakes the first sunbeam")
		return

	var trail := Vector3(5.6, game.world.height_at(5.6, 13.2), 13.2)
	if not await _walk_to(trail, 1.4, 45.0):
		_check(false, "The measure walks to the floating sunbeam")
		return
	for attempt in 6:
		await _jump()
		await _seconds(0.5)
		if game.progress.discoveries.has("meadow-sunbeam-trail"):
			break
		await _walk_to(trail, 0.9, 6.0)
	if not game.progress.discoveries.has("meadow-sunbeam-trail"):
		_check(false, "A real jump catches the floating sunbeam")
		return

	# 641b: the golden bud is above the Star Tree at (-8, -5). The stand is 5.9 m
	# south of the trunk, outside the 1.45 m trunk collider and inside the 1.32 rad
	# look limit (pitch 1.19 rad): the same stand qa_380_flow, qa_386_flow and
	# qa_first_five use. Old: bud anchor (0, 4), walk to (0, 9).
	var bud := Vector3(MeadowWorld.STAR_TREE_X, game.world.height_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z + 4.9), MeadowWorld.STAR_TREE_Z + 4.9)
	if not await _walk_to(bud + Vector3(0, 0, 1.0), 1.6, 45.0):
		_check(false, "The measure walks under the golden bud")
		return
	var beam: Node3D = game.opening.beams.get("meadow-sunbeam-root")
	var bud_point: Vector3 = beam.global_position if is_instance_valid(beam) else bud + Vector3.UP * 6.2
	for attempt in 6:
		await _real_zap_at(bud_point)
		if game.progress.discoveries.has("meadow-sunbeam-root"):
			break
	if not game.progress.discoveries.has("meadow-sunbeam-root"):
		_check(false, "A real look-and-zap wakes the golden bud")
		return
	_check(game.progress.opening_ready(), "Three sunbeams open the first gate on the measure")
	_harvest_fun()

	# --- Grove arrival: first third ------------------------------------------
	var arch := _portal("grove")
	if arch == null:
		_check(false, "Meadow has a Grove arch")
		return
	if not await _walk_to_arch(arch, "grove"):
		_check(false, "The measure walks through the Grove arch, not around it")
		return
	if not await _wait_for_island("grove"):
		_check(false, "Walking the arch carries the measure into Grove")
		return
	await _seconds(1.0)
	_assert_opening_quiet("Grove arrival")
	await _sample_destination("one-third Grove")
	await _capture("11.20-opening-grove-arrival")
	_harvest_fun()

	# The storybook's wick, then the same arch home.
	var wick: Node3D = game.star_lantern.wick_root if is_instance_valid(game.star_lantern) else null
	if not is_instance_valid(wick):
		_check(false, "The Grove builds a visible storybook wick")
		return
	var wick_at: Vector3 = wick.global_position
	var wick_ground := Vector3(wick_at.x, game.island._ground_at(wick_at.x, wick_at.z), wick_at.z)
	if not await _walk_to(wick_ground, 1.8, 40.0):
		_check(false, "The measure walks to the storybook, not a teleport")
		return
	for i in 30:
		if game.progress.story.get("star-wick", false):
			break
		await _frames(1)
	if not game.progress.story.get("star-wick", false):
		_check(false, "Walking within reach of the storybook takes the star wick")
		return
	game.star_lantern.refresh_island(game.island)
	_check(is_instance_valid(game.star_lantern.carried_root), "A carried wick stays visible when the island refreshes")
	# Step back out of the open book so the still actually shows the carried
	# gold wick above the child, rather than the inside of a page.
	var wick_back := wick_ground + Vector3(0, 0, 5.0)
	wick_back.y = game.island._ground_at(wick_back.x, wick_back.z)
	await _walk_to(wick_back, 1.4, 14.0)
	await _seconds(0.35)
	await _capture("11.20-opening-wick")
	_harvest_fun()

	var home_arch := _portal("meadow")
	if home_arch == null:
		_check(false, "Grove has a Meadow arch")
		return
	if not await _walk_to_arch(home_arch, "meadow"):
		_check(false, "The measure walks back through the Grove arch")
		return
	if not await _wait_for_island("meadow"):
		_check(false, "The Grove arch carries the measure home")
		return
	_harvest_fun()

	# --- Meadow to Words ------------------------------------------------------
	for point: Vector3 in [Vector3(0, 0, 27), Vector3(13, 0, 20), Vector3(40, 0, 14)]:
		var ground := Vector3(point.x, game.island._ground_at(point.x, point.z), point.z)
		if not await _walk_to(ground, 2.2, 50.0):
			_check(false, "The measure walks the meadow path toward the Words arch")
			return
	_harvest_fun()
	var words_arch := _portal("words")
	if words_arch == null:
		_check(false, "Meadow has a Words arch")
		return
	if not await _walk_to_arch(words_arch, "words"):
		_check(false, "The measure walks through the Words arch")
		return
	if not await _wait_for_island("words"):
		_check(false, "The measure walks through the Words arch")
		return
	# 657: sample the caption state through the one-second arrival window (the
	# same wall-clock wait as `_seconds(1.0)`), printing every change, so a
	# failed check can be read as a state instead of guessed at.
	var words_t0 := Time.get_ticks_msec()
	var words_deadline := words_t0 + 1000
	var words_last := ""
	while Time.get_ticks_msec() < words_deadline:
		var words_state := _words_caption_state()
		if words_state != words_last:
			words_last = words_state
			print("WORDS_ARRIVAL t=%.3f %s" % [float(Time.get_ticks_msec() - words_t0) / 1000.0, words_state])
		await physics_frame
	print("WORDS_ARRIVAL t=%.3f %s" % [float(Time.get_ticks_msec() - words_t0) / 1000.0, _words_caption_state()])
	_watch_words_caption(words_t0)
	_assert_opening_quiet("Words arrival")
	await _sample_destination("two-thirds Words")
	await _capture("11.20-opening-words-arrival")
	_harvest_fun()

	# --- Words destination and payoff ----------------------------------------
	# Measure the actual payoff window, including the first frame in which the
	# two next-want lanterns become visible. Only frames after `lit` flips are
	# counted: the walk to the plinth has its own first-view cost and is not the
	# reveal. A relocated first-use stall must fail here rather than hide behind
	# the golden_bud result.
	frame_probe = FrameProbe.new()
	frame_probe.game = game
	frame_probe.hide_ring = OS.get_environment("QA665_HIDE_RING") == "1"
	frame_probe.dark_look = OS.get_environment("QA669_DARK_LOOK") == "1"
	frame_probe.prewarm_lit = OS.get_environment("QA669_PREWARM_LIT") == "1"
	frame_probe.quiet_before = OS.get_environment("QA669_QUIET_BEFORE") != "" and OS.get_environment("QA669_QUIET_BEFORE") != "0"
	if OS.get_environment("QA669_QUIET_BEFORE").to_float() > 0.0:
		frame_probe.quiet_gap = OS.get_environment("QA669_QUIET_BEFORE").to_float()
	root.add_child(frame_probe)
	if frame_probe.prewarm_lit and is_instance_valid(game.star_lantern):
		var slw = game.star_lantern
		slw.lit = true
		slw._apply_lit()
		await _frames(2)
		slw.lit = false
		slw._apply_lit()
		await _frames(2)
		print("F669_PREWARM_LIT done t=%.3f" % [float(Time.get_ticks_usec() - Time.get_ticks_usec()) / 1000.0])
	if OS.get_environment("QA669_TRACE") == "1" and is_instance_valid(game.star_lantern):
		# 669: idle-time benchmark of the speech-guard helpers `_cut_line_for` /
		# `_record` / `_speak` call on the payoff frame (diagnostic only).
		var gb: Node = game
		var tb := Time.get_ticks_usec()
		for k in 20:
			gb._is_story_clip("opening-lantern-lit")
		var t_story := float(Time.get_ticks_usec() - tb) / 20000.0
		tb = Time.get_ticks_usec()
		for k in 20:
			gb._voice_stream_id()
		var t_vid := float(Time.get_ticks_usec() - tb) / 20000.0
		tb = Time.get_ticks_usec()
		for k in 20:
			gb._prompt_on_channel()
		var t_prompt := float(Time.get_ticks_usec() - tb) / 20000.0
		tb = Time.get_ticks_usec()
		for k in 20:
			gb._parked_story_waits()
		var t_park := float(Time.get_ticks_usec() - tb) / 20000.0
		tb = Time.get_ticks_usec()
		for k in 20:
			gb._opening_speech_protected()
		var t_prot := float(Time.get_ticks_usec() - tb) / 20000.0
		tb = Time.get_ticks_usec()
		for k in 20:
			gb._opening_arc()
		var t_arc := float(Time.get_ticks_usec() - tb) / 20000.0
		tb = Time.get_ticks_usec()
		for k in 20:
			gb.catalog.clip("opening-lantern-lit").get_length()
		var t_clip := float(Time.get_ticks_usec() - tb) / 20000.0
		print("F669_BENCH story=%.4f vid=%.4f prompt=%.4f park=%.4f protected=%.4f arc=%.4f clip_len=%.4f ms" % [t_story, t_vid, t_prompt, t_park, t_prot, t_arc, t_clip])
	frame_probe.mark()
	# 637: the last leg walks to the game's own payoff point (the Words plinth),
	# not the old ground point (-38, -35) which the rim wall made unreachable.
	var payoff_leg: Vector3 = game.star_lantern.destination_ground() if is_instance_valid(game.star_lantern) else Vector3(-38, 0, -35)
	for point: Vector3 in [Vector3(-12, 0, 12), Vector3(-34, 0, -16), payoff_leg]:
		var ground := Vector3(point.x, game.island._ground_at(point.x, point.z), point.z)
		if not await _walk_to(ground, 1.8, 55.0):
			_check(false, "The measure walks the last open path to the sky lantern")
			return
	print("LANTERN_AT_DEST: zone=%s carrying=%s lit=%s payoff=%s player=%s dest=%s active=%s" % [
		game.star_lantern.zone, str(game.star_lantern.carrying), str(game.star_lantern.lit), str(game.star_lantern.payoff_started),
		str(explorer.global_position), str(DESTINATION), str(explorer.active),
	])
	for i in 150:
		if game.progress.story.get("star-lantern-lit", false):
			break
		await _frames(1)
	if not game.progress.story.get("star-lantern-lit", false):
		_check(false, "Arriving with the wick lights the sky lantern without a button")
		return
	payoff_seconds = (Time.get_ticks_msec() - route_start) / 1000.0
	print("OPENING_LOOP_SIM seconds=%.1f wall=%.1f gap=%.1f" % [sim_seconds, payoff_seconds, payoff_seconds - sim_seconds])
	_harvest_fun()
	# This first frame is the payoff beat itself, looking up at the lit lantern
	# before another ambient quip can replace Honey's closing line.
	var f669_trace := OS.get_environment("QA669_TRACE") == "1"
	# 669: QA669_NO_TURN=1 holds the probe's own look turn until after the window
	# print, so a stall caused by the harness's first injected mouse step is not
	# counted as a lit payoff frame. The turn still runs before the hand-off check.
	var f669_no_turn := OS.get_environment("QA669_NO_TURN") == "1"
	if f669_trace:
		print("F669_MARK before_turn t=%.3f n=%d" % [float(Time.get_ticks_usec() - frame_probe.mark_usec) / 1000.0, frame_probe.samples.size()])
	if not f669_no_turn:
		await _turn_to(DESTINATION, 0.08)
	if f669_trace:
		print("F669_MARK after_turn t=%.3f n=%d" % [float(Time.get_ticks_usec() - frame_probe.mark_usec) / 1000.0, frame_probe.samples.size()])
	if not f669_no_turn:
		await _pitch_to(DESTINATION)
	if f669_trace:
		print("F669_MARK after_pitch t=%.3f n=%d" % [float(Time.get_ticks_usec() - frame_probe.mark_usec) / 1000.0, frame_probe.samples.size()])
	await _seconds(0.25 if not f669_no_turn else 0.60)
	if f669_trace:
		print("F669_MARK after_wait t=%.3f n=%d" % [float(Time.get_ticks_usec() - frame_probe.mark_usec) / 1000.0, frame_probe.samples.size()])
	var payoff_frame_max: float = frame_probe.lit_max_ms()
	var payoff_over_budget: int = frame_probe.lit_over_budget()
	print("PAYOFF_FRAME max=%.2f over_budget=%d over=[%s] samples=%d" % [payoff_frame_max, payoff_over_budget, frame_probe.lit_over_ms(), frame_probe.samples.size()])
	print("PAYOFF_FRAME_EXTRA avg=%.2f p95=%.2f worst=%.2f over=%d lit_samples=%d all_samples=%d hide_ring=%s" % [frame_probe.lit_avg_ms(), frame_probe.lit_p95_ms(), payoff_frame_max, payoff_over_budget, frame_probe.lit_samples(), frame_probe.samples.size(), str(frame_probe.hide_ring)])
	if OS.get_environment("QA669_TRACE") == "1":
		frame_probe.dump_trace(8, 48)
	_check(payoff_over_budget == 0, "The lit payoff has no frame over budget (max %.1f ms)" % payoff_frame_max)
	if f669_no_turn:
		await _turn_to(DESTINATION, 0.08)
		await _pitch_to(DESTINATION)
	await _capture("11.21-opening-payoff")
	# The brief's missing hand-off check: five seconds after the lit payoff, the
	# same friend must name the next want and both next-want points must project
	# inside the player's actual camera. This is projection, not a ray occlusion
	# proof; the stated line is the stronger half of the assertion.
	await _seconds(5.0)
	var next_caption := str(game.hud.caption.text) if is_instance_valid(game.hud) and is_instance_valid(game.hud.caption) else ""
	print("HANDOFF caption='%s' voice=%s playing=%s queue=%d" % [next_caption, game.voice.stream.resource_path.get_file() if game.voice.stream != null and not game.voice.stream.resource_path.is_empty() else "?", game.voice.playing, game.line_queue.size()])
	var next_spoken := next_caption.to_lower().contains("other return lanterns")
	var next_points: Array[Vector3] = game.star_lantern.next_want_points() if is_instance_valid(game.star_lantern) else []
	var visible_points := 0
	for point: Vector3 in next_points:
		var behind := explorer.camera.is_position_behind(point)
		var screen := explorer.camera.unproject_position(point)
		if not behind and explorer.camera.get_viewport().get_visible_rect().has_point(screen):
			visible_points += 1
	_check(next_spoken, "At payoff +5 s Honey names the next want in words")
	_check(game.hud.caption_card.visible, "At payoff +5 s the next-want caption is on screen")
	_check(next_points.size() > 0 and visible_points == next_points.size(), "At payoff +5 s both next-want points are on the player camera (%d/%d)" % [visible_points, next_points.size()])
	await _capture("11.21-opening-handoff")
	# The close payoff frame is the controlled after image. An earlier walk-back
	# attempt stopped 13.5 m short after dodging scenery and captured anyway;
	# that was not a wide shot, so it is deliberately gone rather than relabelled.
	var disk_story := _latest_disk_story()
	_check(disk_story.has("star-lantern-lit"), "The disk checkpoint, not only memory, contains the lit lantern")
	_check(disk_story.has("star-wick"), "The disk checkpoint keeps the collected star wick")

	# --- Chapter 2: the second ask, on the same clock ------------------------
	# The child walks back to Meadow and meets the little dark lantern. This is
	# measured on the same `route_start` clock as chapter 1, so the number is
	# "cold start to the second payoff", not a second stopwatch.
	var chapter2 := {"ask": false, "hint": false, "payoff": false, "seconds": -1.0, "ask_visible": false, "hint_visible": false}
	var lantern: Node3D = game.meadow_return_lantern if is_instance_valid(game.meadow_return_lantern) else null
	if lantern == null:
		_check(false, "Meadow builds the chapter 2 ask lantern")
	else:
		var back_arch := _portal("meadow")
		if back_arch == null:
			_check(false, "Words has a Meadow arch for the walk back")
		elif not await _walk_to_arch(back_arch, "meadow", 170.0):
			_check(false, "The measure walks back to Meadow for chapter 2")
		elif not await _wait_for_island("meadow"):
			_check(false, "The walk back carries the measure into Meadow")
		else:
			var post := Vector3(lantern.global_position.x + 2.6, 0.0, lantern.global_position.z + 3.0)
			post.y = game.island._ground_at(post.x, post.z)
			var arrived := await _walk_to(post, 2.0, 70.0)
			_check(arrived, "The measure walks to the little lantern")
			for i in 240:
				if bool(lantern.asked_once):
					break
				await _frames(1)
			chapter2.ask = bool(lantern.asked_once)
			# 637: pin the ask and hint captions to the lines the game really queues,
			# read through the HUD's own device-word helper (same as qa_495), and wait
			# for the caption to show them (a queued voice line lands after the ask
			# fires; reading on the trigger frame caught ambience lines instead).
			var ask_want: String = str(game.hud._device_words(str(lantern.ASK_LINE[1])))
			var ask_caption: String = await _wait_caption_line(ask_want, 300)
			chapter2.ask_visible = game.hud.caption_card.visible and ask_caption == ask_want
			_check(chapter2.ask, "Approaching the little lantern triggers the second ask")
			_check(chapter2.ask_visible, "The second ask is visible in words on screen (caption='%s' expect='%s')" % [ask_caption, ask_want])
			await _capture("11.26-return-ask")
			# The hint must escalate: it is not the ask again, and it has to arrive
			# on its own while the child stands there without zapping.
			for i in 900:
				if bool(lantern.hinted_once):
					break
				await _frames(1)
			chapter2.hint = bool(lantern.hinted_once)
			# The game now says "hold E", not "press e": the chapter 2 lantern is a
			# hold until the ember catches (meadow_lantern.gd HINT_LINE, HOLD_TIME).
			var hint_want: String = str(game.hud._device_words(str(lantern.HINT_LINE[1])))
			var hint_caption: String = await _wait_caption_line(hint_want, 360)
			chapter2.hint_visible = hint_caption == hint_want and hint_caption != ask_want
			_check(chapter2.hint, "Standing at the lantern escalates to a hint without a second action")
			_check(chapter2.hint_visible, "The hint escalates rather than repeating the ask (caption='%s' expect='%s')" % [hint_caption, hint_want])
			# 637: the same helper words the hint for all three inputs, and the
			# caption on screen is the helper's output for the live device (hud.say).
			var pad_before: bool = game.hud.pad_active
			var touch_before: bool = explorer.touch_mode
			game.hud.pad_active = true
			explorer.touch_mode = false
			var pad_hint: String = str(game.hud._device_words(str(lantern.HINT_LINE[1])))
			game.hud.pad_active = false
			explorer.touch_mode = true
			var touch_hint: String = str(game.hud._device_words(str(lantern.HINT_LINE[1])))
			explorer.touch_mode = false
			var key_hint: String = str(game.hud._device_words(str(lantern.HINT_LINE[1])))
			game.hud.pad_active = pad_before
			explorer.touch_mode = touch_before
			_check(pad_hint.contains("hold X") and touch_hint.contains("hold ✦") and key_hint.contains("hold E") and not pad_hint.contains("hold E") and not touch_hint.contains("hold E") and hint_caption == key_hint, "The hint wording follows the device (pad='%s' touch='%s' keyboard='%s' on screen='%s')" % [pad_hint, touch_hint, key_hint, hint_caption])
			await _capture("11.26-return-hint")
			var payoff_point: Vector3 = lantern.global_position + Vector3(0.58, 1.78, 0)
			# 637: the verb is a hold on the paper, not a single zap. A tap does
			# nothing to this lantern; keep the zap button down for HOLD_TIME.
			var hold_seconds: float = float(lantern.HOLD_TIME) + 0.5
			for attempt in 6:
				await _real_hold_at(payoff_point, hold_seconds)
				if bool(lantern.paid):
					break
			chapter2.payoff = bool(lantern.paid)
			chapter2.seconds = (Time.get_ticks_msec() - route_start) / 1000.0
			var sleeper: Node3D = null
			var lamps_total := 0
			var lamps_awake := 0
			if is_instance_valid(game.star_lantern) and is_instance_valid(game.star_lantern.next_wants):
				for lamp in game.star_lantern.next_wants.get_children():
					lamps_total += 1
					if lamp is Node3D and (lamp as Node3D).has_meta("awake"):
						lamps_awake += 1
				for lamp in game.star_lantern.next_wants.get_children():
					if lamp is Node3D:
						sleeper = lamp as Node3D
						break
			# The sleeper wakes when the flame lands, not on the press: wait for the flight.
			for i in 300:
				if sleeper != null and sleeper.has_meta("awake"):
					break
				await _frames(1)
			var sky_awake := sleeper != null and sleeper.has_meta("awake")
			lamps_awake = 0
			if is_instance_valid(game.star_lantern) and is_instance_valid(game.star_lantern.next_wants):
				for lamp in game.star_lantern.next_wants.get_children():
					if lamp is Node3D and (lamp as Node3D).has_meta("awake"):
						lamps_awake += 1
			_check(chapter2.payoff, "A real hold pays off the second ask")
			_check(sky_awake, "The payoff lights the first sleeping return lantern in the sky")
			_check(lamps_total == 2 and lamps_awake == 1, "The second payoff wakes exactly one of the sleeping return lanterns (awake %d of %d)" % [lamps_awake, lamps_total])
			await _turn_to(sleeper.global_position, 0.08)
			await _pitch_to(sleeper.global_position)
			await _seconds(0.3)
			await _capture("11.26-return-payoff")
			_check(game.progress.story.get("meadow-return-lit", false), "The second payoff is written to its own story flag")
			_check(_latest_disk_story().has("meadow-return-lit"), "The second payoff reaches the disk checkpoint")
			var reload := AdventureSave.new(game.catalog, str(game.save_base) + "-qa-return-reload")
			reload.story["meadow-return-lit"] = true
			reload.write()
			var again := AdventureSave.new(game.catalog, str(game.save_base) + "-qa-return-reload")
			var kept := bool(again.story.get("meadow-return-lit", false))
			var repay := bool(lantern.paid) and lantern.target == null
			_check(kept, "A reload keeps the second payoff instead of losing it")
			_check(repay, "A lit chapter 2 lantern has no live zap target, so it cannot pay twice")
			for slot in 2:
				var path := "%s-%d.json" % [str(game.save_base) + "-qa-return-reload", slot]
				if FileAccess.file_exists(path):
					DirAccess.remove_absolute(path)

	# --- The honest ledger ----------------------------------------------------
	var sunbeams: int = int(game.progress.sunbeam_count()) - initial_sunbeams
	var story_events: int = sunbeams + (1 if game.progress.story.get("star-wick", false) else 0) + (1 if game.progress.story.get("star-lantern-lit", false) else 0)
	var interactions: int = fun_total + story_events
	route_seconds = payoff_seconds
	var per_minute := 0.0 if route_seconds <= 0.0 else float(interactions) * 60.0 / route_seconds
	_check(route_seconds > 0.0 and route_seconds < 720.0, "The cold-start route reaches the payoff inside twelve minutes (%.1f s)" % route_seconds)
	_check(bool(on_screen.get("spawn", false)), "The destination is projected on screen at spawn")
	_check(bool(on_screen.get("one-third Grove", false)), "The destination is projected on screen at the first third")
	_check(bool(on_screen.get("two-thirds Words", false)), "The destination is projected on screen at the second third")
	_check(game.progress.story.get("star-lantern-lit", false), "The permanent payoff is saved on the star-lantern-lit flag")
	_check(interactions >= 5, "The route contains real interactions (%d)" % interactions)
	print("OPENING_LOOP: seconds=%.1f fun=%d story=%d interactions=%d per_minute=%.1f destination=%s" % [
		route_seconds, fun_total, story_events, interactions, per_minute, JSON.stringify(on_screen),
	])
	print("CHAPTER2: seconds=%.1f ask=%s ask_visible=%s hint=%s hint_visible=%s payoff=%s" % [chapter2.seconds, str(chapter2.ask), str(chapter2.ask_visible), str(chapter2.hint), str(chapter2.hint_visible), str(chapter2.payoff)])
	_check(teleport_frames == 0, "The route makes no teleport-sized movement (max step %.2f m, %d fall rescues)" % [max_horizontal_step, fall_rescues])
	_check(forced_control_frames == 0, "The route never forces the explorer active (inactive frames %d)" % forced_control_frames)
	print("OPENING_LOOP_ROUTE: spawn=0%% grove=33%% words=66%% payoff=100%% teleports=%d forced_control=%d max_step=%.2f" % [teleport_frames, forced_control_frames, max_horizontal_step])
	# 637: the probe never called `_complete()`, so its own end guard always failed
	# (the second of the two 636 reds). Same fix as qa_first_fifteen in 636.
	_complete()


func _check_wick_reload() -> void:
	# A focused save/reload of the wick state, on a throwaway base, so a child
	# who quits after the storybook and comes back still carries the wick and has
	# not accidentally been given the finished lantern.
	var base: String = str(game.save_base) + "-qa-wick-reload"
	for slot in 2:
		var old := "%s-%d.json" % [base, slot]
		if FileAccess.file_exists(old):
			DirAccess.remove_absolute(old)
	var first := AdventureSave.new(game.catalog, base)
	first.story["star-wick"] = true
	first.write()
	var second := AdventureSave.new(game.catalog, base)
	var kept: bool = second.story.get("star-wick", false) and not second.story.get("star-lantern-lit", false)
	for slot in 2:
		var path := "%s-%d.json" % [base, slot]
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	_check(kept, "A saved star wick reloads as carried and still unlit")


func _latest_disk_story() -> Array:
	var best_revision := -1
	var best_story: Array = []
	for slot in 2:
		var path := "%s-%d.json" % [str(game.progress.base), slot]
		var raw := FileAccess.get_file_as_string(path)
		if raw.is_empty():
			continue
		var parser := JSON.new()
		if parser.parse(raw) != OK or not parser.data is Dictionary:
			continue
		var data: Dictionary = parser.data
		var revision := int(data.get("revision", -1))
		var story: Variant = data.get("story", [])
		if revision > best_revision and story is Array:
			best_revision = revision
			best_story = story
	return best_story


## 657/659: the caption, card, hold and speech channel at the Words arrival
## window. `with_time` lets the 659 watcher tell a state change from a timer tick.
func _words_caption_state(with_time := true) -> String:
	var cap: String = str(game.hud.caption.text) if is_instance_valid(game.hud) and is_instance_valid(game.hud.caption) else "?"
	var card: bool = game.hud.caption_card.visible if is_instance_valid(game.hud) and is_instance_valid(game.hud.caption_card) else false
	var clip := ""
	if game.voice != null and game.voice.stream != null:
		clip = game.voice.stream.resource_path.get_file().get_basename()
	var time_part := "caption_time=%.2f " % float(game.hud.caption_time) if with_time and is_instance_valid(game.hud) else ""
	return "caption='%s' card=%s %svoice_playing=%s voice_clip=%s queue=%d hold=%s owed=%s parked=%s story_flag=%s captions_enabled=%s frame=%d" % [
		cap, str(card), time_part,
		str(game.voice.playing) if game.voice != null else "?", clip, game.line_queue.size(),
		str(game.caption_hold_pending), str(game.caption_hold_owed), str(game.queued_recording),
		str(game.progress.story.has("story-words-arrive")), str(game.hud.captions_enabled), Engine.get_process_frames()]


## 659: keep printing the Words arrival caption state after the 1.0 s check
## window, so the log shows the held caption and the guide that follows it. Runs
## beside the route; prints on any change and at least every 0.5 s, stops when
## the worksheet guide plays or after 14 s.
func _watch_words_caption(t0: int) -> void:
	var last_key := ""
	var last_print := -10000
	while Time.get_ticks_msec() - t0 < 14000:
		await physics_frame
		if not is_instance_valid(game) or not is_instance_valid(game.hud):
			break
		var now := Time.get_ticks_msec()
		var key := _words_caption_state(false)
		if key != last_key or now - last_print >= 500:
			last_key = key
			last_print = now
			print("WORDS_ARRIVAL t=%.3f %s" % [float(now - t0) / 1000.0, _words_caption_state()])
		var clip := ""
		if game.voice != null and game.voice.stream != null:
			clip = game.voice.stream.resource_path.get_file().get_basename()
		if clip == "chapter93-story-guide" and game.voice.playing:
			break


func _assert_opening_quiet(label: String) -> void:
	var caption := ""
	var prompt := ""
	if is_instance_valid(game.hud):
		prompt = str(game.hud.prompt_text)
		if is_instance_valid(game.hud.caption):
			caption = str(game.hud.caption.text)
	var found: Array[String] = []
	for phrase: String in FORBIDDEN_OPENING_TEXT:
		if caption.contains(phrase) or prompt.contains(phrase):
			found.append(phrase)
	_check(found.is_empty(), "No worksheet instruction is visible at %s (caption='%s' prompt='%s')" % [label, caption, prompt])


func _wait_for_control() -> bool:
	# The Play click has already happened in _boot(). A normal Enter skips the
	# opening cinematic; no active flag is written here. Warmup can legitimately
	# take several seconds on a cold shader cache, so give the real handoff time
	# instead of mistaking it for a failure.
	for i in 90:
		await _frames(1)
	print("CONTROL_WAIT: active=%s cinematic=%s playing=%s" % [
		str(explorer.active), str(is_instance_valid(game.cinematic)), str(is_instance_valid(game.cinematic) and game.cinematic.playing),
	])
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		await _tap(KEY_ENTER)
	for i in 1200:
		if explorer.active:
			break
		if i > 0 and i % 180 == 0:
			print("CONTROL_WAIT: frame=%d active=%s cinematic=%s entered=%s" % [
				i, str(explorer.active), str(is_instance_valid(game.cinematic) and game.cinematic.playing), str(game.entered),
			])
		await _frames(1)
	var ok: bool = explorer.active
	_check(ok, "A cold boot hands real control to the explorer without a forced-active fallback")
	return ok


## Walk to the near side of an arch, then through it with real forward input.
## The loop checks the island id every frame and stops the instant the fade
## begins; a stale world target must never drag the route into the next zone.
func _walk_to_arch(portal: Node3D, destination: String, budget := 55.0) -> bool:
	var at := portal.global_position
	var center := Vector3.ZERO
	var away := (center - at)
	away.y = 0.0
	if away.length() < 0.1:
		away = Vector3.BACK
	away = away.normalized()
	var approach := at + away * 9.0
	approach.y = game.island._ground_at(approach.x, approach.z)
	if not await _walk_to(approach, 2.2, budget):
		return false
	_key(KEY_W, true)
	for i in 2400:
		if game.island.id == destination:
			_key(KEY_W, false)
			await _frames(4)
			return true
		if not explorer.active:
			_key(KEY_W, false)
			_check(false, "The measure keeps real control on the way through the arch")
			return false
		await _turn_to(at, 0.12)
		await physics_frame
	_key(KEY_W, false)
	return false


func _wait_for_island(id: String) -> bool:
	for i in 300:
		if game.island.id == id and game.explorer.active:
			return true
		await _frames(1)
	return false


func _portal(destination: String) -> Node3D:
	for portal: Node3D in game.island.portals:
		if String(portal.get_meta("destination", "")) == destination:
			return portal
	return null


## Bounded wait for the HUD caption to show a pinned line (queued speech lands
## after the trigger); returns the last caption seen.
func _wait_caption_line(want: String, frames: int) -> String:
	for i in frames:
		var now := str(game.hud.caption.text)
		if now == want:
			return now
		await _frames(1)
	return str(game.hud.caption.text)


## Chapter 2's lantern is a hold, not a tap: aim at the paper and keep the zap
## button down while the ember climbs (meadow_lantern.gd `_hold_step`).
func _real_hold_at(point: Vector3, seconds: float) -> void:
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
	var started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - started < int(seconds * 1000.0):
		await _frames(1)
	_key(KEY_E, false)
	await _frames(12)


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
	await _frames(18)


func _sample_destination(label: String) -> void:
	var camera := explorer.camera
	var behind := camera.is_position_behind(DESTINATION)
	var screen := camera.unproject_position(DESTINATION)
	var viewport_rect := camera.get_viewport().get_visible_rect()
	var in_rect := viewport_rect.has_point(screen)
	var in_frustum := camera.is_position_in_frustum(DESTINATION)
	var sky_visible: bool = is_instance_valid(game.star_lantern) and is_instance_valid(game.star_lantern.sky) and game.star_lantern.sky.visible
	# A ray from the eye to the lantern catches a trunk or hill that would hide
	# the geometry even when its centre still projects into the viewport.
	var query := PhysicsRayQueryParameters3D.create(camera.global_position, DESTINATION, 1)
	var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(query)
	var occluded: bool = not hit.is_empty() and camera.global_position.distance_to(hit.position) < camera.global_position.distance_to(DESTINATION) - 0.8
	var visible: bool = not behind and in_rect and in_frustum and sky_visible and not occluded
	on_screen[label] = visible
	destination_samples.append({"label": label, "screen": [screen.x, screen.y], "in_rect": in_rect, "frustum": in_frustum, "behind": behind, "occluded": occluded, "visible": visible})
	print("DESTINATION_%s: visible=%s screen=(%.0f,%.0f) rect=%s frustum=%s behind=%s occluded=%s" % [
		label.replace(" ", "_").to_upper(), str(visible), screen.x, screen.y, str(in_rect), str(in_frustum), str(behind), str(occluded),
	])


func _harvest_fun() -> void:
	var route_t: float = (Time.get_ticks_msec() - route_start) / 1000.0 if route_live else -1.0
	if not is_instance_valid(game.island) or not is_instance_valid(game.island.fun_pass):
		print("FUN_MARK route_t=%.1f no-pass" % route_t)
		return
	# Key by island instance, not zone name: a rebuilt island starts its own
	# counter, and keying by name silently dropped its touches (15 real, 13
	# counted on the 11.32 runs).
	var zone: String = "%s#%d" % [game.island.id, game.island.get_instance_id()]
	var current: int = game.island.fun_pass.interactions
	var previous: int = int(fun_seen.get(zone, 0))
	print("FUN_MARK route_t=%.1f zone=%s n=%d seen=%d total=%d" % [route_t, zone, current, previous, fun_total])
	if current > previous:
		fun_total += current - previous
		fun_seen[zone] = current
