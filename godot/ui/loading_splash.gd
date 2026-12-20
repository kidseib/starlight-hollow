extends Control

## Piece 494: the loading splash for "Starlight Hollow: A Learning Adventure".
##
## Drawn, not photographed: every shape is a `draw_*` call on one Control, so the
## splash needs no 3D scene, no shader, no texture and no layout engine. The
## engine's boot picture (`assets/loading_splash_sky.png`) is only the same night
## sky without the foreground, so the window already looks like the splash before
## the first script frame and nothing jumps when this node paints over it.
##
## What it draws, back to front:
##   night sky (24 flat strips), twinkling stars, two soft hills, the Star Tree
##   with its breathing warm glow and a gold star on top, drifting starlight
##   motes, a soft progress arc with a travelling light and stage pips, then the
##   title, the lead line, the loading hint and one rotating tip.
##
## The foreground fades in from the sky over FADE_IN_SECONDS (the boot picture is
## the sky alone). `start_fade_out(seconds)` fades both this node and the dark
## veil under it, so the first game frame shows through and the handover does not
## cut; when the fade ends the node frees the veil it sits on.
##
## `note_stage()` is called by the real warm-up sweep as each stage finishes; it
## lights the next pip on the arc. The travelling light moves on wall-clock time
## whether or not a stage lands, so the splash never looks stuck.
##
## Compatibility: `STARLIGHT_QA_NO_START_PICTURE=1` still leaves the flat veil
## (it is read in meadow.gd), and the node keeps its own counters (`draws`,
## `last_draw_usec`, `stages`) for the 494 guard.

signal finished

const DISPLAY_FONT := preload("res://assets/fonts/Fredoka.ttf")
const BODY_FONT := preload("res://assets/fonts/Nunito.ttf")

const SKY_TOP := Color("#0d1124")
const SKY_MID := Color("#1b2140")
const SKY_LOW := Color("#2c2f52")
const SKY_BASE := Color("#383655")
const HILL_BACK := Color("#191d32")
const HILL_FRONT := Color("#0f1224")
const TREE_DARK := Color("#0d1020")
const TREE_MID := Color("#141a2e")
const CREAM := Color("#fff8ea")
const HONEY := Color("#ffd489")
const HONEY_SOFT := Color("#ffcc85")
const LEAD_COLOUR := Color("#fff2d2")

const TITLE_TEXT := "Starlight Hollow: A Learning Adventure"
const LEAD_TEXT := "Light the lanterns, help the creatures, and find your way home."
const HINT_TEXT := "Gathering starlight"
const TIPS := [
	"Tip: hold the sail to float down gently.",
	"Tip: press Q to switch what you carry.",
	"Tip: look up — some lights wait above the path.",
	"Tip: a lit lantern opens the way to other lands.",
	"Tip: there is no hurry here. Take your time.",
]
const FADE_IN_SECONDS := 0.65
const FADE_OUT_SECONDS := 0.6
const LAUNCH_FILE := "user://splash_launch_count.txt"
const STAR_COUNT := 68
const MOTE_COUNT := 14
const PIPS := 6
const REF_W := 1152.0
const REF_H := 648.0

## Foreground fade-in progress in seconds; the sky itself is always fully drawn.
var clock := 0.0
var draws := 0
var last_draw_usec := 0
var stages := 0
var fading_out := false
var fade_out_started := false
var fade_out_seconds := FADE_OUT_SECONDS
var fade_out_elapsed := 0.0
var tip_text := ""
var title_text := TITLE_TEXT
var lead_text := LEAD_TEXT
var hint_text := HINT_TEXT
## Per-section microseconds of the last `_draw`, for the 494 record.
var usec_sky := 0
var usec_stars := 0
var usec_hills := 0
var usec_tree := 0
var usec_motes := 0
var usec_progress := 0
var usec_words := 0
var _stars: Array = []
var _motes: Array = []
var _veil: ColorRect


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 1
	tip_text = _next_tip()
	_seed_fields()


func _process(delta: float) -> void:
	clock += delta
	if fading_out:
		fade_out_elapsed += delta
		var a := clampf(1.0 - fade_out_elapsed / maxf(fade_out_seconds, 0.001), 0.0, 1.0)
		# Ease the last part out so the handover lands softly.
		a = a * a * (3.0 - 2.0 * a)
		modulate.a = a
		if _veil != null and is_instance_valid(_veil):
			_veil.color.a = a
		if fade_out_elapsed >= fade_out_seconds:
			fading_out = false
			finished.emit()
			_free_holder()
			return
	queue_redraw()


## Called by the warm-up sweep at each stage mark. Lights the next pip.
func note_stage() -> void:
	stages = mini(stages + 1, PIPS)


