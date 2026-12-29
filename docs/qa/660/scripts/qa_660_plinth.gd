extends "res://tools/qa/qa_base.gd"

# Piece 660: the payout plinth's gold ring read from near, mid and far in Words
# at the ending's dusk light. Takes 1200x690 stills from the child's eye height
# (first person, HUD hidden) at three distances and one far still with the HUD
# and reticle on screen, and measures frame times at each pose.
#
#   <engine> --path godot --windowed --rendering-driver d3d12 \
#     --resolution 1200x690 --position 0,0 --audio-driver Dummy \
#     --qa-no-focus-pause --script <this file> -- <out-dir>

const POSE_LABELS := ["near", "mid", "far"]
## Metres north of the plinth along the walk from the Words arrival.
const POSE_DIST := [4.5, 11.0, 21.0]


class FrameMeter extends Node:
	var last_us := 0
	var samples: Array = []
	var on := false

	func start() -> void:
		last_us = Time.get_ticks_usec()
		samples.clear()
		on = true

	func stop() -> void:
		on = false

	func _process(_delta: float) -> void:
		if not on:
			return
		var now := Time.get_ticks_usec()
		if last_us > 0:
			samples.append(float(now - last_us) / 1000.0)
		last_us = now

	func _sorted() -> Array:
		var out: Array = samples.duplicate()
		out.sort()
		return out

	func stat(key: String) -> float:
		var s := _sorted()
		if s.is_empty():
			return 0.0
		match key:
			"max": return float(s[-1])
			"p95": return float(s[clampi(int(ceil(float(s.size()) * 0.95)) - 1, 0, s.size() - 1)])
			"p50": return float(s[int(s.size() / 2)])
			"avg":
				var sum := 0.0
				for v in s:
					sum += v
				return sum / float(s.size())
		return 0.0

	func over(limit: float) -> int:
		var n := 0
		for v in samples:
			if v > limit:
				n += 1
		return n


func _travel_to(id: String) -> bool:
	game.progress.zone = id
	game.progress.write()
	game._travel(id)
	for i in 900:
		await _frames(1)
		if is_instance_valid(game.island) and game.island.id == id and not game.travel_queued:
			break
	await _seconds(2.0)
	_ensure_playing()
	await _frames(8)
	return is_instance_valid(game.island) and game.island.id == id


