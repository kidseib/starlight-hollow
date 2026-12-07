extends SceneTree

## Caption text must grow without leaving the screen. The largest size is the
## important case: 33 px words on a 136 px card at 1280x720 (and the headless
## 1152x648 viewport) must stay inside the viewport, wrap, and survive reload.

const GAME := preload("res://world/meadow.tscn")
const LONG := "The Wishing Lights are waking one by one, and every little lantern has a story to tell before the moon comes home."

var errors := 0
var base := "user://caption-layout-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	StoragePaths.configure_test_root(base, "normal")
	call_deferred("_run")


func _run() -> void:
	var game = GAME.instantiate()
	root.add_child(game)
	await _frames(6)
	game._begin_play()
	await _frames(12)
	var hud = game.hud
	hud.set_caption_size(3)
	hud.say(LONG, 8.0)
	await process_frame
	hud._process(0.016)
	await process_frame
	_check(hud.caption_card.visible, "A caption is visible while the explorer is active")
	_check(hud.caption.get_theme_font_size("font_size") >= 33, "Largest captions use at least 33 px text")
	_check(hud.caption.autowrap_mode != TextServer.AUTOWRAP_OFF, "Large captions wrap instead of running off screen")
	var view: Vector2 = hud.size
	if view.length() < 100.0:
		view = hud.get_viewport_rect().size
	var card: Control = hud.caption_card
	var end: Vector2 = card.position + card.size
	_check(card.position.x >= 0.0 and card.position.y >= 0.0, "The caption card starts inside the viewport")
	_check(end.x <= view.x + 1.0 and end.y <= view.y + 1.0, "The largest caption card ends inside the viewport (%.0fx%.0f at %.0fx%.0f)" % [end.x, end.y, view.x, view.y])
	_check(card.size.x >= 500.0, "The largest caption keeps a readable line length (%.0f px)" % card.size.x)
	_check(card.size.y >= 120.0, "The largest caption has room for several lines (%.0f px)" % card.size.y)
	_check(hud.caption.get_line_count() >= 2, "The long caption uses more than one line")
	var font: Font = hud.caption.get_theme_font("font")
	var line_height: float = font.get_height(hud.caption.get_theme_font_size("font_size"))
	_check(line_height * hud.caption.get_line_count() <= hud.caption.size.y + 2.0, "Every wrapped line fits inside the caption label")
	# The shipped desktop baseline is 1280x720. Layout against that exact size,
	# not only the headless default, so the tallest card is proven to fit.
	hud.size = Vector2(1280, 720)
	hud._process(0.016)
	var desktop_end: Vector2 = card.position + card.size
	_check(desktop_end.x <= 1280.0 and desktop_end.y <= 720.0, "The largest caption fits 1280x720 (ends at %.0f,%.0f)" % [desktop_end.x, desktop_end.y])

	hud.large_ui = true
	hud._process(0.016)
	_check(hud.caption.get_theme_font_size("font_size") >= 33, "Large controls do not shrink the caption text")

	hud.set_caption_size(1)
	hud._cycle_caption_size()
	_check(hud.caption_size == 2, "The caption-size button cycles Normal to Large")
	hud._cycle_caption_size()
	_check(hud.caption_size == 3, "The caption-size button cycles Large to Largest")

	# Reload from the profile after changing the live size; the saved Largest
	# value must win.
	hud.set_caption_size(3)
	hud.set_caption_size(1, false)
	hud.bind_settings(game.explorer, game.progress, game.voice)
	_check(hud.caption_size == 3, "The saved Largest caption size survives a settings reload")

	StoragePaths.clear_test_root()
	game.queue_free()
	await process_frame
	print("Caption layout smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error(message)
