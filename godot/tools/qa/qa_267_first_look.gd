extends "res://tools/qa/qa_base.gd"

## 267: does a first look at the bud reveal view cost about a second from any
## camera, or only from the child's walk?
##
## The child's own arrival at this view costs 987-1,015 ms (266, traced route).
## This probe stands a body on the same spot at about two seconds after control,
## turns it to the same view, and times the frames that draw it. If the first
## look costs about the same here, the cost belongs to the view and the walk is
## irrelevant. If it is cheap, the cost belongs to something the walk does.
##
##   powershell -File tools/qa/windows/qa.ps1 -Out build/qa/267-look \
##     -Scenario tools/qa/qa_267_first_look.gd

const STAND := Vector3(3.8, 0.0, 7.8)


func _scenario() -> void:
	await _press_play()
	await _frames(14)
	await _skip_cinematic()
	await _frames(10)
	var bud: Node3D = game.opening.beams.get("meadow-sunbeam-root")
	if not is_instance_valid(bud):
		_note("FIRSTLOOK no bud in the opening")
		return
	var ground := _ray_ground(STAND.x, STAND.z)
	# A body on the reveal spot, aimed away from the view first, so the first
	# frame that draws the bud view is a real first look and not a continuation.
	explorer.global_position = Vector3(STAND.x, ground + 0.05, STAND.z)
	explorer.velocity = Vector3.ZERO
	await _frames(3)
	# Nothing on screen yet that this probe is testing: the eye is still where
	# the body was put, facing the spawn heading.
	_timed("settled")
	await _turn_to(bud.global_position, 0.05)
	await _pitch_to(bud.global_position)
	_timed("first_look")
	_timed("second_look")
	_timed("third_look")
	# 268: watch what the game is doing when the 650 ms frame lands. Every frame
	# over 60 ms is printed with the caption, card and voice state beside it, so the
	# cost can be named instead of guessed.
	await _watch(6.0)
	# 269: the same frame with no pause before it. If this one is cheap and the
	# one after a 0.4 s pause is expensive, the pause is the trigger and not the
	# game's state.
	_timed("post_watch_look")
	# 269: does the cost follow the length of the pause? If a 0.2 s pause costs
	# about 200 ms and a 1.0 s pause about 1,000 ms, the frame is paying for the
	# wait, not for the game, and the 650-900 ms "stationary lever" is an artifact
	# of an unfocused window that stops presenting while nothing asks for frames.
	await _seconds(0.2)
	_timed("pause_0_2")
	await _seconds(1.0)
	_timed("pause_1_0")
	# The same look again after a pause: a cached look must be cheap, or the
	# frame after the first is carrying work of its own.
	await _seconds(0.4)
	_timed("cached_look")
	_note("FIRSTLOOK stand=(%.1f,%.1f) ground=%.2f bud=(%.1f,%.1f,%.1f)" % [
		STAND.x, STAND.z, ground, bud.global_position.x, bud.global_position.y, bud.global_position.z])
	# Phase 2: the same look in a world that was just rebuilt, which is how the
	# route reaches it on the second pass. Phase 1 was a first look in the world
	# the game booted; if phase 1 is cheap and phase 2 costs a second, the cost
	# belongs to the rebuild and not to the view or to the walk.
	game._travel("meadow")
	await _seconds(1.4)
	var bud2: Node3D = game.opening.beams.get("meadow-sunbeam-root")
	if not is_instance_valid(bud2):
		_note("FIRSTLOOK no bud after rebuild")
		return
	explorer.global_position = Vector3(STAND.x, _ray_ground(STAND.x, STAND.z) + 0.05, STAND.z)
	explorer.velocity = Vector3.ZERO
	await _frames(3)
	await _turn_to(bud2.global_position, 0.05)
	await _pitch_to(bud2.global_position)
	_timed("rebuilt_first_look")
	_timed("rebuilt_second_look")
	_timed("rebuilt_third_look")
	# Phase 3: the same look after the same amount of game time the walk spends
	# between the rebuild and the bud (about fifteen seconds), with the body
	# standing on the spot and facing away the whole time. If this costs a second,
	# the cost belongs to what the running game builds up, not to the view.
	explorer.global_position = Vector3(STAND.x, _ray_ground(STAND.x, STAND.z) + 0.05, STAND.z)
	await _seconds(15.0)
	await _turn_to(bud2.global_position, 0.05)
	await _pitch_to(bud2.global_position)
	_timed("waited_first_look")
	_timed("waited_second_look")
	# Phase 4: stand still and watch, because phase 1-3 showed a ~650 ms frame
	# four tenths of a second after a stationary look, with no new view. If the
	# reveal's second belongs to a periodic cost like that, it shows up here with
	# its period.
	var watch_started := Time.get_ticks_msec()
	var last := Time.get_ticks_msec()
	while Time.get_ticks_msec() - watch_started < 20000:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_msec()
		var spent := now - last
		last = now
		if spent >= 100:
			print("FIRSTLOOK spike at=%.1f ms=%d draws=%d" % [
				float(now - watch_started) / 1000.0, spent,
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])


func _watch(seconds: float) -> void:
	var started := Time.get_ticks_msec()
	var last := started
	while Time.get_ticks_msec() - started < int(seconds * 1000.0):
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_msec()
		var spent := now - last
		last = now
		if spent < 60:
			continue
		var hud: Node = game.hud
		var card := false
		var caption_len := 0
		var caption_time := 0.0
		if is_instance_valid(hud):
			card = hud.caption_card.visible if hud.caption_card != null else false
			caption_len = hud.caption.text.length() if hud.caption != null else 0
			caption_time = hud.caption_time
		print("FIRSTLOOK watch t=%.2f ms=%d card=%s caption_len=%d caption_time=%.2f" % [
			float(now - started) / 1000.0, spent, str(card), caption_len, caption_time])


func _timed(label: String) -> void:
	var started := Time.get_ticks_msec()
	await RenderingServer.frame_post_draw
	var spent := Time.get_ticks_msec() - started
	var hud: Node = game.hud
	var card := false
	var caption_len := 0
	var caption_time := 0.0
	if is_instance_valid(hud):
		card = hud.caption_card.visible if hud.caption_card != null else false
		caption_len = hud.caption.text.length() if hud.caption != null else 0
		caption_time = hud.caption_time
	print("FIRSTLOOK %s ms=%d card=%s caption_len=%d caption_time=%.2f" % [
		label, spent, str(card), caption_len, caption_time])


func _ray_ground(x: float, z: float) -> float:
	if not is_instance_valid(explorer):
		return 0.0
	var space := explorer.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(Vector3(x, 40.0, z), Vector3(x, -40.0, z))
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return 0.0
	return float(hit.position.y)