func _scenario() -> void:
	await _skip_cinematic()
	await _seconds(0.6)
	_ensure_playing()
	await _seconds(4.0)
	await _wait_quiet(18.0)
	# The payoff has happened: the wick is carried home and the sky lantern is
	# lit, so the plinth socket and its gold ring are in their lit state. The
	# ending has played too (all seven lantern flags, story-ending), so the light
	# is the ending's own pull-back.
	var save = game.progress
	save.story["star-wick"] = true
	save.story["star-lantern-lit"] = true
	save.story["story-ending"] = true
	for z in ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]:
		save.story["lantern-" + z] = true
	save.write()
	if not await _travel_to("words"):
		_check(false, "the probe travels to Words")
		_complete()
		return
	game._cancel_narration("probe660")
	await _seconds(0.5)
	await _wait_quiet(12.0)
	# The hour the ending's dusk light is: Words's authored hour, dusk.
	game.island.hour.apply_hour("dusk", false)
	await _seconds(0.8)
	var env: Environment = game.get_node("Air").environment
	print("PLINTH660 hour=%s fog=%.6f ambient=%.3f ending=%s zone=%s lit=%s" % [
		str(game.island.hour.current_hour()), env.fog_density, env.ambient_light_energy,
		str(save.story_ending_done()), str(game.island.id),
		str(game.star_lantern.lit)])
	var plinth = game.star_lantern.plinth
	_check(is_instance_valid(plinth) and plinth.visible, "the Words plinth is visible")
	_check(is_instance_valid(game.star_lantern.plinth_ring) and game.star_lantern.plinth_ring.visible, "the plinth gold ring is visible in its lit state")
	if not is_instance_valid(plinth):
		_complete()
		return
	var dest: Vector2 = game.star_lantern.DEST
	var ring_center: Vector3 = game.star_lantern.plinth_ring.global_position
	var look_at: Vector3 = plinth.global_position + Vector3(0, 0.85, 0)
	print("PLINTH660 plinth=%s ring=%s ring_radius=%.3f ring_thickness=%.3f socket=%s" % [
		str(plinth.global_position.round()), str(ring_center.round()),
		_ring_radius(game.star_lantern.plinth_ring), _ring_thickness(game.star_lantern.plinth_ring),
		str(game.star_lantern.plinth_socket.global_position.round()) if is_instance_valid(game.star_lantern.plinth_socket) else "none"])
	explorer.third_person = false
	explorer._apply_view()
	explorer.camera_push = Vector3.ZERO
	var meter := FrameMeter.new()
	root.add_child(meter)
	for i in POSE_LABELS.size():
		var label: String = POSE_LABELS[i]
		var dist: float = POSE_DIST[i]
		var px: float = dest.x
		var pz: float = dest.y + dist
		var gy: float = game.island._ground_at(px, pz)
		explorer.global_position = Vector3(px, gy + 0.05, pz)
		explorer.velocity = Vector3.ZERO
		await _frames(4)
		_aim_at(look_at)
		await _seconds(0.9)
		explorer.camera.make_current()
		await _frames(6)
		var cam: Camera3D = explorer.camera
		var behind := cam.is_position_behind(look_at)
		var screen := cam.unproject_position(look_at)
		var vp: Vector2 = cam.get_viewport().get_visible_rect().size
		var gap: float = Vector2(explorer.global_position.x - dest.x, explorer.global_position.z - dest.y).length()
		# Projected size of the existing ring (outer diameter) in pixels.
		var ring_r := _ring_radius(game.star_lantern.plinth_ring)
		var ring_l := cam.unproject_position(ring_center + Vector3(-ring_r, 0, 0))
		var ring_rr := cam.unproject_position(ring_center + Vector3(ring_r, 0, 0))
		var ring_top := cam.unproject_position(ring_center + Vector3(0, ring_r, 0))
		var ring_bot := cam.unproject_position(ring_center + Vector3(0, -ring_r, 0))
		var occluded := false
		var query := PhysicsRayQueryParameters3D.create(cam.global_position, look_at, 1)
		var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty() and cam.global_position.distance_to(hit.position) < cam.global_position.distance_to(look_at) - 0.6:
			occluded = true
		print("POSE660 label=%s gap=%.2f child=%s cam=%s look=%s screen=(%.0f,%.0f) of %s behind=%s occluded=%s ring_px=%.1fx%.1f" % [
			label, gap, str(explorer.global_position.round()), str(cam.global_position.round()),
			str(look_at.round()), screen.x, screen.y, str(vp), str(behind), str(occluded),
			absf(ring_rr.x - ring_l.x), absf(ring_bot.y - ring_top.y)])
		_check(not behind and screen.x >= 0 and screen.y >= 0 and screen.x <= vp.x and screen.y <= vp.y and not occluded,
			"%s pose sees the plinth ring on screen (screen=%.0f,%.0f occluded=%s)" % [label, screen.x, screen.y, str(occluded)])
		# Clean still without the HUD, the same pose in before and after.
		game.hud.visible = false
		await _frames(3)
		await _seconds(0.5)
		await _frames(3)
		await _capture("plinth-%s" % label)
		# Frame cost at this pose with the HUD back on (the real play view).
		game.hud.visible = true
		await _seconds(1.0)
		meter.start()
		await _seconds(5.0)
		meter.stop()
		print("FRAME660 pose=%s samples=%d avg=%.2f p50=%.2f p95=%.2f max=%.2f over_22_2=%d draws=%d objects=%d" % [
			label, meter.samples.size(), meter.stat("avg"), meter.stat("p50"), meter.stat("p95"),
			meter.stat("max"), meter.over(22.2),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))])
		# The far pose also gets one still with the HUD and reticle on screen.
		if label == "far":
			await _frames(4)
			await _capture("plinth-far-hud")
	var names := ["plinth-near.png", "plinth-mid.png", "plinth-far.png", "plinth-far-hud.png"]
	var missing: Array[String] = []
	for n in names:
		if not FileAccess.file_exists(out_dir.path_join(n)):
			missing.append(n)
	print("PLINTH660 out=%s stills=%s missing=%s" % [out_dir, str(names), str(missing)])
	_check(missing.is_empty(), "all four stills were written (missing=%s)" % str(missing))
	_complete()


func _wait_quiet(max_seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game) and not game.voice.playing and game.line_queue.is_empty() and game.queued_recording.is_empty():
			break
		await physics_frame


func _ring_radius(ring: MeshInstance3D) -> float:
	if not is_instance_valid(ring):
		return 0.0
	var torus := ring.mesh as TorusMesh
	return torus.outer_radius if torus != null else 0.0


func _ring_thickness(ring: MeshInstance3D) -> float:
	if not is_instance_valid(ring):
		return 0.0
	var torus := ring.mesh as TorusMesh
	return (torus.outer_radius - torus.inner_radius) if torus != null else 0.0
