extends SceneTree

## 259: what the window and the frame clock look like before the entry sweep and
## after it. The sweep turns vsync off and uncaps the frame rate to warm behind
## the veil; this prints whether the restore puts them back.
##
##   STARLIGHT_QA_GRABBER= Godot --path godot --audio-driver Dummy \
##       --script res://tools/qa/qa_259_window.gd

const GAME := preload("res://world/meadow.tscn")

var game


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	print("WINDOW259 boot window=%s mode=%d vsync=%d max_fps=%d screen=%s usable=%s" % [
		str(DisplayServer.window_get_size()), DisplayServer.window_get_mode(),
		DisplayServer.window_get_vsync_mode(), Engine.max_fps,
		str(DisplayServer.screen_get_size()), str(DisplayServer.screen_get_usable_rect().size)])
	game = GAME.instantiate()
	game.save_base = "user://window259-%d" % Time.get_ticks_usec()
	root.add_child(game)
	await _frames(5)
	print("WINDOW259 ready window=%s vsync=%d max_fps=%d" % [
		str(DisplayServer.window_get_size()), DisplayServer.window_get_vsync_mode(), Engine.max_fps])
	game._begin_play()
	for i in 3600:
		await physics_frame
		if game.warmup_done:
			break
	print("WINDOW259 after_veil warmup_ms=%d window=%s vsync=%d max_fps=%d" % [
		game.warmup_ms, str(DisplayServer.window_get_size()),
		DisplayServer.window_get_vsync_mode(), Engine.max_fps])
	# Two seconds of real play, so the frame rate that follows the sweep is known.
	var t0 := Time.get_ticks_usec()
	var f0 := Engine.get_frames_drawn()
	for i in 120:
		await process_frame
	var seconds := (Time.get_ticks_usec() - t0) / 1000000.0
	print("WINDOW259 play_2s frames=%d fps=%.1f vsync=%d max_fps=%d" % [
		Engine.get_frames_drawn() - f0, (Engine.get_frames_drawn() - f0) / maxf(seconds, 0.001),
		DisplayServer.window_get_vsync_mode(), Engine.max_fps])
	game.queue_free()
	await process_frame
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
