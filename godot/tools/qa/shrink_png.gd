extends SceneTree

## Downscale a capture so it can be attached to a review message.
## Usage: godot --headless --path godot --script res://tools/qa/shrink_png.gd -- <in.png> <out.png> [width]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		print("SHRINK needs <in> <out> [width]")
		quit(1)
		return
	var width := int(args[2]) if args.size() > 2 else 960
	var image := Image.load_from_file(args[0])
	if image == null or image.is_empty():
		print("SHRINK could not read ", args[0])
		quit(1)
		return
	image.resize(width, maxi(1, int(round(float(image.get_height()) * width / float(image.get_width())))), Image.INTERPOLATE_BILINEAR)
	var error := image.save_png(args[1])
	print("SHRINK %s -> %s (%dx%d, %s)" % [args[0], args[1], image.get_width(), image.get_height(), error_string(error)])
	quit(0 if error == OK else 1)
