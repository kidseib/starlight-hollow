extends "res://tools/qa/qa_base.gd"

# Piece 665: the plinth ring stills, lit and unlit, from the play distance
# (4.5 m) and from far (21 m), in the ending's dusk light at Words.
# Based on docs/qa/660/scripts/qa_660_plinth.gd (same state, pose and framing).
#
#   <engine> --main-pack <StarlightHollow.exe> --windowed --rendering-driver d3d12 \
#     --resolution 1200x690 --position 0,0 --audio-driver Dummy \
#     --qa-no-focus-pause --script <this file> -- <out-dir>

const POSE_LABELS := ["near", "far"]
const POSE_DIST := [4.5, 21.0]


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


func _grab(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	for i in 3:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("Still failed: " + png)
	print("RING665_STILL shot=%s bytes=%d" % [name, FileAccess.get_file_as_bytes(png).size() if FileAccess.file_exists(png) else -1])


func _pose(dist: float, look_at: Vector3) -> void:
	var dest: Vector2 = game.star_lantern.DEST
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


func _scenario() -> void:
	await _skip_cinematic()
	await _seconds(0.6)
	_ensure_playing()
	await _seconds(4.0)
	await _wait_quiet(18.0)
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
	game._cancel_narration("probe665")
	await _seconds(0.5)
	await _wait_quiet(12.0)
	game.island.hour.apply_hour("dusk", false)
	await _seconds(0.8)
	var env: Environment = game.get_node("Air").environment
	print("RING665 hour=%s fog=%.6f ambient=%.3f ending=%s zone=%s lit=%s" % [
		str(game.island.hour.current_hour()), env.fog_density, env.ambient_light_energy,
		str(save.story_ending_done()), str(game.island.id), str(game.star_lantern.lit)])
	var plinth = game.star_lantern.plinth
	_check(is_instance_valid(plinth) and plinth.visible, "the Words plinth is visible")
	_check(is_instance_valid(game.star_lantern.plinth_ring) and game.star_lantern.plinth_ring.visible, "the plinth gold ring is visible in its lit state")
	if not is_instance_valid(plinth):
		_complete()
		return
	var look_at: Vector3 = plinth.global_position + Vector3(0, 0.85, 0)
	explorer.third_person = false
	explorer._apply_view()
	explorer.camera_push = Vector3.ZERO
	game.hud.visible = false
	var names: Array[String] = []
	for lit_state in [true, false]:
		if not lit_state:
			game.star_lantern.lit = false
			game.star_lantern._apply_lit()
			await _frames(4)
			_check(not game.star_lantern.plinth_ring.visible, "the plinth ring is hidden in the unlit state")
			var hoops_tiny := true
			for hoop in game.star_lantern.plinth_halo:
				if is_instance_valid(hoop) and hoop.scale.x > 0.01:
					hoops_tiny = false
			_check(hoops_tiny, "the crossed gold hoops are shrunk in the unlit state")
		for i in POSE_LABELS.size():
			await _pose(POSE_DIST[i], look_at)
			var tag := ("lit" if lit_state else "unlit") + "-" + str(POSE_LABELS[i])
			await _seconds(0.5)
			await _grab("plinth-" + tag)
			names.append("plinth-" + tag + ".png")
	var missing: Array[String] = []
	for n in names:
		if not FileAccess.file_exists(out_dir.path_join(n)):
			missing.append(n)
	print("RING665 out=%s stills=%s missing=%s" % [out_dir, str(names), str(missing)])
	_check(missing.is_empty(), "all four stills were written (missing=%s)" % str(missing))
	_complete()


func _wait_quiet(max_seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game) and not game.voice.playing and game.line_queue.is_empty() and game.queued_recording.is_empty():
			break
		await physics_frame
