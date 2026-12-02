extends SceneTree

const MEADOW := preload("res://world/meadow.tscn")

var errors := 0
var game: Node3D
var hud: Control
var base := "user://parent-gate-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = MEADOW.instantiate()
	game.save_base = base
	root.add_child(game)
	hud = game.get_node("Screen/HUD")
	await _frames(4)

	hud._open_gate()
	await _capture("parent-gate")
	_check(hud.gate.visible and hud.modal_open(), "Grown-ups opens the math gate")
	_check(hud.gate_expression.text.contains("?"), "Gate shows a multi-step expression")
	var expected: int = hud.gate_answer
	hud.gate_entry.text = str(expected + 1)
	hud._check_gate()
	_check(hud.gate.visible and not hud.parent_unlocked, "A wrong answer keeps the gate closed")
	_check(not hud.gate_error.text.is_empty(), "A wrong answer gives a gentle retry")

	hud._gate_key("1")
	_check(hud.gate_entry.text == "1", "Touch keypad enters digits")
	hud._gate_key("⌫")
	_check(hud.gate_entry.text.is_empty(), "Touch keypad backspace works")
	hud.gate_entry.text = str(expected)
	hud._check_gate()
	_check(hud.parent_unlocked and hud.options.visible and not hud.gate.visible, "Correct answer opens grown-up tools")
	_check(not hud.report.text.is_empty(), "Learning report is populated")

	hud._close_modal(hud.options)
	hud._grownups_pressed()
	_check(hud.options.visible and not hud.gate.visible, "The gate stays open for this menu session")
	hud._close_modal(hud.options)

	hud._show_comfort()
	_check(hud.comfort.visible and hud.modal_open(), "Comfort settings open without the gate")
	hud._close_modal(hud.comfort)

	hud.hide_menu()
	_check(not hud.parent_unlocked, "Returning to play relocks the parent gate")

	game._enter()
	await _frames(4)
	var honey: Honey = game.island.honey
	_check(honey != null and honey.target == game.explorer, "Honey follows the explorer")
	if honey:
		honey.pet_target.zapped.emit()
		honey._process(0.016)
		_check(honey.heart.visible, "Petting Honey shows a heart")
	hud.toggle_codex()
	await _capture("codex-islands")
	_check(hud.codex.visible and hud.modal_open(), "Codex opens from gameplay")
	_check(not game.explorer.active, "Codex pauses movement")
	var first_page: String = hud.codex_title.text
	hud._turn_codex(1)
	await _capture("codex-treasures")
	_check(hud.codex_title.text != first_page, "Codex pages navigate")
	hud._turn_codex(1)
	_check(hud.codex_page == 2, "Codex reaches the how-to-play page")
	hud._turn_codex(1)
	_check(hud.codex_page == 2, "Codex page stops at the end")
	hud._close_codex()
	_check(not hud.codex.visible and game.explorer.active, "Closing the codex returns to play")

	game.voice.stop()
	game.sound.stop()
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	game.queue_free()
	await process_frame
	print("Parent gate smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _capture(name: String) -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		return
	var directory := args[0]
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(directory.path_join(name + ".png"))


func _check(condition: bool, description: String) -> void:
	if not condition:
		errors += 1
		push_error(description)
	else:
		print("PASS: ", description)
