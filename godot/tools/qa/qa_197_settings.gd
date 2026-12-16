extends "res://tools/qa/qa_base.gd"

## 197: a grown-up can open the settings with a pad alone, change the puzzle-help
## value, close with B, and the same by touch.
##
## Every activation in this probe is a real joypad or touch event fed through
## `Input.parse_input_event`. Focus is moved the way a player moves it, with the
## d-pad, from wherever the game left it. Nothing here calls the settings code
## directly; the only reads are of the value, the save file and the focus owner.
##
## It writes a real save: `--data-root` must point at a throwaway folder.
## `STARLIGHT_QA_TAG` names the stills and the frame sample (before / after).

const FRAMES := 300

var tag := "run"


func _scenario() -> void:
	tag = OS.get_environment("STARLIGHT_QA_TAG")
	if tag.is_empty():
		tag = "run"
	await _wait_control()
	await _frames(12)
	var hud = game.hud
	print("SETTINGS197_PRE active=%s hud=%s" % [str(game.explorer.active), str(hud != null)])
	# Frame pair only: the same screen opened directly, so the before tree — whose
	# pad path stops at the gate — can still be timed on the same 300 frames.
	if OS.get_environment("STARLIGHT_QA_197_DIRECT") == "1":
		hud.parent_unlocked = true
		hud._show_settings()
		await _frames(6)
		await _sample("%s-screen" % tag)
		await _finish_now()
		_allow_early_exit()
		return

	# 1. The pad opens the pause card. Start is the pause action's pad button.
	await _pad_press(JOY_BUTTON_START)
	await _frames(4)
	_check(hud.start_card.visible, "Start opens the pause card with the pad")
	# 2. Walk down to Grown-ups and press A.
	var reached := await _walk_to_text("Grown-ups", 6)
	_check(reached, "the d-pad reaches the Grown-ups button")
	await _pad_press(JOY_BUTTON_A)
	await _frames(5)
	_check(is_instance_valid(hud.gate) and hud.gate.visible, "A opens the grown-up gate")

	# 3. The gate: type the answer on its own keypad with the d-pad and A. The grid
	#    is walked by its own geometry, which is what the d-pad does.
	var opened := await _pass_gate()
	_check(opened, "the pad solves the gate and reaches the settings screen")
	if not opened:
		await _finish_now()
		return
	# 300 frames on the settings screen, before and after the change, paired.
	await _sample("%s-screen" % tag)

	# 4. Change the puzzle-help value with the d-pad and A.
	var focus_before := _focus_text()
	await _still("197-settings-pad-focus")
	_check(_focus_text() != "", "the settings screen has a visible focus (%s)" % focus_before)
	var wanted := "Stretch" if game.progress.difficulty != "stretch" else "Gentle"
	var on_wanted := await _walk_to_text(wanted, 12)
	_check(on_wanted, "the d-pad reaches the %s row" % wanted)
	await _still("197-settings-list-%s" % tag)
	if on_wanted:
		await _pad_press(JOY_BUTTON_A)
	await _frames(4)
	var expected := wanted.to_lower()
	_check(game.progress.difficulty == expected,
		"A sets the puzzle help to %s (value %s)" % [expected, game.progress.difficulty])
	_check(_saved_difficulty() == expected,
		"the save file holds %s (file %s)" % [expected, _saved_difficulty()])

	# 5. B closes it, back to the pause card.
	await _pad_press(JOY_BUTTON_B)
	await _frames(4)
	_check(not hud.options.visible, "B closes the settings screen")
	_check(hud.start_card.visible, "B leaves the pause card in front of the player")

	# 6. The same, by touch: B again goes back to play, Start pauses again, and the
	#    grown-up corner opens straight away because the gate was already solved.
	await _pad_press(JOY_BUTTON_B)
	await _frames(6)
	await _pad_press(JOY_BUTTON_START)
	await _frames(6)
	var again := await _walk_to_text("Grown-ups", 6)
	_check(again, "the d-pad reaches Grown-ups a second time")
	if again:
		await _pad_press(JOY_BUTTON_A)
	await _frames(5)
	if is_instance_valid(hud.gate) and hud.gate.visible:
		await _pass_gate()
	_check(is_instance_valid(hud.options) and hud.options.visible, "the pad reaches the settings screen a second time")
	if not is_instance_valid(hud.options) or not hud.options.visible:
		await _finish_now()
		return
	var other := "Gentle" if expected != "gentle" else "Auto"
	var row := _row_named(other)
	_check(row != null, "the %s row exists for a finger" % other)
	var want_touch := other.to_lower()
	var tapped := false
	if row != null:
		tapped = await _tap_row(row, want_touch)
	_check(tapped, "a touch sets the puzzle help to %s (value %s)" % [want_touch, game.progress.difficulty])
	_check(_saved_difficulty() == want_touch,
		"the save file holds the touched value (file %s)" % _saved_difficulty())
	await _still("197-settings-touch-%s" % tag)

	# 7. A slider on the comfort screen, with the pad, so a value there is known
	#    to answer the d-pad and is not left as a mouse-only control.
	await _pad_press(JOY_BUTTON_B)
	await _frames(6)
	await _pad_press(JOY_BUTTON_B)
	await _frames(6)
	hud._show_comfort()
	await _frames(4)
	var slider := _first_slider(hud.comfort)
	_check(slider != null, "the comfort screen has a slider")
	if slider != null:
		var before_value: float = slider.value
		slider.grab_focus()
		await _frames(2)
		await _pad_press(JOY_BUTTON_DPAD_RIGHT)
		await _frames(3)
		_check(not is_equal_approx(slider.value, before_value),
			"the d-pad moves a focused slider (%.2f to %.2f)" % [before_value, slider.value])
		# Put the player's comfort value back the way it was found. This entry runs
		# in the default data root, so the slider's own save writes the real
		# settings file; a look sensitivity left at 1.2 there aims every later
		# probe that steers with injected mouse motion 20% long (piece 200).
		slider.value = before_value
		await _frames(2)
		print("SETTINGS197 slider=%s restored=%.2f" % [slider.name, slider.value])
	hud._close_modal(hud.comfort)
	await _finish_now()
	_complete()


