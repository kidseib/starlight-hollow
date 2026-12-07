extends SceneTree

## Player-facing keyboard remapping must work through the Comfort panel, be
## written beside the profile save, and survive a settings reload. This test
## changes Jump, captures a second key through the real HUD input path, reloads
## from disk, and resets to the project default.

const GAME := preload("res://world/meadow.tscn")

var errors := 0
var game
var base := "user://input-remap-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	StoragePaths.configure_test_root(base, "normal")
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	root.add_child(game)
	await _frames(6)
	game._begin_play()
	await _frames(12)
	var hud = game.hud
	_check(hud != null, "The HUD is available")
	var original: int = hud.key_for_action("jump")
	_check(original == KEY_SPACE, "Jump starts on Space (%s)" % OS.get_keycode_string(original))

	hud.remap_key("jump", KEY_F)
	_check(hud.key_for_action("jump") == KEY_F, "Jump remaps to F")
	var settings_path := StoragePaths.settings_path("normal")
	_check(FileAccess.file_exists(settings_path), "The remap is written to the profile settings")
	var loaded := ConfigFile.new()
	loaded.load(settings_path)
	_check(int(loaded.get_value("keys", "jump", 0)) == KEY_F, "The settings file stores the F keycode")

	# Simulate a fresh process reload: put Space back in InputMap, then let the
	# HUD load the profile again. The saved F must win.
	_clear_keys("jump")
	_add_key("jump", KEY_SPACE)
	hud.bind_settings(game.explorer, game.progress, game.voice)
	_check(hud.key_for_action("jump") == KEY_F, "A settings reload restores the saved F key")

	# Exercise the same capture path the player uses: open the key panel, begin
	# capture for Jump, and send a key event to HUD._input.
	hud._show_keys()
	await process_frame
	_check(hud.key_window.visible, "The keyboard panel opens")
	_check(hud.key_window.size.y <= hud.size.y - 40.0, "The keyboard panel fits vertically (%.0f / %.0f)" % [hud.key_window.size.y, hud.size.y])
	_check(hud.key_window.position.y >= 0.0, "The keyboard panel starts on screen")
	var button: Button = hud.key_buttons.get("jump")
	_check(button != null, "The Jump row has a key button")
	hud._begin_key_capture("jump", button)
	var event := InputEventKey.new()
	event.pressed = true
	event.physical_keycode = KEY_G
	hud._input(event)
	_check(hud.key_for_action("jump") == KEY_G, "Pressing G in the key panel remaps Jump")
	# A second bind in the same process must not capture G as the reset default.
	hud.bind_settings(game.explorer, game.progress, game.voice)
	_check(hud.key_for_action("jump") == KEY_G, "The saved G survives a second bind")

	hud.reset_keys()
	_check(hud.key_for_action("jump") == KEY_SPACE, "Reset restores the project Space default")
	var after := ConfigFile.new()
	after.load(settings_path)
	_check(int(after.get_value("keys", "jump", 0)) == KEY_SPACE, "Reset is written to the profile")

	_clear_keys("jump")
	_add_key("jump", KEY_SPACE)
	StoragePaths.clear_test_root()
	game.queue_free()
	await process_frame
	print("Input remap smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _clear_keys(action: String) -> void:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			InputMap.action_erase_event(action, event)


func _add_key(action: String, code: int) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	InputMap.action_add_event(action, event)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error(message)
