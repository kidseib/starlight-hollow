extends SceneTree

## 262: force the clamped start-window path and read the boot line it prints.
##
## The desktop on this machine accepts every size request, so the clamp branch
## in `VideoQuality.start_window()` was never measured in 259 or 261. This probe
## plants a maximum window size smaller than the display's usable rect: the
## request for the usable rect is then clamped to that maximum, which is the same
## `got != want` a window manager produces, and the boot line must report
## `clamped=<the size the desktop gave back>` with `got=` the restored old window.
##
##   STARLIGHT_QA_GRABBER= Godot --path godot --audio-driver Dummy \
##       --script res://tools/qa/qa_262_clamp.gd

const GAME := preload("res://world/meadow.tscn")

var game


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	print("CLAMP262 boot window=%s max=%s screen=%s usable=%s" % [
		str(DisplayServer.window_get_size()), str(DisplayServer.window_get_max_size()),
		str(DisplayServer.screen_get_size()), str(DisplayServer.screen_get_usable_rect().size)])
	# Smaller than the usable rect (1920x1044) and larger than the project's own
	# 1280x720 start, so the clamp lands and the restore has room to succeed.
	DisplayServer.window_set_max_size(Vector2i(1500, 850))
	print("CLAMP262 planted max=%s window=%s" % [
		str(DisplayServer.window_get_max_size()), str(DisplayServer.window_get_size())])
	game = GAME.instantiate()
	game.save_base = "user://qa262-clamp-%d" % Time.get_ticks_usec()
	root.add_child(game)
	for i in 30:
		await process_frame
	print("CLAMP262 after_boot window=%s mode=%d" % [
		str(DisplayServer.window_get_size()), DisplayServer.window_get_mode()])
	game.queue_free()
	await process_frame
	quit(0)