## Fade the splash and the dark veil under it out over `seconds`, revealing the
## first game frame. Safe to call once; the holder veil is freed at the end.
func start_fade_out(seconds := FADE_OUT_SECONDS) -> void:
	if fade_out_started:
		return
	fade_out_started = true
	fading_out = true
	fade_out_seconds = maxf(seconds, 0.05)
	fade_out_elapsed = 0.0
	var parent := get_parent()
	if parent is ColorRect:
		_veil = parent as ColorRect


## Foreground fade-in progress: 0 at first sight, 1 when the words and tree are
## fully in. For the guard.
func appear() -> float:
	var t := clampf(clock / FADE_IN_SECONDS, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


## 1.0 when opaque, 0.0 when gone. For the guard.
func fade_alpha() -> float:
	if fading_out:
		return modulate.a
	return 1.0


func _free_holder() -> void:
	var parent := get_parent()
	if parent != null and parent is ColorRect and String(parent.name) == "FirstViewWarmupVeil":
		parent.queue_free()
	else:
		queue_free()


func _next_tip() -> String:
	# One rotating tip between launches, kept in a tiny counter file beside the
	# save. A failed read or write just shows the first tip.
	var count := 0
	if FileAccess.file_exists(LAUNCH_FILE):
		var reader := FileAccess.open(LAUNCH_FILE, FileAccess.READ)
		if reader != null:
			count = maxi(0, int(reader.get_as_text().strip_edges().to_int()))
			reader.close()
	var writer := FileAccess.open(LAUNCH_FILE, FileAccess.WRITE)
	if writer != null:
		writer.store_string(str(count + 1))
		writer.close()
	return str(TIPS[count % TIPS.size()])


func _seed_fields() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 49401
	_stars.clear()
	for i in STAR_COUNT:
		_stars.append({
			"x": rng.randf(), "y": rng.randf() * 0.82,
			"r": rng.randf_range(0.85, 2.3), "phase": rng.randf() * TAU,
			"speed": rng.randf_range(0.25, 0.75), "base": rng.randf_range(0.28, 0.62),
			"warm": rng.randf() < 0.3,
			# Only the fifteen brightest stars get a halo circle: a halo costs a
			# tessellated circle each frame (494 measured 2.5 ms for 136 circles).
			"halo": i % 5 == 0,
		})
	rng.seed = 49402
	_motes.clear()
	for i in MOTE_COUNT:
		_motes.append({
			"x": 0.5 + rng.randf_range(-0.36, 0.36),
			"y": 0.46 + rng.randf_range(-0.12, 0.28),
			"ax": rng.randf_range(0.015, 0.045), "ay": rng.randf_range(0.012, 0.032),
			"sx": rng.randf_range(0.10, 0.24), "sy": rng.randf_range(0.09, 0.21),
			"phase": rng.randf() * TAU, "blink": rng.randf_range(0.55, 1.15),
			"r": rng.randf_range(1.7, 3.1),
		})


## Layout for any window: `u` scales text and the tree from the 1152x648 canvas,
## while the sky fills the whole window. Returns sizes and baselines; used by the
## guard to prove the title fits at 16:9, 16:10, 4:3 and a small window.
func layout_for(w: float, h: float) -> Dictionary:
	var u := minf(w / REF_W, h / REF_H)
	return {
		"u": u,
		"title_size": maxi(12, int(round(42.0 * u))),
		"lead_size": maxi(10, int(round(21.0 * u))),
		"hint_size": maxi(9, int(round(17.0 * u))),
		"tip_size": maxi(8, int(round(15.0 * u))),
		"title_y": h * 0.150,
		"lead_y": h * 0.205,
		"tree_y": h * 0.590,
		"arc_y": h * 0.795,
		"hint_y": h * 0.868,
		"tip_y": h * 0.945,
		"margin": maxf(24.0, w * 0.05),
	}


## True when the title, lead, hint and tip all fit inside the window width at
## this aspect. Measured with the real fonts, not estimated.
func fits_in(w: float, h: float) -> bool:
	var lay := layout_for(w, h)
	var margin: float = lay.margin
	var checks := [
		[DISPLAY_FONT, TITLE_TEXT, int(lay.title_size)],
		[BODY_FONT, LEAD_TEXT, int(lay.lead_size)],
		[BODY_FONT, HINT_TEXT + " . . .", int(lay.hint_size)],
		[BODY_FONT, str(TIPS[0]), int(lay.tip_size)],
		[BODY_FONT, str(TIPS[3]), int(lay.tip_size)],
		[BODY_FONT, str(TIPS[4]), int(lay.tip_size)],
	]
	for row in checks:
		var font: Font = row[0]
		var width: float = font.get_string_size(str(row[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, int(row[2])).x
		if width > w - 2.0 * margin:
			return false
	if float(lay.tip_y) > h - 4.0 or float(lay.title_y) - float(lay.title_size) < 0.0:
		return false
	return true


func _draw() -> void:
	var t0 := Time.get_ticks_usec()
	draws += 1
	var w := size.x
	var h := size.y
	if w <= 1.0 or h <= 1.0:
		return
	if _stars.is_empty():
		_seed_fields()
	var lay := layout_for(w, h)
	var u: float = lay.u
	var mark := Time.get_ticks_usec()
	_draw_sky(w, h)
	usec_sky = Time.get_ticks_usec() - mark
	mark = Time.get_ticks_usec()
	_draw_stars(w, h, u)
	usec_stars = Time.get_ticks_usec() - mark
	mark = Time.get_ticks_usec()
	_draw_hills(w, h)
	usec_hills = Time.get_ticks_usec() - mark
	var t := clampf(clock / FADE_IN_SECONDS, 0.0, 1.0)
	var appear := t * t * (3.0 - 2.0 * t)
	usec_tree = 0
	usec_motes = 0
	usec_progress = 0
	usec_words = 0
	if appear > 0.001:
		mark = Time.get_ticks_usec()
		_draw_tree(w, h, u, appear)
		usec_tree = Time.get_ticks_usec() - mark
		mark = Time.get_ticks_usec()
		_draw_motes(w, h, u, appear)
		usec_motes = Time.get_ticks_usec() - mark
		mark = Time.get_ticks_usec()
		_draw_progress(w, h, u, appear, lay)
		usec_progress = Time.get_ticks_usec() - mark
		mark = Time.get_ticks_usec()
		_draw_words(w, h, u, appear, lay)
		usec_words = Time.get_ticks_usec() - mark
	last_draw_usec = Time.get_ticks_usec() - t0


func _draw_sky(w: float, h: float) -> void:
	# 32 contiguous bands from 0 to 1 (no gaps: every band starts where the last
	# ends), skipping the two bands whose colour equals the one before them.
	var strips := 32
	var step := 1.0 / float(strips)
	for i in strips:
		var t := (float(i) + 0.5) * step
		var colour: Color
		if t < 0.60:
			colour = SKY_TOP.lerp(SKY_MID, t / 0.60)
		elif t < 0.86:
			colour = SKY_MID.lerp(SKY_LOW, (t - 0.60) / 0.26)
		else:
			colour = SKY_LOW.lerp(SKY_BASE, (t - 0.86) / 0.14)
		var y0 := h * float(i) * step
		var y1 := h * float(i + 1) * step
		draw_rect(Rect2(0.0, y0, w, y1 - y0 + 1.0), colour)


func _draw_stars(w: float, h: float, u: float) -> void:
	# Soft warm horizon glow: twelve thin strips with a sine envelope, so there
	# is no hard edge across the sky (a single rect drew a visible line).
	var glow_strips := 12
	for i in glow_strips:
		var g := float(i) / float(glow_strips - 1)
		var a := 0.055 * sin(g * PI)
		draw_rect(Rect2(0.0, h * (0.56 + 0.32 * g), w, h * 0.32 / float(glow_strips) + 1.0), Color(HONEY.r, HONEY.g, HONEY.b, a))
	for star in _stars:
		var p := Vector2(float(star.x) * w, float(star.y) * h)
		var twinkle := 0.5 + 0.5 * sin(clock * float(star.speed) + float(star.phase))
		var a: float = float(star.base) * (0.65 + 0.35 * twinkle)
		var r: float = float(star.r) * u
		var tint := Color(1.0, 0.93, 0.80) if bool(star.warm) else Color(1.0, 0.98, 0.94)
		if bool(star.halo):
			draw_circle(p, r * 2.6, Color(tint.r, tint.g, tint.b, a * 0.16))
			draw_circle(p, r, Color(tint.r, tint.g, tint.b, a + 0.16))
		else:
			# A tiny square is a star at one to three pixels and costs one quad.
			draw_rect(Rect2(p.x - r * 0.85, p.y - r * 0.85, r * 1.7, r * 1.7), Color(tint.r, tint.g, tint.b, a + 0.16))


func _draw_hills(w: float, h: float) -> void:
	var back := PackedVector2Array([
		Vector2(0.0, h * 0.705), Vector2(w * 0.16, h * 0.668), Vector2(w * 0.34, h * 0.690),
		Vector2(w * 0.52, h * 0.672), Vector2(w * 0.70, h * 0.692), Vector2(w * 0.86, h * 0.670),
		Vector2(w, h * 0.700), Vector2(w, h), Vector2(0.0, h),
	])
	draw_colored_polygon(back, HILL_BACK)
	var front := PackedVector2Array([
		Vector2(0.0, h * 0.760), Vector2(w * 0.20, h * 0.726), Vector2(w * 0.42, h * 0.748),
		Vector2(w * 0.62, h * 0.728), Vector2(w * 0.82, h * 0.750), Vector2(w, h * 0.730),
		Vector2(w, h), Vector2(0.0, h),
	])
	draw_colored_polygon(front, HILL_FRONT)


func _draw_tree(w: float, h: float, u: float, appear: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.590
	var pulse := 0.5 + 0.5 * sin(clock * 0.95)
	# Breathing warm halo behind the crown: ten quiet circles of small alpha so
	# the edge of each step is barely visible (no shader, no gradient texture).
	for ring in 10:
		var radius: float = u * (46.0 + 13.0 * float(ring)) * (1.0 + 0.035 * pulse)
		var a: float = 0.016 * appear * (0.85 + 0.15 * pulse) * (1.0 - 0.05 * float(ring))
		draw_circle(Vector2(cx, cy - u * 12.0), radius, Color(HONEY.r, HONEY.g, HONEY.b, a))
	# Trunk: tapered, three stacked rects, feet on the front hill.
	var foot_y := h * 0.760
	var top_y := cy + u * 4.0
	var trunk_top := u * 5.5
	var trunk_bot := u * 11.0
	var steps := 4
	for i in steps:
		var t0 := float(i) / float(steps)
		var t1 := float(i + 1) / float(steps)
		var y0 := lerpf(top_y, foot_y, t0)
		var y1 := lerpf(top_y, foot_y, t1)
		var half := lerpf(trunk_top, trunk_bot, t0)
		draw_rect(Rect2(cx - half, y0, half * 2.0, y1 - y0 + 1.0), Color(TREE_DARK.r, TREE_DARK.g, TREE_DARK.b, appear))
	# Roots.
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - trunk_bot * 2.2, foot_y + 1.0), Vector2(cx - trunk_bot, foot_y - u * 7.0),
		Vector2(cx + trunk_bot, foot_y - u * 7.0), Vector2(cx + trunk_bot * 2.2, foot_y + 1.0),
	]), Color(TREE_DARK.r, TREE_DARK.g, TREE_DARK.b, appear))
	# Crown: a rounded hollow of overlapping circles.
	var crown := [
		Vector2(0.0, -22.0), Vector2(-30.0, -14.0), Vector2(30.0, -14.0),
		Vector2(-20.0, -44.0), Vector2(20.0, -44.0), Vector2(0.0, -58.0),
		Vector2(-40.0, -34.0), Vector2(40.0, -34.0), Vector2(-14.0, -24.0), Vector2(14.0, -24.0),
	]
	for blob in crown:
		draw_circle(Vector2(cx + float(blob.x) * u, cy + float(blob.y) * u), u * 20.0, Color(TREE_MID.r, TREE_MID.g, TREE_MID.b, appear))
	# A faint honey rim light on the crown's shoulders.
	for blob in [Vector2(-28.0, -36.0), Vector2(24.0, -42.0), Vector2(0.0, -56.0)]:
		draw_circle(Vector2(cx + float(blob.x) * u, cy + float(blob.y) * u), u * 6.0, Color(HONEY.r, HONEY.g, HONEY.b, 0.07 * appear * (0.8 + 0.2 * pulse)))
	# The gold star on top with a small halo.
	var star_at := Vector2(cx, cy - u * 88.0 + u * 1.5 * sin(clock * 0.8))
	var sr: float = u * 13.0 * (1.0 + 0.04 * pulse)
	draw_circle(star_at, sr * 2.4, Color(HONEY.r, HONEY.g, HONEY.b, 0.10 * appear))
	draw_circle(star_at, sr * 1.5, Color(HONEY.r, HONEY.g, HONEY.b, 0.16 * appear))
	var pts := PackedVector2Array()
	for i in 8:
		var ang := -PI * 0.5 + TAU * float(i) / 8.0
		var rad := sr if i % 2 == 0 else sr * 0.42
		pts.append(star_at + Vector2(cos(ang), sin(ang)) * rad)
	draw_colored_polygon(pts, Color(1.0, 0.95, 0.78, appear))


