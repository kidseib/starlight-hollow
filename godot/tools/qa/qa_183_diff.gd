extends SceneTree

## Piece 183: how different are two stills? Used to compare the first controllable
## frame from a run with the sprite warm against a run with it switched off
## (STARLIGHT_QA_NO_SPRITE_WARM=1). Identical pixels mean the warm leaves no trace.

func _initialize() -> void:
	var paths: Array = []
	for arg in OS.get_cmdline_user_args():
		paths.append(arg)
	# The suite runner only forwards one user argument, so the two stills can also
	# arrive as environment variables.
	var env_a := OS.get_environment("STARLIGHT_QA_DIFF_A")
	var env_b := OS.get_environment("STARLIGHT_QA_DIFF_B")
	if paths.size() < 2 and not env_a.is_empty() and not env_b.is_empty():
		paths = [env_a, env_b]
	if paths.size() < 2:
		print("DIFF183 need two paths")
		quit(1)
		return
	var a := Image.load_from_file(str(paths[0]))
	var b := Image.load_from_file(str(paths[1]))
	if a == null or b == null:
		print("DIFF183 load failed")
		quit(1)
		return
	if a.get_size() != b.get_size():
		print("DIFF183 size a=%s b=%s" % [str(a.get_size()), str(b.get_size())])
		quit(1)
		return
	var differing := 0
	var total := 0.0
	var worst := 0.0
	for y in a.get_height():
		for x in a.get_width():
			var ca := a.get_pixel(x, y)
			var cb := b.get_pixel(x, y)
			var d := (absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b)) / 3.0
			total += d
			if d > 0.0:
				differing += 1
			worst = maxf(worst, d)
	var pixels := a.get_width() * a.get_height()
	print("DIFF183 pixels=%d differing=%d share=%.4f%% mean=%.6f worst=%.4f" % [
		pixels, differing, 100.0 * float(differing) / float(pixels), total / float(pixels), worst,
	])
	quit(0)
