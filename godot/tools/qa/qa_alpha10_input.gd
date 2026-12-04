# Alpha 10.1 input-shape checks.
#
# These drive SIMULATED input events through Input.parse_input_event. They prove
# the prompt legend and modal focus react to both device families; they are not
# a physical controller test and cannot prove deadzone feel or stick drift.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1280x720 \
#     --script res://tools/qa/qa_alpha10_input.gd -- build/qa/input
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _press_play()
	await _frames(14)
	await _skip_cinematic()
	await _frames(10)
	var hud = game.hud

	# A key press must put the legend back into keyboard words even with a pad
	# plugged in, which is the normal state on a handheld.
	var key := InputEventKey.new()
	key.physical_keycode = KEY_W
	key.pressed = true
	Input.parse_input_event(key)
	await _frames(3)
	var keyboard_hint: String = hud.control_hint()
	_check("Click" in keyboard_hint, "keyboard legend after key input: " + keyboard_hint)

	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_A
	pad.pressed = true
	Input.parse_input_event(pad)
	await _frames(3)
	var pad_hint: String = hud.control_hint()
	_check("A  Hop" in pad_hint, "controller legend after pad input: " + pad_hint)
	_check(pad_hint != keyboard_hint, "the two legends differ")

	var released := InputEventJoypadButton.new()
	released.button_index = JOY_BUTTON_A
	released.pressed = false
	Input.parse_input_event(released)
	var mouse := InputEventMouseMotion.new()
	Input.parse_input_event(mouse)
	await _frames(3)
	_check("Click" in hud.control_hint(), "keyboard legend returns after mouse input")

	# Every modal must hand focus to a control the dpad can reach, or a child
	# holding only a controller cannot use it at all.
	hud._show_comfort()
	await _frames(3)
	var comfort_focus: Control = root.gui_get_focus_owner()
	_check(comfort_focus != null, "comfort modal takes focus: " + str(comfort_focus))
	hud._close_modal(hud.comfort)
	await _frames(2)

	hud.show_menu(true)
	await _frames(3)
	var menu_focus: Control = root.gui_get_focus_owner()
	_check(menu_focus != null, "pause card takes focus on open")
	hud.hide_menu()