func _draw_motes(w: float, h: float, u: float, appear: float) -> void:
	for mote in _motes:
		var x: float = float(mote.x) + float(mote.ax) * sin(clock * float(mote.sx) + float(mote.phase))
		var y: float = float(mote.y) + float(mote.ay) * cos(clock * float(mote.sy) + float(mote.phase) * 1.3)
		var a: float = (0.30 + 0.42 * (0.5 + 0.5 * sin(clock * float(mote.blink) + float(mote.phase)))) * appear
		var p := Vector2(x * w, y * h)
		var r: float = float(mote.r) * u
		draw_circle(p, r * 3.0, Color(HONEY.r, HONEY.g, HONEY.b, a * 0.16))
		draw_circle(p, r, Color(1.0, 0.93, 0.74, a))


func _draw_progress(w: float, h: float, u: float, appear: float, lay: Dictionary) -> void:
	# A soft lower arc under the tree, a travelling light, and one pip per warm
	# stage. Never a bar: the light keeps moving on its own.
	var arc_centre := Vector2(w * 0.5, float(lay.arc_y) - u * 26.0)
	var arc_r: float = u * 46.0
	draw_arc(arc_centre, arc_r, PI * 0.22, PI * 0.78, 28, Color(HONEY.r, HONEY.g, HONEY.b, 0.16 * appear), maxf(1.5, u * 2.2), true)
	# Stage pips along the arc.
	for i in PIPS:
		var ang := PI * (0.22 + 0.56 * float(i) / float(PIPS - 1))
		var p := arc_centre + Vector2(cos(ang), sin(ang)) * arc_r
		var lit := i < stages
		if lit:
			draw_circle(p, u * 8.0, Color(HONEY.r, HONEY.g, HONEY.b, 0.18 * appear))
			draw_circle(p, u * 3.2, Color(1.0, 0.94, 0.78, 0.95 * appear))
		else:
			draw_circle(p, u * 2.2, Color(HONEY.r, HONEY.g, HONEY.b, 0.30 * appear))
	# Travelling light: smooth back-and-forth along the arc, about 6 s a sweep.
	var cycle := fposmod(clock * 0.17, 2.0)
	var travel := 1.0 - absf(cycle - 1.0)
	travel = travel * travel * (3.0 - 2.0 * travel)
	var theta := PI * (0.22 + 0.56 * travel)
	var orb := arc_centre + Vector2(cos(theta), sin(theta)) * arc_r
	draw_circle(orb, u * 13.0, Color(HONEY.r, HONEY.g, HONEY.b, 0.12 * appear))
	draw_circle(orb, u * 6.5, Color(HONEY.r, HONEY.g, HONEY.b, 0.30 * appear))
	draw_circle(orb, u * 3.4, Color(1.0, 0.96, 0.84, 0.96 * appear))
	# Hint line under the arc, with three soft dots that ripple in turn.
	var hint_size: int = lay.hint_size
	var dots := ""
	for i in 3:
		var on := fposmod(clock * 1.1 - float(i) * 0.22, 1.5) < 0.6
		dots += " •" if on else " ·"
	var hint := HINT_TEXT + dots
	var hint_y: float = lay.hint_y
	_draw_centred(BODY_FONT, hint, w, hint_y, hint_size, Color(HONEY.r, HONEY.g, HONEY.b, 0.90 * appear), 0.0)


