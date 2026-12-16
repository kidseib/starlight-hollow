extends "res://tools/qa/qa_base.gd"

## The same arc by touch only: tap Play, tap to pass the opening, tap the pause
## button, tap Comfort settings, tap the video level, tap Back, tap resume, drag
## to look, and tap to advance a caption. Each tap is a real InputEventScreenTouch
## at the screen point of the control, through the project's mouse emulation.
##
## It proves no finger is left down and no camera jumps on a tap.

const VideoQuality = preload("res://ui/video_quality.gd")


func boot_with_play() -> bool:
	return false


func _scenario() -> void:
	await _frames(12)
	var hud = game.hud
	_check(hud.start_card.visible, "The title card is up")

	await _touch(hud.enter_button.get_global_rect().get_center())
	await _frames(6)
	_check(not hud.start_card.visible, "A tap on Play starts the game")

	for i in 24:
		if explorer.active:
			break
		await _touch(Vector2(576, 324))
		await _seconds(0.5)
	_check(explorer.active, "The child is in control after the opening")

	# The pause control is drawn by the touch HUD at this viewport point.
	await _touch(Vector2(explorer.controls().pause))
	await _frames(6)
	_check(hud.start_card.visible and "break" in hud.heading.text, "The pause button pauses")

	var comfort_button := _find_button(hud.start_card, "Comfort")
	_check(comfort_button != null, "The pause card has a Comfort settings button")
	if comfort_button != null:
		await _touch(comfort_button.get_global_rect().get_center())
		await _frames(4)
	_check(is_instance_valid(hud.comfort) and hud.comfort.visible, "A tap opens Comfort settings")

	var before: String = hud.quality
	if is_instance_valid(hud.quality_button):
		await _touch(hud.quality_button.get_global_rect().get_center())
		await _frames(4)
	_check(hud.quality != before, "A tap changes the video level (%s to %s)" % [before, hud.quality])
	_check(is_equal_approx(explorer.camera.far, float(VideoQuality.FAR[hud.quality])), "The level reached the camera (far %.0f m)" % explorer.camera.far)

	var back := _find_button(hud.comfort, "Back")
	if back != null:
		await _touch(back.get_global_rect().get_center())
		await _frames(4)
	_check(is_instance_valid(hud.comfort) and not hud.comfort.visible, "A tap on Back closes the settings")

	await _touch(hud.enter_button.get_global_rect().get_center())
	await _frames(6)
	_check(explorer.active and not hud.start_card.visible, "A tap on Keep exploring resumes play")

	# Drag in the middle of the screen: the camera turns, then the finger lifts.
	var yaw: float = explorer.rotation.y
	var from := Vector2(576, 300)
	var down := InputEventScreenTouch.new()
	down.index = 0
	down.position = _window_point(from)
	down.pressed = true
	Input.parse_input_event(down)
	await _frames(2)
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = _window_point(from + Vector2(120, 0))
	drag.relative = Vector2(120, 0) / maxf(root.get_screen_transform().get_scale().x, 0.001)
	Input.parse_input_event(drag)
	await _frames(2)
	var up := InputEventScreenTouch.new()
	up.index = 0
	up.position = drag.position
	up.pressed = false
	Input.parse_input_event(up)
	await _frames(3)
	_check(absf(explorer.rotation.y - yaw) > 0.02, "A drag turns the camera")
	_check(explorer.look_finger == -1 and explorer.move_finger == -1 and explorer.zap_finger == -1, "No touch finger is left down")

	# The view button on the touch HUD.
	var was_third: bool = explorer.third_person
	await _touch(Vector2(explorer.controls().view))
	await _frames(4)
	_check(explorer.third_person != was_third, "The view button switches the view")
	_check(explorer.body.visible == explorer.third_person, "The body follows the view")
	await _touch(Vector2(explorer.controls().view))
	await _frames(4)
	_check(explorer.third_person == was_third, "The view button switches back")

	# A tap that misses the controls advances the line that is up.
	hud.say("Test line", 4.0)
	await _frames(2)
	await _touch(Vector2(576, 250))
	_check(hud.caption_time < 0.4, "A tap advances the caption (%.2f)" % hud.caption_time)
	_complete()


func _touch(point: Vector2) -> void:
	var at := _window_point(point)
	var down := InputEventScreenTouch.new()
	down.index = 0
	down.position = at
	down.pressed = true
	Input.parse_input_event(down)
	await _frames(2)
	var up := InputEventScreenTouch.new()
	up.index = 0
	up.position = at
	up.pressed = false
	Input.parse_input_event(up)
	await _frames(2)


func _find_button(node: Node, word: String) -> Button:
	for child: Node in node.find_children("*", "Button", true, false):
		var button := child as Button
		if button != null and button.text.begins_with(word):
			return button
	return null
