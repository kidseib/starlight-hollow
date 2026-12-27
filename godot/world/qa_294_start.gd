extends Node

## Piece 294: what the child sees from the moment the window opens.
##
##   StarlightHollow.exe --resolution 1920x1080 --audio-driver Dummy
##       --qa-no-focus-pause --qa-start294 --qa-out=<dir> [--qa-lum] [--qa-tag=before]
##
## Every stamp is `Time.get_ticks_msec()`, which counts from engine start, so
## `first_frame_ms` is launch to the first drawn frame, `enter_ms` is launch to
## the moment Play is pressed, and `control_ms` is launch to the frame the child
## can first move.
##
## Two modes, because a luminance readback costs real frame time and must never
## be quoted as a timing:
##   no `--qa-lum`  frame-by-frame `dt_ms` only — the timing evidence.
##   `--qa-lum`     the presented frame is read back and its mean colour logged —
##                  the evidence for what was on screen, never for how long.
##
## `START294` lines print to the log; `<tag>-lum.csv` / `<tag>-dt.csv` carry the
## per-frame rows.
##
## `world/` is used, not `tools/`, because the export preset excludes tools/*.

const WATCH_MS := 9000
const WATCH_AFTER_FIRST_MS := 12000
const LUM_MS := 9000

var game: Node
var out_dir := ""
var tag := "run"
var lum := false

var first_frame_ms := -1
var enter_ms := -1
var control_ms := -1
var control_veil_ms := -1
var last_ms := -1
var last_usec := 0
var frames := 0
var dts := PackedStringArray()
var lum_rows := PackedStringArray()
var lum_frames := 0
var first_lum_ms := -1
var first_lit_ms := -1
var first_lit_mean := -1.0
var black_frames := 0
var worst_ms := 0.0
var sum_ms := 0.0
var counted := 0
var window_size := Vector2i.ZERO
var start_shot_ms := -1
var control_shot_ms := -1
var done := false


func _shot(name: String) -> void:
	if out_dir.is_empty():
		return
	var image := get_viewport().get_texture().get_image()
	if image != null:
		image.save_png(out_dir.path_join(name))


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args: Array = OS.get_cmdline_args()
	args.append_array(OS.get_cmdline_user_args())
	for arg in args:
		if arg.begins_with("--qa-out="):
			out_dir = arg.get_slice("=", 1)
		if arg.begins_with("--qa-tag="):
			tag = arg.get_slice("=", 1)
		if arg == "--qa-lum":
			lum = true
	window_size = get_window().size
	print("START294 begin tag=%s lum=%s window=%dx%d ready_ms=%d" % [tag, str(lum), window_size.x, window_size.y, Time.get_ticks_msec()])
	RenderingServer.frame_post_draw.connect(_on_post_draw)
	last_usec = Time.get_ticks_usec()


## The first drawn frame: `frame_post_draw` fires after the swap, so this stamp
## is launch to the first picture the window shows.
func _on_post_draw() -> void:
	var now := Time.get_ticks_msec()
	if first_frame_ms < 0:
		first_frame_ms = now
		print("START294 first_frame_ms=%d" % first_frame_ms)
	if not out_dir.is_empty():
		# The two frames the piece asks to see with my own eyes: the start
		# picture while the handover veil holds it, and the first playable frame.
		var veiled: bool = is_instance_valid(game) and bool(game.get("warmup_running"))
		if start_shot_ms < 0 and veiled:
			start_shot_ms = now
			_shot("start-picture.png")
			print("START294 shot=start-picture t_ms=%d" % now)
		# Four frames after control, not the first: on the frame control arrives the
		# camera still holds the warm pose, and the shot came out as ground.
		if control_ms >= 0 and control_shot_ms < 0 and now >= control_ms + 60:
			control_shot_ms = now
			_shot("control.png")
			print("START294 shot=control t_ms=%d" % now)
	if not lum or lum_frames >= 600 or now > first_frame_ms + LUM_MS:
		return
	var image := get_viewport().get_texture().get_image()
	if image == null:
		return
	image.resize(48, 27, Image.INTERPOLATE_BILINEAR)
	var sum := 0.0
	var count := 0
	for y in image.get_height():
		for x in image.get_width():
			var c := image.get_pixel(x, y)
			# The piece's own wording: mean luminance in percent, the weight a
			# colour carries after the eye's three cone responses.
			sum += (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b) * 100.0
			count += 1
	var mean := sum / float(maxi(count, 1))
	if first_lum_ms < 0:
		first_lum_ms = now
	if mean >= 5.0:
		if first_lit_ms < 0:
			first_lit_ms = now
			first_lit_mean = mean
	else:
		black_frames += 1
	lum_frames += 1
	lum_rows.append("%d,%.2f" % [now, mean])


