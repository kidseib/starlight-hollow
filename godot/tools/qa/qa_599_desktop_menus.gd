# Piece 599 guard (item 15, the extra menu views and edge chip on desktop):
#   The 578 walk on a keyboard-and-mouse desktop saw the Codex "how to play"
#   view list pad and touch controls, the Comfort menu show its view row as a
#   bare "View:", and an unlabelled circular arrow chip at the screen edge.
#   This guard boots that desktop path and checks:
#     - the edge arrow that stays on desktop is titled "Guide", inside the
#       view, clear of the reticle;
#     - the Codex how-to view is titled for the active input and lists only
#       that input's controls: keyboard and mouse, then controller after pad
#       input, then touch after a touch tap, then keyboard and mouse again;
#     - the Comfort view row reads "Camera: Third/Fourth..." plainly and the
#       Change keyboard keys row is still there for a keyboard player.
#   STARLIGHT_QA_TAG names the stills (before / after).
#   qa.ps1 -Out build/qa/599/menus -Scenario tools/qa/qa_599_desktop_menus.gd
extends "res://tools/qa/qa_base.gd"

var tag := "run"

const PAD_ONLY := ["lb", "start", "stick", "thumb", "drag", "big star", "round arrow", "book button"]
const TOUCH_WORDS := ["big star", "round arrow", "thumb pad", "drag"]
const KBM_WORDS := ["click", "wasd", "mouse"]


