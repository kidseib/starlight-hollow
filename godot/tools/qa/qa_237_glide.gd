extends "res://tools/qa/qa_base.gd"

## Piece 237: the glide, driven by each of the three inputs.
##
## Everything here is measured while it runs, not read from the source. One
## keyboard Space held, one pad A held, one touch press held: each has to reach
## the same glide state with the same sink and the same air speed. Then the sail
## before, during and after; the ground the sail buys from an apex; the air steer
## rate; and the one-time hint, which must not repeat on the next fall.
##
## `STARLIGHT_QA_GRABBER=0` and a window make it take stills; headless it only
## prints numbers.

const JUMP_KEY := KEY_SPACE
const SAMPLES := 18
const STEER_SECONDS := 0.35

var hint_events := 0


func _scenario() -> void:
	_settle_play()
	_connect_hint()
	await _frames(20)
	_check(explorer.active, "The child is in control")
	_check(is_instance_valid(explorer.sail), "The sail node is built on the free hand")
	await _stand_still()
	_check(explorer.is_on_floor() and not explorer.sail.visible, "The sail is hidden while she stands")
	_check(explorer.current_clip != "glide", "The body is not on the glide clip while standing (%s)" % explorer.current_clip)

	await _hint_proof()
	await _input_proof("keyboard")
	await _input_proof("pad")
	await _input_proof("touch")
	await _hand_proof()
	await _extra_ground()
	await _steer_proof()
	await _stills()
	_complete()


# --- lifecycle --------------------------------------------------------------


## A window run can lose focus to the console, pause itself and leave the pause
## card open; `_ensure_playing()` is allowed to respect a modal, and a QA probe
## must not. This puts the child in control whatever is on screen.
func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	game.hud.hide_menu()
	paused = false
	explorer.set_active(true)


func _settle_play() -> void:
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _stand_still()
	_force_play()
	await _stand_still()


## A still, then the child back in control: a grab gives a background window
## time to lose focus, and a paused tree paints no caption card.
func _shot(name: String, quiet := true) -> void:
	if quiet:
		_quiet_hud()
	await _capture(name)
	_force_play()
	await _frames(3)


## No caption card and no prompt: a teaching badge or a sail under a line of
## narration is a picture of the wrong thing.
func _quiet_hud() -> void:
	game.hud.caption_time = 0.0
	game.hud.caption_card.hide()
	game.hud.set_prompt("")


func _connect_hint() -> void:
	explorer.glide_hint.connect(func() -> void: hint_events += 1)


func _stand_still() -> void:
	for i in 240:
		if is_instance_valid(explorer) and explorer.is_on_floor() and explorer.velocity.length() < 0.6:
			break
		await _frames(2)
	explorer.velocity = Vector3.ZERO
	for i in 8:
		await physics_frame


# --- input ------------------------------------------------------------------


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


func press_jump(kind: String) -> void:
	match kind:
		"keyboard":
			_key(JUMP_KEY, true)
		"pad":
			_pad_jump(true)
		"touch":
			_touch_jump(true)


func release_jump(kind: String) -> void:
	match kind:
		"keyboard":
			_key(JUMP_KEY, false)
		"pad":
			_pad_jump(false)
		"touch":
			_touch_jump(false)
			# A touch screen is not the only device in the run; put the HUD back
			# where the desktop and pad tests found it.
			explorer.touch_mode = false