func _process(_delta: float) -> void:
	if done:
		return
	var now := Time.get_ticks_msec()
	var usec := Time.get_ticks_usec()
	frames += 1
	if last_ms >= 0:
		var dt := float(usec - last_usec) / 1000.0
		dts.append("%d,%.3f" % [now, dt])
		worst_ms = maxf(worst_ms, dt)
		sum_ms += dt
		counted += 1
	last_ms = now
	last_usec = usec
	# Play is pressed on the fourth frame of every run, so the two sides of the
	# comparison walk the same path through the menu.
	if frames == 4 and not is_instance_valid(game):
		game = get_parent()
	if frames == 4 and is_instance_valid(game) and enter_ms < 0:
		enter_ms = now
		print("START294 enter_ms=%d" % enter_ms)
		game.call("_enter")
	if is_instance_valid(game) and control_ms < 0:
		var active: bool = is_instance_valid(game.explorer) and game.explorer.active
		if active:
			control_ms = now
			control_veil_ms = int(game.get("warmup_ms"))
			print("START294 control_ms=%d veil_ms=%d" % [control_ms, control_veil_ms])
	if frames <= 6:
		print("START294 frame=%d ms=%d" % [frames, now])
	if now > WATCH_MS and first_frame_ms >= 0 and now > first_frame_ms + WATCH_AFTER_FIRST_MS:
		_finish()
	# 626: this wall cap only bounds a boot that never draws a frame. Once a
	# frame is drawn the WATCH window above ends the run. The GL fallback's
	# first frame lands at 36-46 s, because the Compatibility renderer
	# compiles its shader programs on the first draw; the old fixed 45 s cap
	# here cut the run 2-3 s after the first frame, before the 3.8 s opening
	# beat and the veiled warm-up could hand over control (control lands
	# 5-10 s after the first frame). The numbers it reports are unchanged; it
	# now has the time to measure control_ms instead of ending at -1.
	if first_frame_ms < 0 and now > 45000:
		_finish()


func _finish() -> void:
	if done:
		return
	done = true
	var mean_ms := sum_ms / float(maxi(counted, 1))
	print("START294 summary tag=%s first_frame_ms=%d enter_ms=%d control_ms=%d veil_ms=%d frames=%d mean_dt_ms=%.2f worst_dt_ms=%.2f lum_frames=%d near_black=%d first_lum_ms=%d first_lit_ms=%d first_lit_mean=%.2f" % [
		tag, first_frame_ms, enter_ms, control_ms, control_veil_ms, frames,
		mean_ms, worst_ms, lum_frames, black_frames, first_lum_ms, first_lit_ms, first_lit_mean])
	if not out_dir.is_empty():
		DirAccess.make_dir_recursive_absolute(out_dir)
		var df := FileAccess.open(out_dir.path_join("%s-dt.csv" % tag), FileAccess.WRITE)
		if df:
			df.store_line("t_ms,dt_ms")
			for row in dts:
				df.store_line(row)
			df.close()
		if lum:
			var lf := FileAccess.open(out_dir.path_join("%s-lum.csv" % tag), FileAccess.WRITE)
			if lf:
				lf.store_line("t_ms,mean_pct")
				for row in lum_rows:
					lf.store_line(row)
				lf.close()
	print("START294 end")
	get_tree().quit(0)
