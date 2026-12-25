extends "res://tools/qa/qa_base.gd"

## The opening arc, driven only by synthetic pad events through the real input
## path: title -> A -> opening -> Start pause -> d-pad to Comfort settings ->
## A to open -> d-pad to Video quality -> A changes the level -> d-pad to Back ->
## A closes -> A resumes play.
##
## It cannot prove stick feel, deadzone or drift: those need a physical pad. It
## does prove every button on this arc takes the real event route, and that the
## world prompts and the legend speak pad words after pad input.

const VideoQuality = preload("res://ui/video_quality.gd")


func boot_with_play() -> bool:
	return false


func _scenario() -> void:
	await _frames(12)
	var hud = game.hud
	_check(hud.start_card.visible, "The title card is up")
	for i in 60:
		if hud.enter_button.has_focus():
			break
		await _frames(1)
	_check(hud.enter_button.has_focus(), "Play has focus before any input")

	await _pad(JOY_BUTTON_A)
	await _frames(6)
	_check(not hud.start_card.visible, "A starts the game from the title")

	# The opening cinematic gives control back on its own or on a press.
	for i in 24:
		if explorer.active:
			break
		await _pad(JOY_BUTTON_A)
		await _seconds(0.5)
	_check(explorer.active, "The child is in control after the opening")
	# The opening consumes the skip press, so the last pad event may have landed
	# before play started. One live stick event in play is the child's own first
	# move, and the legend must follow it.
	await _pad_activity()

	_check("A  Hop" in hud.control_hint(), "The legend shows pad words: " + hud.control_hint())
	hud.set_prompt("Q  Leafwhisk  •  hold ✦ near a vine")
	_check("B  " in hud.prompt_text and not "Q  " in hud.prompt_text, "A world prompt shows pad buttons: " + hud.prompt_text)
	hud.set_prompt("")

	await _pad(JOY_BUTTON_START)
	await _frames(6)
	_check(hud.start_card.visible and "break" in hud.heading.text, "Start opens the pause card")

	var reached := _focus_has("Comfort")
	for i in 12:
		if reached:
			break
		await _pad(JOY_BUTTON_DPAD_DOWN)
		reached = _focus_has("Comfort")
	_check(reached, "The d-pad reaches Comfort settings")
	await _pad(JOY_BUTTON_A)
	await _frames(4)
	_check(is_instance_valid(hud.comfort) and hud.comfort.visible, "A opens Comfort settings")

	reached = root.gui_get_focus_owner() == hud.quality_button
	for i in 24:
		if reached:
			break
		await _pad(JOY_BUTTON_DPAD_DOWN)
		reached = root.gui_get_focus_owner() == hud.quality_button
	_check(reached, "The d-pad reaches Video quality")
	var before: String = hud.quality
	await _pad(JOY_BUTTON_A)
	await _frames(4)
	_check(hud.quality != before, "A changes the video level (%s to %s)" % [before, hud.quality])
	_check(is_equal_approx(explorer.camera.far, float(VideoQuality.FAR[hud.quality])), "The level reached the camera (far %.0f m)" % explorer.camera.far)

	reached = root.gui_get_focus_owner() == hud.view_button
	for i in 24:
		if reached:
			break
		await _pad(JOY_BUTTON_DPAD_DOWN)
		reached = root.gui_get_focus_owner() == hud.view_button
	_check(reached, "The d-pad reaches the View button")
	var was_third: bool = explorer.third_person
	await _pad(JOY_BUTTON_A)
	await _frames(4)
	_check(explorer.third_person != was_third, "A switches the view (%s)" % ("third" if explorer.third_person else "first"))
	_check(explorer.body.visible == explorer.third_person, "The body follows the view")
	await _pad(JOY_BUTTON_A)
	await _frames(4)
	_check(explorer.third_person == was_third, "A switches the view back")

	reached = _focus_has("Back")
	for i in 40:
		if reached:
			break
		await _pad(JOY_BUTTON_DPAD_DOWN if i < 20 else JOY_BUTTON_DPAD_UP)
		reached = _focus_has("Back")
	_check(reached, "The d-pad reaches Back")
	await _pad(JOY_BUTTON_A)
	await _frames(4)
	_check(is_instance_valid(hud.comfort) and not hud.comfort.visible, "A closes Comfort settings")

	await _pad(JOY_BUTTON_START)
	await _frames(6)
	_check(explorer.active and not hud.start_card.visible, "Start resumes play")

	var before_rb: bool = explorer.third_person
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	await _frames(4)
	_check(explorer.third_person != before_rb, "RB toggles the view in play")
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	await _frames(4)
	_check(explorer.third_person == before_rb, "RB toggles it back")

	# The Comfort row must follow a view change it did not make: switch with RB
	# in play, then read the row without pressing it, and the same with V.
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	await _frames(4)
	hud._show_comfort()
	await _frames(3)
	var row_rb := "Camera: " + ("Third person" if explorer.third_person else "First person")
	_check(hud.view_button.text == row_rb, "The Comfort row follows RB (%s)" % hud.view_button.text)
	await _pad(JOY_BUTTON_B)
	await _frames(4)
	_key(KEY_V, true)
	await _frames(2)
	_key(KEY_V, false)
	await _frames(4)
	hud._show_comfort()
	await _frames(3)
	var row_v := "Camera: " + ("Third person" if explorer.third_person else "First person")
	_check(hud.view_button.text == row_v, "The Comfort row follows V (%s)" % hud.view_button.text)
	await _pad(JOY_BUTTON_B)
	await _frames(4)
	if explorer.third_person != before_rb:
		_key(KEY_V, true)
		await _frames(2)
		_key(KEY_V, false)
		await _frames(3)

	# The journal (codex) and the ending are the other two screens the child
	# must reach without a mouse.
	await _pad(JOY_BUTTON_LEFT_SHOULDER)
	await _frames(6)
	_check(hud.codex_open(), "LB opens the codex")
	await _pad(JOY_BUTTON_LEFT_SHOULDER)
	await _frames(6)
	_check(not hud.codex_open() and explorer.active, "LB closes the codex")

	hud.show_celebration_book()
	await _frames(4)
	_check(hud.celebration_book_open(), "The ending book opens over play")
	_check(hud.celebration_return.has_focus(), "The ending book hands focus to its button")
	await _pad(JOY_BUTTON_A)
	await _frames(4)
	_check(not hud.celebration_book_open() and explorer.active, "A closes the ending book")

	hud._show_comfort()
	await _frames(3)
	await _pad(JOY_BUTTON_B)
	await _frames(4)
	_check(not hud.comfort.visible, "B cancels out of Comfort settings")

	await _pad(JOY_BUTTON_START)
	await _frames(4)
	await _pad(JOY_BUTTON_B)
	await _frames(4)
	_check(explorer.active and not hud.start_card.visible, "B leaves the pause card")
	_complete()


func _focus_text() -> String:
	var owner := root.gui_get_focus_owner()
	if owner is Button:
		return (owner as Button).text
	return str(owner)


func _focus_has(word: String) -> bool:
	var owner := root.gui_get_focus_owner()
	if owner is Button:
		return (owner as Button).text.begins_with(word)
	return false


func _pad_activity() -> void:
	for value in [0.5, 0.0]:
		var motion := InputEventJoypadMotion.new()
		motion.axis = JOY_AXIS_TRIGGER_LEFT
		motion.axis_value = value
		Input.parse_input_event(motion)
		await _frames(2)


func _pad(button: int) -> void:
	var down := InputEventJoypadButton.new()
	down.button_index = button
	down.pressed = true
	Input.parse_input_event(down)
	await _frames(2)
	var up := InputEventJoypadButton.new()
	up.button_index = button
	up.pressed = false
	Input.parse_input_event(up)
	await _frames(2)