## One held input from a standstill: jump, wait for the sail, sample the sink and
## the air speed, let go, and watch the frame it lands on.
func _input_proof(kind: String) -> void:
	await _stand_still()
	var starts_before: int = explorer.glide_starts
	press_jump(kind)
	await _frames(2)
	var held: bool = explorer.jump_hold or Input.is_action_pressed("jump")
	_check(held, "%s: the press reaches the jump input (%s)" % [kind, str(held)])

	var glide_frames := 0
	for i in 180:
		if explorer.gliding:
			break
		glide_frames += 1
		await physics_frame
	_check(explorer.gliding, "%s: the held press opens the glide after %d frame(s)" % [kind, glide_frames])
	_check(explorer.glide_starts == starts_before + 1, "%s: one glide opened" % kind)
	var sail_now: bool = is_instance_valid(explorer.sail) and explorer.sail.visible
	_check(sail_now, "%s: the sail is on screen while gliding" % kind)
	_check(explorer.current_clip == "glide", "%s: the body plays the glide clip (%s)" % [kind, explorer.current_clip])

	# Let the sink settle to its own value before it is read, then hold forward so
	# the air speed measured is the speed the sail really keeps, not the first
	# few frames of the carry.
	await _frames(18)
	_key(KEY_W, true)
	await _frames(24)
	var air_speed := Vector2(explorer.velocity.x, explorer.velocity.z).length()
	var y0: float = explorer.global_position.y
	var t0 := Time.get_ticks_usec()
	for i in SAMPLES:
		await physics_frame
	var t1 := Time.get_ticks_usec()
	var y1: float = explorer.global_position.y
	var sink: float = (y0 - y1) / maxf((t1 - t0) / 1000000.0, 0.0001)
	var vertical: float = explorer.velocity.y
	_key(KEY_W, false)
	print("GLIDE237 input=%s sink=%.2f m/s vy=%.2f air=%.2f m/s glide_ms=%d" % [kind, sink, vertical, air_speed, int((t1 - t0) / 1000.0)])
	_check(sink > 0.6 and sink < 2.6, "%s: she drifts down at %.2f m/s, not a fall" % [kind, sink])
	_check(air_speed > 6.0 and air_speed < 9.0, "%s: the air keeps a forward speed of %.2f m/s" % [kind, air_speed])
	_check(absf(vertical + 1.35) < 0.45, "%s: the sink settles near the glide's own 1.35 m/s (%.2f)" % [kind, vertical])

	release_jump(kind)
	var gone := false
	for i in 240:
		await physics_frame
		if explorer.gliding:
			continue
		gone = not (is_instance_valid(explorer.sail) and explorer.sail.visible)
		break
	_check(gone, "%s: the sail is gone in the first frame the glide ends" % kind)
	await _stand_still()
	_check(not explorer.sail.visible, "%s: the sail is hidden again on the ground" % kind)


# --- hint -------------------------------------------------------------------


## A beat that takes her hands closes the sail there and then. The pause path is
## the one every beat in this tree uses (`set_active(false)`), so it is the one
## measured: the sail and its loop must go on the frame she loses control.
func _hand_proof() -> void:
	await _stand_still()
	press_jump("keyboard")
	for i in 180:
		if explorer.gliding:
			break
		await physics_frame
	_check(explorer.gliding and explorer.sail.visible, "A glide is open before the beat")
	explorer.set_active(false)
	await _frames(2)
	_check(not explorer.gliding, "Losing the hand ends the glide")
	_check(not explorer.sail.visible, "Losing the hand closes the sail in the same frame")
	explorer.set_active(true)
	release_jump("keyboard")
	await _stand_still()
	_check(not explorer.sail.visible, "The sail stays shut after the beat")


## A plain jump with the button tapped: a fall with room under it, no glide. The
## hint must arrive once, and the next fall must not bring it back.
## A jump held eight frames and then let go: a real hop that reaches a real
## height, then falls with the button up, so no sail opens and the hint's own
## condition is what is being measured rather than a tap's cut jump.
func _fall_without_gliding() -> void:
	press_jump("keyboard")
	await _frames(8)
	release_jump("keyboard")
	for i in 400:
		if explorer.is_on_floor() and not explorer.gliding:
			break
		await physics_frame


