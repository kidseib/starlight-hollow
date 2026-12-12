extends SceneTree

## Piece 212: read one saved still the way `qa_look_play.gd` reads it, and print
## the 32x18 grid row by row. The point is to see where a zone's luminance spread
## comes from before adding shapes to a frame, instead of guessing.
##
##   Godot --headless --path godot --script res://tools/qa/qa_212_grid.gd -- <png>

const GRID := Vector2i(32, 18)


func _initialize() -> void:
	var path := ""
	for arg in OS.get_cmdline_user_args():
		if not arg.begins_with("--"):
			path = arg
	var image := Image.load_from_file(path)
	if image == null:
		print("GRID missing=%s" % path)
		quit(1)
		return
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var total_sq := 0.0
	for y in GRID.y:
		var row := ""
		var row_total := 0.0
		for x in GRID.x:
			var c := image.get_pixel(clampi(int((float(x) + 0.5) / GRID.x * w), 0, w - 1), clampi(int((float(y) + 0.5) / GRID.y * h), 0, h - 1))
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			row += "%3d " % int(round(lum * 99.0))
			row_total += lum
			total += lum
			total_sq += lum * lum
		print("GRID row=%2d %s mean=%.3f" % [y, row, row_total / float(GRID.x)])
	var n := float(GRID.x * GRID.y)
	var mean := total / n
	var structure := sqrt(maxf(0.0, total_sq / n - mean * mean))
	print("GRID file=%s size=%dx%d mean=%.3f structure=%.3f" % [path.get_file(), w, h, mean, structure])
	quit(0)
