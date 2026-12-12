extends "res://tools/qa/qa_base.gd"

## 201: stills of the two grown-up screens that are new since build 11.49, for the
## build folder. It opens the grown-up corner and the key screen through the
## game's own code, photographs them, and checks what the notes will claim about
## each picture. It chooses no puzzle-help value, so no save is written.
##
##   Godot ... --resolution 1920x1050 --script res://tools/qa/qa_201_stills.gd -- <out-dir>

var hud: Node


func _scenario() -> void:
	await _wait_control()
	await _frames(12)
	hud = game.hud
	_check(is_instance_valid(hud), "the HUD is up for the stills")
	if not is_instance_valid(hud):
		return

	# 1. The grown-up corner. The gate is already answered for this probe, so the
	# four rows are photographed straight away; the focus is put on one row by the
	# code the d-pad uses (`grab_focus`), which is what draws the outline.
	hud.parent_unlocked = true
	hud._show_settings()
	await _frames(10)
	_check(is_instance_valid(hud.options) and hud.options.visible, "the grown-up corner opens for the still")
	var rows := _difficulty_rows()
	var texts: Array[String] = []
	for row: Button in rows:
		texts.append(row.text.strip_edges())
	print("STILLS201 rows=%d %s" % [rows.size(), str(texts)])
	_check(rows.size() == 4, "the corner lists four puzzle-help rows (%d)" % rows.size())
	var stretch := _row("Stretch")
	_check(stretch != null, "the corner carries the Stretch row")
	if stretch != null:
		stretch.grab_focus()
		await _frames(8)
	_check(_focus_text() == "Stretch", "the focus outline sits on a puzzle-help row (%s)" % _focus_text())
	await _capture("201-01-difficulty-rows")
	# B leaves it, the way a player leaves it.
	await _pad_press(JOY_BUTTON_B)
	await _frames(5)
	_check(not hud.options.visible, "B closes the grown-up corner")

	# 2. The key screen, with one row waiting for a key so the B line is on screen
	# with it.
	hud._show_comfort()
	await _frames(5)
	hud._show_keys()
	await _frames(8)
	_check(is_instance_valid(hud.key_window) and hud.key_window.visible, "the key screen opens for the still")
	var forward: Button = hud.key_buttons.get("forward")
	_check(forward != null, "the key screen lists the walk-forward row")
	if forward != null:
		hud._begin_key_capture("forward", forward)
		await _frames(8)
	_check(hud._capture_action == "forward", "a row waits for a new key (%s)" % hud._capture_action)
	_check(_hint_mentions_b(), "the key screen tells the player B cancels and goes back")
	await _capture("201-02-key-screen-waiting")
	await _pad_press(JOY_BUTTON_B)
	await _frames(4)
	_check(hud._capture_action == "", "B stops the waiting row")
	await _pad_press(JOY_BUTTON_B)
	await _frames(5)
	_check(not is_instance_valid(hud.key_window) or not hud.key_window.visible, "the next B closes the key screen")
	await _pad_press(JOY_BUTTON_B)
	await _frames(5)
	_check(not is_instance_valid(hud.comfort) or not hud.comfort.visible, "and B leaves the comfort screen")


func _difficulty_rows() -> Array:
	var found: Array = []
	for mode: String in hud.DIFFICULTY_MODES:
		var row: Button = hud.difficulty_buttons.get(mode)
		if is_instance_valid(row):
			found.append(row)
	return found


func _row(needle: String) -> Button:
	for row: Button in _difficulty_rows():
		if row.text.contains(needle):
			return row
	return null


## The B line is text on the screen, not a fact about the code: it is read from
## the key screen's own label, so the still and this check cannot disagree.
func _hint_mentions_b() -> bool:
	if not is_instance_valid(hud.key_window):
		return false
	for child in hud.key_window.find_children("*", "Label", true, false):
		var label := child as Label
		if label != null and label.text.contains("B") and label.text.contains("back"):
			return true
	return false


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
		return (owner as Button).text.strip_edges()
	return owner.get_class()