func _hint_proof() -> void:
	await _stand_still()
	var before: int = hint_events
	await _fall_without_gliding()
	var shown := false
	var hint_frames := 0
	for i in 40:
		await physics_frame
		if hint_events > before:
			shown = true
		if explorer.is_on_floor() and hint_frames > 0:
			break
		hint_frames += 1
	_check(shown, "The first fall with room shows the hint once (%d event(s))" % (hint_events - before))
	var text: String = game.hud.hint_text
	print("HINT237 shown=%s text='%s' hinted=%s" % [str(shown), text, str(explorer.glide_hinted)])
	_check(not text.is_empty(), "The HUD carries the hint line")
	_check(text.split(" ").size() < 12, "The hint is under twelve words (%d)" % text.split(" ").size())
	_check(explorer.glide_hinted, "The child is marked as taught")
	if not DisplayServer.get_name() == "headless":
		await _shot("237-05-hint")

	await _stand_still()
	var second: int = hint_events
	await _fall_without_gliding()
	await _seconds(1.6)
	_check(hint_events == second, "A second fall does not show the hint again")

	# Piece 232's rule: the timer is not the card. With the caption timer running
	# and no card on screen, the hint still draws, and it still draws while the
	# card is really up it waits.
	game.hud.caption_time = 3.2
	game.hud.captions_enabled = false
	await _frames(3)
	_check(not game.hud.caption_card.visible, "Captions off: the timer runs with no card")
	if not DisplayServer.get_name() == "headless":
		await _shot("237-06-hint-timer-no-card")
	# And the other way round: with a card really on screen the hint waits, even
	# with its own timer still running. The card is put up directly, the way the
	# world puts it up for a line, because a background window's own `_process`
	# cannot be trusted to paint one at the moment a probe looks.
	_force_play()
	game.hud.captions_enabled = true
	game.hud.caption.text = "A line is up on the card."
	game.hud.caption_card.show()
	game.hud.caption_time = 3.2
	await _frames(3)
	_check(game.hud.caption_card.visible, "A caption card is on screen")
	_check(not game.hud.hint_text.is_empty(), "The hint is still pending while the card is up")
	if not DisplayServer.get_name() == "headless":
		await _shot("237-07-hint-card-up", false)
	game.hud.caption_time = 0.0
	game.hud.captions_enabled = true
	game.hud.caption_card.hide()
	await _frames(3)


# --- distance ---------------------------------------------------------------


## Jump from a standstill with forward held, and measure how far she travels
## horizontally between the apex and the height she launched from. Twice: with a
## tap, and with the button held so the sail opens.
func _apex_ground(glide: bool) -> Dictionary:
	await _stand_still()
	game.hud.hint_text = ""
	var start: Vector3 = explorer.global_position
	var apex := start
	var apex_at := 0
	var frames := 0
	var released := false
	_key(KEY_W, true)
	press_jump("keyboard")
	await _frames(2)
	var landed_at := -1
	var glide_frames := 0
	for i in 600:
		await physics_frame
		frames += 1
		if explorer.gliding:
			glide_frames += 1
		var at: Vector3 = explorer.global_position
		if at.y > apex.y:
			apex = at
			apex_at = frames
		# Both runs leave the ground the same way, with the button held to the
		# apex. Only what happens at the top differs: one lets go, one keeps the
		# sail open. That is the only fair comparison of what the sail is worth.
		if not released and frames > 6 and at.y < apex.y - 0.02:
			released = true
			if not glide:
				release_jump("keyboard")
		if frames > apex_at + 2 and at.y <= start.y + 0.05:
			landed_at = frames
			break
		if explorer.is_on_floor() and frames > 6:
			landed_at = frames
			break
	var end_at: Vector3 = explorer.global_position
	_key(KEY_W, false)
	release_jump("keyboard")
	var travelled := Vector2(end_at.x - apex.x, end_at.z - apex.z).length()
	print("APEX237 glide=%s apex_y=%.2f start_y=%.2f rise=%.2f from_apex=%.2f m frames=%d end_y=%.2f released=%s glide_frames=%d" % [
		str(glide), apex.y, start.y, apex.y - start.y, travelled, frames, end_at.y, str(released), glide_frames])
	if not glide:
		await _stand_still()
	return {"from_apex": travelled, "apex_y": apex.y, "frames": frames, "sink": 0.0}


