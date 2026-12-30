extends "res://tools/qa/qa_base.gd"

# Piece 683: the carry stand at the distance that used to fail.
#
# Stands the child at the exact spot a failing qa_first_five run stopped:
# 1.386 m from the Meadow colour SortingHollow (hollow (10.97, 21.54), child
# (11.16, 22.92)), at one hour (env STARLIGHT_QA_HOUR, default "dawn"), third
# person, HUD on. Two stills per run:
#   reach-<hour>-stand.png  child at the failed stand, empty-handed; the walk
#                           up wakes the opening-arc cue over the right stone;
#                           the hollow's sockets are in view.
#   reach-<hour>-carry.png  the right stone put in her hand at the same stand,
#                           0.7 s later: on the 1.54 m reach the stone is
#                           delivered and the lesson is solved; on the old
#                           1.35 m reach nothing happens (stone still carried).
# Runs on the pre-fix tree (old reach: the counted check fails, still written)
# and on the fixed tree. Diagnostic only; changes no game rule.
#
#   <engine> --path <project>/godot --windowed --rendering-driver d3d12
#     --resolution 1200x690 --position 0,0 --audio-driver Dummy
#     --qa-no-focus-pause --data-root=<dir> --script <this> -- <out-dir>
#   env: STARLIGHT_QA_HOUR=dawn|green-noon

const LESSON_ID := "meadow-color"
const STAND_DIST := 1.386
## Direction from the hollow to the stand measured in the failing run.
const FAIL_DIR := Vector2(0.19, 1.38)


func _lesson() -> LessonStation:
	if not is_instance_valid(game) or not is_instance_valid(game.island):
		return null
	for item: LessonStation in game.island.lessons:
		if item.definition != null and item.definition.id == LESSON_ID:
			return item
	return null


func _grab(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	for i in 3:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("Still failed: " + png)
	print("REACH683_STILL shot=%s bytes=%d" % [name, FileAccess.get_file_as_bytes(png).size() if FileAccess.file_exists(png) else -1])


func _wake_meadow() -> void:
	game.opening.rescue_ready = true
	for beam: String in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
		game.opening.collect(beam)
	game._set_opening_visibility()
	await _frames(8)


func _wait_quiet(max_seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game) and not game.voice.playing and game.line_queue.is_empty() and game.queued_recording.is_empty():
			break
		await physics_frame


func _scenario() -> void:
	var hour := OS.get_environment("STARLIGHT_QA_HOUR")
	if hour.is_empty():
		hour = "dawn"
	await _skip_cinematic()
	await _seconds(0.6)
	_ensure_playing()
	await _seconds(3.0)
	await _wait_quiet(18.0)
	await _wake_meadow()
	game._cancel_narration("probe683")
	await _seconds(0.5)
	await _wait_quiet(8.0)
	var lesson := _lesson()
	_check(lesson != null, "the Meadow colour carry lesson is in the world")
	if lesson == null:
		_complete()
		return
	var hollow := lesson.fixture.global_position
	var dir := FAIL_DIR.normalized()
	var stand := Vector3(hollow.x + dir.x * STAND_DIST, hollow.y + 0.05, hollow.z + dir.y * STAND_DIST)
	game.island.hour.apply_hour(hour, false)
	await _seconds(0.6)
	game.hud.visible = true
	explorer.third_person = true
	explorer.global_position = stand
	explorer.velocity = Vector3.ZERO
	var face := hollow - stand
	explorer.rotation.y = atan2(-face.x, -face.z)
	explorer.look_pitch = -0.56
	explorer.camera_push = Vector3.ZERO
	explorer.camera.make_current()
	# Let the chase camera settle behind the child, then wake the lesson cue
	# (opening arc: a warm glow over the right loose stone, no spoken line).
	await _seconds(1.2)
	lesson.approach()
	# Hold the zone caption card off while framing the stand (same as the 680
	# stills); a new lesson caption (the solve card) still comes up by itself.
	for i in 22:
		game.hud.caption_time = 0.0
		await _frames(1)
	var at := explorer.global_position
	var flat := Vector2(at.x - hollow.x, at.z - hollow.z).length()
	# Read the constant dynamically: the pre-fix tree has no DEPOSIT_REACH.
	var reach_text := "old 1.35"
	var consts: Dictionary = (LessonStation as Script).get_script_constant_map()
	if consts.has("DEPOSIT_REACH"):
		reach_text = "DEPOSIT_REACH=%.2f" % float(consts["DEPOSIT_REACH"])
	print("REACH683 hour=%s stage=stand hollow=(%.2f, %.2f, %.2f) child=(%.2f, %.2f, %.2f) dist=%.3f reach=%s prompted=%s carrying=%d" % [
		hour, hollow.x, hollow.y, hollow.z, at.x, at.y, at.z, flat,
		reach_text, str(lesson.prompted), lesson.carrying])
	await _grab("reach-%s-stand" % hour)
	var index := -1
	for i in lesson.choices.size():
		if str(lesson.choices[i].key) == str(lesson.answers[0]):
			index = i
			break
	_check(index >= 0, "the right loose stone is in the world (%s)" % hour)
	if index < 0:
		_complete()
		return
	lesson._pick_up(index)
	await _seconds(0.7)
	var at2 := explorer.global_position
	var flat2 := Vector2(at2.x - hollow.x, at2.z - hollow.z).length()
	var counted: bool = lesson.solved and game.progress.solved.has(LESSON_ID)
	print("REACH683 hour=%s stage=carry dist=%.3f carrying=%d solved=%s ring=%s counted=%s" % [
		hour, flat2, lesson.carrying, str(lesson.solved), str(lesson.practice_ring.visible), str(counted)])
	_check(counted, "the right stone in hand at the 1.386 m stand counts (%s)" % hour)
	await _grab("reach-%s-carry" % hour)
	_complete()
