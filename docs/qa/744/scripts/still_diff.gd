extends SceneTree
# 744 helper: numeric diff of the hoop (and perch/seat) before/after stills in
# docs/qa/744.
# Run: Godot --headless --path godot --script <this file> -- <docs/qa/744 dir>

func _init() -> void:
	var dir := "C:/Users/error/freebuff/projects/StarlightHollow/docs/qa/744"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		dir = args[0]
	for name in ["hoop", "perch", "seat"]:
		var a := Image.load_from_file(dir + "/" + name + "_before.png")
		var b := Image.load_from_file(dir + "/" + name + "_after.png")
		if a == null or b == null:
			print("STILL744 %s missing a=%s b=%s" % [name, str(a != null), str(b != null)])
			continue
		if a.get_size() != b.get_size():
			print("STILL744 %s size differs before=%s after=%s" % [name, str(a.get_size()), str(b.get_size())])
			continue
		a.convert(Image.FORMAT_RGB8)
		b.convert(Image.FORMAT_RGB8)
		var w := a.get_width()
		var h := a.get_height()
		var changed := 0
		var big := 0
		var sum := 0.0
		var maxd := 0
		for y in h:
			for x in w:
				var ca := a.get_pixel(x, y)
				var cb := b.get_pixel(x, y)
				var d := maxf(absf(ca.r - cb.r), maxf(absf(ca.g - cb.g), absf(ca.b - cb.b)))
				if d > 0.004:
					changed += 1
				if d > 0.05:
					big += 1
				sum += d
				if int(round(d * 255.0)) > maxd:
					maxd = int(round(d * 255.0))
		var total := w * h
		print("STILL744 %s %dx%d changed>1/255=%d (%.3f%%) changed>13/255=%d (%.3f%%) mean_abs=%.5f max=%d/255" % [
			name, w, h, changed, 100.0 * changed / total, big, 100.0 * big / total, sum / total, maxd])
	quit()
