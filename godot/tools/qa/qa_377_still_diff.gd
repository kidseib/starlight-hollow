extends SceneTree

## Piece 377 audit helper: pixel diff of own old vs new stills (offline, headless).
## Usage: godot --headless --path godot --script res://tools/qa/qa_377_still_diff.gd -- "<base dir>"
## Writes "<stand>-diff.png" heat crops into <base>/diffs and prints changed-pixel stats.

func _init() -> void:
	var base := ""
	for a in OS.get_cmdline_user_args():
		base = a
	if base == "":
		print("AUD377_DIFF no base dir")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(base.path_join("diffs"))
	var stands := ["376-far-arrival", "376-far-approach", "376-far-mid", "376-far-far", "376-far-through", "376-far-side-pond", "376-far-side-far"]
	for s in stands:
		var a := Image.load_from_file(base.path_join("views-old").path_join(s + ".png"))
		var b := Image.load_from_file(base.path_join("views-new").path_join(s + ".png"))
		if a == null or b == null:
			print("AUD377_DIFF %s missing" % s)
			continue
		var w := mini(a.get_width(), b.get_width())
		var h := mini(a.get_height(), b.get_height())
		var n := 0
		var n8 := 0
		var x0 := w
		var x1 := -1
		var y0 := h
		var y1 := -1
		var out := Image.create(w, h, false, Image.FORMAT_RGB8)
		for y in h:
			for x in w:
				var ca := a.get_pixel(x, y)
				var cb := b.get_pixel(x, y)
				var d := maxf(absf(ca.r - cb.r), maxf(absf(ca.g - cb.g), absf(ca.b - cb.b)))
				var on := d > 0.0005
				var big := d > 0.03
				if on:
					n += 1
				if big:
					n8 += 1
				if big:
					x0 = mini(x0, x)
					x1 = maxi(x1, x)
					y0 = mini(y0, y)
					y1 = maxi(y1, y)
					out.set_pixel(x, y, Color(1.0, 0.1, 0.1))
				else:
					out.set_pixel(x, y, Color(cb.r * 0.35, cb.g * 0.35, cb.b * 0.35))
		out.save_png(base.path_join("diffs").path_join(s + "-diff.png"))
		if n8 > 0:
			print("AUD377_DIFF %s size=%dx%d changed=%d big=%d bbox=[%d..%d]x[%d..%d]" % [s, w, h, n, n8, x0, x1, y0, y1])
		else:
			print("AUD377_DIFF %s size=%dx%d changed=%d big=0" % [s, w, h, n])
	print("AUD377_DIFF_DONE")
	quit(0)
