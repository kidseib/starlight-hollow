extends SceneTree

## Piece 294: draws the start picture once and saves it, so the same image can be
## the engine's own boot splash and the picture on the handover veil.
##
##   Godot.exe --path godot --resolution 1920x1080 --script res://tools/qa/qa_294_picture.gd -- <out.png>
##
## The art is the sky over the Hollow at dusk: a warm band at the horizon, the
## hills and the Star Tree in silhouette, a few stars, and one lit lantern with
## the game's name beside it. No texture, no asset, no font beyond the HUD's own
## display face. It is drawn here only to make the PNG; the game never runs this
## drawing code — it draws the PNG, which is one texture and one draw call.

var out_path := ""


class Art extends Control:
	const SKY_TOP := Color("#161a2e")
	const SKY_MID := Color("#3b3a58")
	const SKY_WARM := Color("#c98a6b")
	const HORIZON := Color("#f0bd82")
	const HILL_FAR := Color("#2b2f45")
	const HILL_NEAR := Color("#1d2132")
	const TREE := Color("#141828")
	const CREAM := Color("#fff8ea")
	const HONEY := Color("#ffd489")

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		for band in 64:
			var t := float(band) / 63.0
			var colour: Color
			if t < 0.62:
				colour = SKY_TOP.lerp(SKY_MID, t / 0.62)
			else:
				colour = SKY_MID.lerp(SKY_WARM, (t - 0.62) / 0.38)
			draw_rect(Rect2(0.0, h * t, w, h / 63.0 + 1.0), colour)
		var stars := [
			Vector2(0.08, 0.10), Vector2(0.19, 0.06), Vector2(0.31, 0.14), Vector2(0.42, 0.05),
			Vector2(0.55, 0.12), Vector2(0.64, 0.04), Vector2(0.73, 0.15), Vector2(0.86, 0.07),
			Vector2(0.94, 0.13), Vector2(0.14, 0.22), Vector2(0.27, 0.25), Vector2(0.47, 0.21),
			Vector2(0.61, 0.27), Vector2(0.79, 0.24), Vector2(0.90, 0.30), Vector2(0.04, 0.31),
			Vector2(0.36, 0.33), Vector2(0.69, 0.35),
		]
		for i in stars.size():
			var p: Vector2 = stars[i] * Vector2(w, h)
			var r := 1.6 + 1.1 * float(i % 3)
			var a := 0.30 + 0.10 * float(i % 4)
			draw_circle(p, r * 2.6, Color(1.0, 0.94, 0.82, a * 0.22))
			draw_circle(p, r, Color(1.0, 0.97, 0.90, a + 0.30))
		draw_rect(Rect2(0.0, h * 0.60, w, h * 0.10), Color(HORIZON.r, HORIZON.g, HORIZON.b, 0.10))
		draw_colored_polygon(_bank(w, h, 0.645, 0.055, 3, 1.0), HILL_FAR)
		draw_colored_polygon(_bank(w, h, 0.715, 0.030, 5, 7.0), HILL_NEAR)
		var tree_foot := Vector2(w * 0.295, h * 0.745)
		draw_rect(Rect2(tree_foot.x - w * 0.0055, tree_foot.y - h * 0.30, w * 0.011, h * 0.30), TREE)
		for blob in 5:
			var bx := tree_foot.x + (float(blob) - 2.0) * w * 0.030
			var by := tree_foot.y - h * (0.315 + 0.022 * absf(float(blob) - 2.0))
			var br := w * (0.048 - 0.006 * absf(float(blob) - 2.0))
			draw_circle(Vector2(bx, by), br, TREE)
		for spot in [[0.80, 0.020], [0.855, 0.014], [0.905, 0.017]]:
			var fx := w * float(spot[0])
			var fy := h * 0.760
			var trunk: float = w * float(spot[1]) * 0.22
			draw_rect(Rect2(fx - trunk * 0.5, fy - h * 0.115, trunk, h * 0.115), TREE)
			draw_circle(Vector2(fx, fy - h * 0.128), w * float(spot[1]), TREE)
		var lamp := Vector2(w * 0.163, h * 0.815)
		for ring in 7:
			var rr := w * (0.012 + 0.016 * float(ring))
			var alpha := 0.075 - 0.009 * float(ring)
			draw_circle(lamp, rr, Color(HONEY.r, HONEY.g, HONEY.b, maxf(alpha, 0.0)))
		draw_rect(Rect2(lamp.x - w * 0.012, lamp.y - h * 0.030, w * 0.024, h * 0.052), Color("#20263a"))
		draw_rect(Rect2(lamp.x - w * 0.0095, lamp.y - h * 0.026, w * 0.019, h * 0.044), Color("#ffe9b8"))
		draw_rect(Rect2(lamp.x - w * 0.004, lamp.y - h * 0.006, w * 0.008, h * 0.016), Color("#fff6dd"))
		draw_rect(Rect2(lamp.x - w * 0.016, lamp.y - h * 0.034, w * 0.032, h * 0.005), Color("#20263a"))
		draw_line(Vector2(w * 0.175, h * 0.845), Vector2(w * 0.52, h * 0.905), Color(0.86, 0.80, 0.66, 0.13), h * 0.030)
		var font := load("res://assets/fonts/Fredoka.ttf") as Font
		if font != null:
			var text := "Starlight Hollow"
			var font_size := 104
			var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			var at := Vector2((w - width) * 0.5, h * 0.315)
			draw_string(font, at + Vector2(0, 3), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.05, 0.06, 0.10, 0.45))
			draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, CREAM)

	func _bank(w: float, h: float, base: float, radius: float, count: int, phase: float) -> PackedVector2Array:
		var points := PackedVector2Array()
		var steps := 64
		for i in steps + 1:
			var x := w * float(i) / float(steps)
			var y := h * (base + radius * 0.42 * sin(float(i) / float(steps) * PI * float(count) + phase))
			points.append(Vector2(x, y))
		points.append(Vector2(w, h))
		points.append(Vector2(0.0, h))
		return points


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		out_path = args[0]
	run.call_deferred()


func run() -> void:
	var layer := CanvasLayer.new()
	root.add_child(layer)
	var art := Art.new()
	art.name = "StartPictureArt"
	layer.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null:
		print("PIC294 ok=false reason=no_image")
		quit(1)
		return
	if image.get_width() != 1920 or image.get_height() != 1080:
		print("PIC294 resized_from=%dx%d" % [image.get_width(), image.get_height()])
		image.resize(1920, 1080, Image.INTERPOLATE_BILINEAR)
	var sum := 0.0
	var count := 0
	for y in range(0, image.get_height(), 12):
		for x in range(0, image.get_width(), 12):
			var c := image.get_pixel(x, y)
			sum += (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b) * 100.0
			count += 1
	var mean := sum / float(maxi(count, 1))
	var err := image.save_png(out_path)
	var size := 0
	if FileAccess.file_exists(out_path):
		size = FileAccess.get_file_as_bytes(out_path).size()
	print("PIC294 ok=%s path=%s bytes=%d mean_pct=%.2f" % [str(err == OK), out_path, size, mean])
	quit(0)