func _scenario() -> void:
	tag = OS.get_environment("STARLIGHT_QA_TAG")
	if tag.is_empty():
		tag = "run"
	await _wait_control()
	await _frames(10)
	var hud = game.hud
	_check(not hud.pad_active and not explorer.touch_mode, "the desktop path starts as keyboard and mouse (pad=%s touch=%s)" % [str(hud.pad_active), str(explorer.touch_mode)])

	# 1. The edge arrow chip that stays on the keyboard-and-mouse desktop.
	var shown := false
	for i in 90:
		if hud.guide_arrow_visible:
			shown = true
			break
		await _frames(1)
	_check(shown, "the first guide's edge arrow is up on the desktop")
	var label_rect: Rect2 = hud.get("guide_arrow_label_rect") if hud.get("guide_arrow_label_rect") != null else Rect2()
	var label_text := str(hud.get("guide_arrow_label")) if hud.get("guide_arrow_label") != null else ""
	var view := Vector2(hud.size)
	var view_rect := Rect2(Vector2.ZERO, view)
	var reticle := Rect2(view * 0.5 - Vector2(24, 24), Vector2(48, 48))
	print("MENUS599 guide visible=%s pos=%s label='%s' rect=%s view=%s" % [str(hud.guide_arrow_visible), str(hud.guide_arrow_pos.round()), label_text, str(label_rect), str(view)])
	_check(label_text == "Guide", "the edge arrow is titled Guide (label '%s')" % label_text)
	_check(hud.guide_arrow_visible and label_rect.size.x > 20.0 and label_rect.size.y > 10.0, "the Guide pill is drawn beside the edge arrow (%s)" % str(label_rect))
	_check(view_rect.encloses(label_rect) and label_rect.size.x > 20.0, "the Guide pill stays inside the view (%s)" % str(label_rect))
	_check(not reticle.intersects(label_rect), "the Guide pill is clear of the reticle (%s)" % str(label_rect))
	await _capture("599-guide-kbm-%s" % tag)

	# 2. Codex how-to view on keyboard and mouse.
	await _open_how_to(hud)
	var kbm := _content_text(hud)
	print("MENUS599 kbm title=%s rows=%s" % [hud.codex_title.text, kbm.replace("\n", " | ")])
	_check(hud.codex_title.text == "Explorer's Codex — how to play", "the Codex how-to view keeps its title (%s)" % hud.codex_title.text)
	_check("Controls for: Keyboard and mouse" in kbm, "the how-to view is titled for keyboard and mouse (%s)" % kbm.replace("\n", " | "))
	_check("click" in kbm.to_lower() and "WASD" in kbm and "mouse" in kbm.to_lower() and "Esc" in kbm, "keyboard and mouse rows stay (%s)" % kbm.replace("\n", " | "))
	var kbm_bad := _hits(kbm, PAD_ONLY)
	_check(kbm_bad.is_empty(), "no pad or touch-only rows show on keyboard and mouse (found: %s)" % str(kbm_bad))
	await _capture("599-howto-kbm-%s" % tag)
	hud._close_codex()
	await _frames(4)

	# 3. Comfort menu on the keyboard-and-mouse desktop: the view row is
	#    plainly titled; the key row stays.
	hud._show_comfort()
	await _frames(6)
	var view_text: String = hud.view_button.text if is_instance_valid(hud.view_button) else ""
	print("MENUS599 comfort view_row='%s'" % view_text)
	_check(view_text == "Camera: Third person" or view_text == "Camera: First person", "the view row is titled plainly (is '%s')" % view_text)
	var has_keys := false
	for child in hud.comfort.find_children("*", "Button", true, false):
		if (child as Button).text == "Change keyboard keys":
			has_keys = true
	_check(has_keys, "the Change keyboard keys row stays for the keyboard player")
	await _capture("599-comfort-kbm-%s" % tag)
	hud._close_modal(hud.comfort)
	hud.hide_menu()
	await _frames(4)

	# 4. Controller: pad input switches the rows to the pad's own words.
	await _pad_activity()
	await _frames(4)
	_check(hud.pad_active, "pad input makes the pad the active input")
	print("MENUS599 pad before device=%s page=%d open=%s" % [hud.active_device(), hud.codex_page, str(hud.codex_open())])
	await _open_how_to(hud)
	print("MENUS599 pad after device=%s page=%d" % [hud.active_device(), hud.codex_page])
	var pad := _content_text(hud)
	print("MENUS599 pad rows=%s" % pad.replace("\n", " | "))
	_check("Controls for: Controller" in pad, "the how-to view is titled for the controller (%s)" % pad.replace("\n", " | "))
	_check("LB" in pad and "Start" in pad and "left stick" in pad and "right stick" in pad, "the pad player sees the pad controls (%s)" % pad.replace("\n", " | "))
	var pad_bad := _hits(pad, TOUCH_WORDS + KBM_WORDS)
	_check(pad_bad.is_empty(), "the controller view has no touch or keyboard-and-mouse words (found: %s)" % str(pad_bad))
	await _capture("599-howto-pad-%s" % tag)
	hud._close_codex()
	await _frames(4)

	# 5. Touch: one real tap switches the rows to touch words.
	await _touch_tap(Vector2(1140, 340))
	await _frames(4)
	_check(explorer.touch_mode, "a touch tap sets touch mode on the explorer")
	await _open_how_to(hud)
	var touch := _content_text(hud)
	print("MENUS599 touch rows=%s" % touch.replace("\n", " | "))
	_check("Controls for: Touch" in touch, "the how-to view is titled for touch (%s)" % touch.replace("\n", " | "))
	_check("big star" in touch and "round arrow" in touch and "thumb pad" in touch and "drag" in touch, "the touch player sees the touch controls (%s)" % touch.replace("\n", " | "))
	var touch_bad := _hits(touch, ["lb", "start", "left stick", "right stick", "wasd", "mouse", "click"])
	_check(touch_bad.is_empty(), "the touch view has no pad or keyboard-and-mouse words (found: %s)" % str(touch_bad))
	await _capture("599-howto-touch-%s" % tag)
	hud._close_codex()
	await _frames(4)

	# 6. Back to the mouse: the rows return to keyboard and mouse.
	_mouse_move(3.0, 0.0)
	await _frames(4)
	await _open_how_to(hud)
	var back := _content_text(hud)
	_check("Controls for: Keyboard and mouse" in back, "mouse input brings back the keyboard-and-mouse rows (%s)" % back.replace("\n", " | "))
	_check(_hits(back, PAD_ONLY).is_empty(), "no pad or touch-only row returns on mouse input (found: %s)" % str(_hits(back, PAD_ONLY)))
	hud._close_codex()
	await _frames(4)

	_complete()


func _open_how_to(hud) -> void:
	if not hud.codex_open():
		hud.toggle_codex()
	await _frames(4)
	if hud.codex_page != 2:
		hud._turn_codex(1)
		await _frames(2)
		hud._turn_codex(1)
	await _frames(5)


func _content_text(hud) -> String:
	var parts: Array[String] = []
	for child in hud.codex_content.get_children():
		var label := child as Label
		if label != null and not label.text.is_empty():
			parts.append(label.text)
	return "\n".join(parts)


func _hits(text: String, words: Array) -> Array:
	var found: Array = []
	var lower := text.to_lower()
	for word: String in words:
		if lower.contains(word.to_lower()):
			found.append(word)
	return found


func _pad_activity() -> void:
	for value in [0.5, 0.0]:
		var motion := InputEventJoypadMotion.new()
		motion.axis = JOY_AXIS_TRIGGER_LEFT
		motion.axis_value = value
		Input.parse_input_event(motion)
		await _frames(2)


func _touch_tap(point: Vector2) -> void:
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