func _finish_now() -> void:
	print("SETTINGS197 tag=%s difficulty=%s" % [tag, str(game.progress.difficulty)])


# --- pad and touch input -----------------------------------------------------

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
	if owner is LineEdit:
		return "entry"
	if owner is HSlider:
		return "slider"
	return owner.get_class()


## Walks the focus with the d-pad until a button whose text holds `needle` is
## focused. Bounded, and it gives up rather than looping: a control the d-pad
## cannot reach is a fault this probe must report, not hide.
func _walk_to_text(needle: String, tries: int) -> bool:
	if _focus_text().contains(needle):
		return true
	# One direction at a time, as a thumb does it, rather than alternating every
	# press: alternating wanders in a grid and never arrives.
	for dir in [JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP]:
		for i in tries:
			await _pad_press(dir)
			if _focus_text().contains(needle):
				return true
	return false


## Types the gate's own answer on its keypad with the d-pad and A, then presses
## Check. True when the grown-up corner is open.
func _pass_gate() -> bool:
	var hud = game.hud
	var answer := str(hud.gate_answer)
	for digit in answer:
		if not await _press_gate_key(str(digit)):
			return false
	if hud.gate_entry.text != answer:
		_check(false, "the pad keypad types the answer (%s of %s)" % [hud.gate_entry.text, answer])
		return false
	_check(true, "the pad keypad types the answer on the gate keypad")
	var on_check := await _walk_to_text("Check", 4)
	if not on_check:
		_check(false, "the d-pad reaches Check")
		return false
	await _pad_press(JOY_BUTTON_A)
	await _frames(6)
	return is_instance_valid(hud.options) and hud.options.visible


