extends SceneTree

## 262: does a long frame reach the `_process` delta the route measures?
##
## The route's frame column is the `delta` Godot passes to `_process`, and on the
## stall frames it reads about 145 ms for a frame that takes 0.8-1.3 s on the
## wall clock. This probe plants a known 700 ms block in one frame and prints the
## delta of the next few frames, so the size of the gap is measured rather than
## described.
##
##   Godot --headless --path godot --script res://tools/qa/qa_262_delta.gd

var frames := 0
var slept := false
var woke_frame := -1


func _initialize() -> void:
	print("DELTA262 setting=%s" % str(ProjectSettings.get_setting("application/run/delta_smoothing", "absent")))
	call_deferred("_run")


func _process(delta: float) -> bool:
	frames += 1
	if frames > 8 and not slept:
		slept = true
		var before := Time.get_ticks_usec()
		OS.delay_msec(700)
		woke_frame = frames
		print("DELTA262 blocked_ms=%.1f on_frame=%d" % [(Time.get_ticks_usec() - before) / 1000.0, frames])
	if frames > 8:
		print("DELTA262 frame=%d delta_ms=%.1f" % [frames, delta * 1000.0])
	return false


func _run() -> void:
	for i in 40:
		await process_frame
	quit(0)
