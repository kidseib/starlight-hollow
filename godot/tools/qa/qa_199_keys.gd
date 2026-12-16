extends "res://tools/qa/qa_base.gd"

## 199: the "Change keyboard keys" screen obeys the pad.
##
## Reach the key screen with joypad input only, put a row into its "Press a key…"
## waiting state, press B: the capture must stop, the screen must stay, and the
## old binding must be untouched in InputMap and in the settings file. Then B must
## close the screen and put the focus back on the row that opened it, and B again
## must leave the comfort screen. It fails if the screen does not close.
##
## Every activation here is a real joypad event fed through
## `Input.parse_input_event`; the focus is moved with the d-pad, the way a player
## moves it. Nothing calls the close path directly.

var opener: Button
var row: Button

var old_text := ""
var old_code := 0
var old_events: Array = []
var old_file := ""


func _scenario() -> void:
	await _wait_control()
	await _frames(12)
	var hud = game.hud

	# 1. The pad opens the pause card, and the d-pad walks to Comfort settings.
	await _pad_press(JOY_BUTTON_START)
	await _frames(4)
	_check(hud.start_card.visible, "Start opens the pause card with the pad")
	var on_comfort := await _walk_to_text("Comfort settings", 8)
	_check(on_comfort, "the d-pad reaches Comfort settings")
	if not on_comfort:
		await _finish()
		return
	await _pad_press(JOY_BUTTON_A)
	await _frames(5)
	_check(is_instance_valid(hud.comfort) and hud.comfort.visible, "A opens the comfort screen")
	if not is_instance_valid(hud.comfort) or not hud.comfort.visible:
		await _finish()
		return

	# 2. The key screen, from its own button, still on the pad alone.
	for child in hud.comfort.find_children("*", "Button", true, false):
		if (child as Button).text == "Change keyboard keys":
			opener = child as Button
			break
	_check(opener != null, "the comfort screen lists Change keyboard keys")
	if opener == null:
		await _finish()
		return
	var on_keys := await _walk_to_control(opener, 16)
	_check(on_keys, "the d-pad reaches Change keyboard keys")
	if not on_keys:
		await _finish()
		return
	await _pad_press(JOY_BUTTON_A)
	await _frames(5)
	_check(is_instance_valid(hud.key_window) and hud.key_window.visible, "A opens the key screen")
	if not is_instance_valid(hud.key_window) or not hud.key_window.visible:
		await _finish()
		return

	row = hud.key_buttons.get("forward")
	_check(row != null, "the key screen lists the walk-forward row")
	if row == null:
		await _finish()
		return
	old_text = row.text
	old_code = hud.key_for_action("forward")
	old_events = _key_events("forward")
	# A player who has ever remapped a key has a settings file. Write the current
	# value into it first, so "unchanged" compares two real files rather than two
	# absences.
	hud.settings.set_value("keys", "forward", old_code)
	hud._save_settings()
	old_file = _saved_key("forward")
	_check(old_file == str(old_code), "the settings file holds the walk-forward key (%s)" % old_file)
	print("KEYS199 before code=%d text=%s file=%s events=%s" % [
		old_code, old_text, old_file, str(old_events),
	])

	# 3. A on a row waits for a key. B must cancel that, not close and not bind.
	var on_row := await _walk_to_control(row, 10)
	_check(on_row, "the d-pad reaches the walk-forward row")
	if not on_row:
		await _finish()
		return
	await _pad_press(JOY_BUTTON_A)
	await _frames(3)
	_check(hud._capture_action == "forward",
		"A puts the row in a waiting state (capture %s)" % hud._capture_action)
	_check(row.text == "Press a key…", "the row asks for a key (%s)" % row.text)
	await _pad_press(JOY_BUTTON_B)
	await _frames(3)
	_check(hud._capture_action == "",
		"B stops the waiting row (capture %s)" % ("empty" if hud._capture_action == "" else hud._capture_action))
	_check(is_instance_valid(hud.key_window) and hud.key_window.visible,
		"the cancel leaves the key screen open")
	_check(row.text == old_text, "the row shows the old key again (%s)" % row.text)
	_check(hud.key_for_action("forward") == old_code,
		"B did not become a key binding (code %d)" % hud.key_for_action("forward"))
	_check(_key_events("forward") == old_events, "the walk-forward binding is unchanged")
	_check(_saved_key("forward") == old_file,
		"the settings file is unchanged (file %s)" % _saved_key("forward"))

	# 4. The next B closes the screen and returns the focus it came from.
	await _pad_press(JOY_BUTTON_B)
	await _frames(4)
	_check(not is_instance_valid(hud.key_window) or not hud.key_window.visible,
		"B closes the key screen")
	_check(is_instance_valid(hud.comfort) and hud.comfort.visible, "the comfort screen is back")
	_check(root.gui_get_focus_owner() == opener,
		"the focus is back on Change keyboard keys (%s)" % _focus_text())

	# 5. And the corner still lets itself out.
	await _pad_press(JOY_BUTTON_B)
	await _frames(4)
	_check(not is_instance_valid(hud.comfort) or not hud.comfort.visible, "B closes the comfort screen")
	_check(hud.start_card.visible, "the pause card is in front of the player")
	await _finish()
	_complete()


func _finish() -> void:
	print("KEYS199 done key_window=%s comfort=%s" % [
		str(is_instance_valid(game.hud.key_window) and game.hud.key_window.visible),
		str(is_instance_valid(game.hud.comfort) and game.hud.comfort.visible),
	])


# --- pad input ---------------------------------------------------------------

func _pad_button(index: int, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = index
	event.pressed = pressed
	Input.parse_input_event(event)


func _pad_press(index: int) -> void:
	_pad_button(index, true)
	await _frames(2)
	_pad_button(index, false)
	await _frames(2)


func _focus_text() -> String:
	var owner := root.gui_get_focus_owner()
	if owner == null or not owner.is_visible_in_tree():
		return ""
	if owner is Button:
		return (owner as Button).text
	return owner.get_class()


## Walks the focus with the d-pad until a button whose text holds `needle` is
## focused. Bounded: a control the d-pad cannot reach is reported, not hidden.
func _walk_to_text(needle: String, tries: int) -> bool:
	if _focus_text().contains(needle):
		return true
	for dir in [JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP]:
		for i in tries:
			await _pad_press(dir)
			if _focus_text().contains(needle):
				return true
	return false


## The same walk, but it stops on one control by identity: two rows can carry the
## same text, and a probe must not claim to be on the row the player needs.
func _walk_to_control(target: Control, tries: int) -> bool:
	if root.gui_get_focus_owner() == target:
		return true
	for dir in [JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP]:
		for i in tries:
			await _pad_press(dir)
			if root.gui_get_focus_owner() == target:
				return true
	return false


# --- evidence ----------------------------------------------------------------

## The keyboard keys the action is bound to, in order.
func _key_events(action: String) -> Array:
	var codes: Array = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var key := event as InputEventKey
			codes.append(key.physical_keycode if key.physical_keycode != 0 else key.keycode)
	return codes


## What the settings file on disk says, read back rather than trusted.
func _saved_key(action: String) -> String:
	var path: String = StoragePaths.settings_path(game.hud.save.profile)
	if not FileAccess.file_exists(path):
		return "(no file)"
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return "(unreadable)"
	return str(config.get_value("keys", action, "(missing)"))