func _draw_words(w: float, h: float, u: float, appear: float, lay: Dictionary) -> void:
	var rise := u * 8.0 * (1.0 - appear)
	var title_size: int = lay.title_size
	var title_y: float = lay.title_y + rise
	_draw_centred(DISPLAY_FONT, TITLE_TEXT, w, title_y, title_size, Color(1.0, 0.973, 0.918, appear), u * 3.0)
	var lead_size: int = lay.lead_size
	_draw_centred(BODY_FONT, LEAD_TEXT, w, float(lay.lead_y) + rise, lead_size, Color(LEAD_COLOUR.r, LEAD_COLOUR.g, LEAD_COLOUR.b, 0.94 * appear), 0.0)
	if not tip_text.is_empty():
		_draw_centred(BODY_FONT, tip_text, w, lay.tip_y, int(lay.tip_size), Color(CREAM.r, CREAM.g, CREAM.b, 0.72 * appear), 0.0)


func _draw_centred(font: Font, text: String, w: float, baseline: float, font_size: int, colour: Color, shadow: float) -> void:
	if colour.a <= 0.004:
		return
	if shadow > 0.01:
		var dark := Color(0.03, 0.04, 0.09, 0.55 * colour.a)
		draw_string(font, Vector2(0.0, baseline + shadow), text, HORIZONTAL_ALIGNMENT_CENTER, w, font_size, dark)
	draw_string(font, Vector2(0.0, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, w, font_size, colour)