func _extra_ground() -> void:
	var plain := await _apex_ground(false)
	await _stand_still()
	var sailed := await _apex_ground(true)
	await _stand_still()
	var extra: float = sailed["from_apex"] - plain["from_apex"]
	print("EXTRA237 plain=%.2f m glide=%.2f m extra=%.2f m" % [plain["from_apex"], sailed["from_apex"], extra])
	_check(plain["from_apex"] > 1.0, "A plain jump carries %.2f m past its apex" % plain["from_apex"])
	_check(sailed["from_apex"] > plain["from_apex"] + 3.0,
		"The sail carries %.2f m past the apex against %.2f m (%.2f m more)" % [sailed["from_apex"], plain["from_apex"], extra])


# --- steer ------------------------------------------------------------------


## How fast she can change her sideways speed: on the ground, then in the air
## with the sail open. The glide is meant to be the sharper of the two.
## The four stills of the sail: on the ground, open in the air, later in the
## drift, and gone the moment she lands. A window only; headless takes none.
func _stills() -> void:
	if DisplayServer.get_name() == "headless":
		return
	await _stand_still()
	await _shot("237-01-ground")
	await _stand_still()
	press_jump("keyboard")
	for i in 180:
		if explorer.gliding:
			break
		await physics_frame
	_ensure_playing()
	await _shot("237-02-sail-open")
	await _frames(10)
	await _shot("237-03-sail-late")
	release_jump("keyboard")
	for i in 240:
		if explorer.is_on_floor() and not explorer.gliding:
			break
		await physics_frame
	await _shot("237-04-landed")
	_check(not explorer.sail.visible, "The landed still has no sail in it")


## The sideways speed gained over four physics frames from a standstill: she is
## given a clean sideways start, so the number is how fast she can turn her
## drift, not how fast she was already going. Both runs use one fixed axis, so a
## world that turns the child between frames cannot fake the number.
func _steer_gain(glide: bool) -> float:
	await _stand_still()
	if glide:
		press_jump("keyboard")
		for i in 180:
			if explorer.gliding:
				break
			await physics_frame
		await _frames(10)
	var right: Vector3 = explorer.basis.x
	explorer.velocity = Vector3(0.0, explorer.velocity.y, 0.0)
	await _frames(1)
	var before := explorer.velocity.dot(right)
	var t0 := Time.get_ticks_usec()
	_key(KEY_A, true)
	for i in 4:
		await physics_frame
	var t1 := Time.get_ticks_usec()
	var after := explorer.velocity.dot(right)
	_key(KEY_A, false)
	if glide:
		release_jump("keyboard")
	var ms := (t1 - t0) / 1000.0
	# Divided by the four physics frames at the project's own 60 Hz, not by the
	# wall clock: a probe that divides by a stopwatch reads a different number on
	# every run for the same step.
	var rate := absf(after - before) / (4.0 / 60.0)
	print("STEER237 glide=%s before=%.2f after=%.2f gain=%.2f vy=%.2f frames=4 ms=%.1f rate=%.1f m/s^2" % [
		str(glide), before, after, absf(after - before), explorer.velocity.y, ms, rate])
	return rate


func _steer_proof() -> void:
	var ground_rate := await _steer_gain(false)
	var air_rate := await _steer_gain(true)
	print("STEER237 ground=%.1f m/s^2 air=%.1f m/s^2" % [ground_rate, air_rate])
	_check(ground_rate > 25.0 and air_rate > 25.0, "Both steering rates are real (%.1f ground, %.1f air)" % [ground_rate, air_rate])
	_check(air_rate > ground_rate, "The sail steers a little sharper than the ground (%.1f against %.1f)" % [air_rate, ground_rate])
	await _stand_still()

	_check(hint_events == 1, "The hint fired exactly once in the whole run (%d)" % hint_events)
	_check(not explorer.sail.visible, "The sail is hidden at the end of the run")