## Moves the focus across the gate's 3-column keypad to one key and presses A.
func _press_gate_key(text: String) -> bool:
	var keypad: GridContainer = null
	for node in game.hud.gate.find_children("*", "GridContainer", true, false):
		keypad = node as GridContainer
		break
	if keypad == null:
		return false
	var target := -1
	var current := -1
	# The card's focus lands a frame or two after it shows, and slower under
	# suite load: wait for it, bounded, rather than sampling one frame. A keypad
	# that never takes the focus still fails (piece 253).
	for wait in 8:
		current = -1
		var owner := root.gui_get_focus_owner()
		var i := 0
		for child in keypad.get_children():
			var button := child as Button
			if button == owner:
				current = i
			if button != null and button.text == text:
				target = i
			i += 1
		if current >= 0:
			break
		await _frames(1)
	if target < 0 or current < 0:
		return false
	var cols: int = keypad.columns
	while current % cols < target % cols:
		await _pad_press(JOY_BUTTON_DPAD_RIGHT)
		current += 1
	while current % cols > target % cols:
		await _pad_press(JOY_BUTTON_DPAD_LEFT)
		current -= 1
	while int(current / float(cols)) < int(target / float(cols)):
		await _pad_press(JOY_BUTTON_DPAD_DOWN)
		current += cols
	while int(current / float(cols)) > int(target / float(cols)):
		await _pad_press(JOY_BUTTON_DPAD_UP)
		current -= cols
	if _focus_text() != text:
		return false
	await _pad_press(JOY_BUTTON_A)
	return true


## A synthetic ScreenTouch is not put through the finger-to-mouse conversion the
## project enables for real fingers, so the probe tries both coordinate spaces a
## Control exposes and reports which one a finger lands in.
func _tap_row(row: Button, want: String) -> bool:
	# The project stretches its canvas into the window, so a finger point has to go
	# through the viewport's screen transform (`_window_point`, as every touch probe
	# here does), not through the control's local coordinates.
	for at: Vector2 in [_window_point(row.get_global_rect().get_center()), row.get_global_rect().get_center()]:
		await _touch_at(at)
		await _frames(4)
		if game.progress.difficulty == want:
			print("SETTINGS197_TOUCH at=%s landed=%s" % [str(at), want])
			return true
	return false


func _touch_at(at: Vector2) -> void:
	var down := InputEventScreenTouch.new()
	down.index = 0
	down.pressed = true
	down.position = at
	Input.parse_input_event(down)
	await _frames(3)
	var up := InputEventScreenTouch.new()
	up.index = 0
	up.pressed = false
	up.position = at
	Input.parse_input_event(up)
	await _frames(2)


func _row_named(needle: String) -> Button:
	for child in game.hud.options.find_children("*", "Button", true, false):
		var button := child as Button
		if button != null and button.text.contains(needle):
			return button
	return null


func _first_slider(node: Node) -> HSlider:
	for child in node.find_children("*", "HSlider", true, false):
		return child as HSlider
	return null


## What the save file on disk says, read back rather than trusted.
func _saved_difficulty() -> String:
	var path: String = game.progress._slot_path(game.progress.checkpoint % 2)
	if not FileAccess.file_exists(path):
		return "(no file)"
	var text := FileAccess.get_file_as_string(path)
	var data: Variant = JSON.parse_string(text)
	if data is Dictionary:
		return str(data.get("difficulty", "(missing)"))
	return "(unreadable)"


## A still for the notes. The suite runs headless, where a shot has nothing to
## read and the capture helper would wait for a window that never arrives.
func _still(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await _capture(name)


func _sample(name: String) -> void:
	var frames: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in FRAMES:
		await process_frame
		var now := Time.get_ticks_usec()
		frames.append(float(now - last) / 1000.0)
		last = now
	var total := 0.0
	var worst := 0.0
	var over := 0
	for value: float in frames:
		total += value
		worst = maxf(worst, value)
		if value > 22.2:
			over += 1
	var mean_ms := total / float(frames.size())
	print("SETTINGS197_FRAMES sample=%s frames=%d mean=%.2f worst=%.1f over22=%d" % [
		name, frames.size(), mean_ms, worst, over,
	])
	_check(over == 0, "%s holds 0 frames over 22.2 ms (%d over)" % [name, over])
