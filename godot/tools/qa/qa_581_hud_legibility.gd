# Piece 581 guard (item 3, HUD legibility at 1200x690):
#   The 578 walk at 1200x690 read the prompt, click pill, control strip, card
#   counters and small labels as small and faint on a bright meadow or pink
#   Peaks sky. This guard sets the window to 1200x690, stands at a real prompt
#   (the Meadow bundle), and measures what the HUD actually paints:
#     - the prompt badge height, the prompt and control strip font sizes;
#     - the bright glyph pixels and the glyph span of the prompt and the
#       control strip in the grabbed 1200x690 frame;
#     - the denser badge fill (contrast over white >= 9:1 with the prompt text);
#     - the adventure card title/goal/status font sizes and the guide sizes;
#     - the dark text outline constant the HUD draws with.
#   qa.ps1 -Out build/qa/581/hud -Scenario tools/qa/qa_581_hud_legibility.gd
extends "res://tools/qa/qa_base.gd"

const STAND_2M := Vector3(-6.50, 0.0, 28.40)
const SHOT := "581-hud-legibility-1200x690"
## A glyph stroke pixel: warm text (luminance ~0.77) blended over the dark
## badge still reads well above this. The badge fill itself is ~0.046.
const GLYPH_LUM := 0.30


func _process_until(cond: Callable, limit := 90) -> void:
	for i in limit:
		if cond.call():
			return
		await process_frame


func _stand(at: Vector3, look: Vector3) -> void:
	var spot := at
	spot.y = float(game.world.height_at(at.x, at.z)) + 0.12
	explorer.global_position = spot
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(look)
	await _seconds(0.6)
	await _frames(6)


func _drain() -> void:
	var guard := 0
	while float(game.hud.caption_time) > 0.0 and guard < 900:
		await _frames(1)
		guard += 1
	await _frames(4)


func _luminance(c: Color) -> float:
	var ch := [c.r, c.g, c.b]
	var lin := []
	for v: float in ch:
		lin.append(v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4))
	return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]


func _contrast(a: Color, b: Color) -> float:
	var la := _luminance(a)
	var lb := _luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


## Count glyph pixels inside a HUD rect mapped into the grabbed frame through
## the canvas scale (the window stretches the 1152-wide canvas), and the
## vertical span of those pixels in frame pixels.
func _glyph_metrics(img: Image, hud_rect: Rect2) -> Dictionary:
	var hud_size: Vector2 = game.hud.size
	var ratio: Vector2 = Vector2(img.get_size()) / hud_size
	var x0: int = clampi(int(floor(hud_rect.position.x * ratio.x)), 0, img.get_width() - 1)
	var x1: int = clampi(int(ceil(hud_rect.end.x * ratio.x)), 0, img.get_width())
	var y0: int = clampi(int(floor(hud_rect.position.y * ratio.y)), 0, img.get_height() - 1)
	var y1: int = clampi(int(ceil(hud_rect.end.y * ratio.y)), 0, img.get_height())
	var count := 0
	var top := 99999
	var bottom := -1
	for y in range(y0, y1):
		for x in range(x0, x1):
			var c := img.get_pixel(x, y)
			if _luminance(Color(c.r, c.g, c.b)) >= GLYPH_LUM:
				count += 1
				top = mini(top, y)
				bottom = maxi(bottom, y)
	return {"count": count, "span": (bottom - top + 1) if bottom >= top else 0, "rect": Rect2(x0, y0, x1 - x0, y1 - y0)}


func _grab_frame() -> Image:
	for i in 3:
		await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _scenario() -> void:
	DisplayServer.window_set_size(Vector2i(1200, 690))
	await _process_until(func() -> bool: return root.size == Vector2i(1200, 690), 120)
	await _wait_control()
	_ensure_playing()
	game.progress.story["opening-lantern-ask"] = false
	game.progress.story["star-lantern-lit"] = true
	game.progress.story["star-wick"] = true
	game.progress.write()
	await _seconds(0.4)
	var bundle: Node3D = game.bundle
	_check(is_instance_valid(bundle), "hud581: the Meadow bundle exists for a real prompt")
	if not is_instance_valid(bundle):
		_complete()
		return
	var hud = game.hud
	hud.captions_enabled = true
	await _stand(STAND_2M, bundle.global_position + Vector3(0.0, 0.22, 0.0))
	# Let any one-time control hint finish so the prompt pill is the pill on show.
	for i in 900:
		if str(hud.hint_text).is_empty():
			break
		await _frames(1)
	await _drain()
	# Keep a caption up for the still so the prompt is measured under a caption,
	# the state the walk showed. The caption card sits above the prompt band.
	hud.say("Ooh! Something is sparkling in that little tree. Look up!", 4.0)
	await process_frame
	await process_frame
	var win: Vector2i = root.size
	var hud_size: Vector2 = hud.size
	print("HUD581 WINDOW=%s hud=%s quality=%s prompt='%s' caption=%s" % [str(win), str(hud_size.round()), str(hud.quality), hud.prompt_text, str(hud.caption_card.visible)])
	_check(win == Vector2i(1200, 690), "hud581: the window is 1200x690 (measured %s)" % str(win))
	_check(not str(hud.prompt_text).is_empty(), "hud581: a real prompt is on screen ('%s')" % hud.prompt_text)
	# --- The HUD's own reported metrics.
	var cmap: Dictionary = hud.get_script().get_script_constant_map()
	var prompt_font: int = int(cmap.get("PROMPT_FONT", 0))
	var control_font: int = int(cmap.get("CONTROL_FONT", 0))
	var card_title: int = int(cmap.get("CARD_TITLE_FONT", 0))
	var card_goal: int = int(cmap.get("CARD_GOAL_FONT", 0))
	var card_status: int = int(cmap.get("CARD_STATUS_FONT", 0))
	var outline: int = int(cmap.get("TEXT_OUTLINE_SIZE", 0))
	print("HUD581 METRICS prompt_font=%d control_font=%d card=%d/%d/%d outline=%d" % [prompt_font, control_font, card_title, card_goal, card_status, outline])
	_check(prompt_font >= 21, "hud581: the prompt font is at least 21 px (is %d; old 17)" % prompt_font)
	_check(control_font >= 18, "hud581: the control strip font is at least 18 px (is %d; old 16)" % control_font)
	_check(card_title >= 22 and card_goal >= 19 and card_status >= 19, "hud581: the adventure card counters are at least 22/19/19 px (are %d/%d/%d; old 20/16/17)" % [card_title, card_goal, card_status])
	_check(outline >= 4, "hud581: drawn labels carry a dark outline of at least 4 px (is %d; old 0)" % outline)
	_check(hud.has_method("prompt_badge_rect") and hud.has_method("control_badge_rect"), "hud581: the HUD reports its prompt and control badge rects")
	# The guide text sizes, read from the pure layout the HUD draws with.
	var lay: Dictionary = hud.guide_layout(Vector2(hud_size), Vector2(0.0, 1.0), true, false)
	print("HUD581 GUIDE title=%d objective=%d step=%d prompt=%d" % [int(lay.title_size), int(lay.objective_size), int(lay.step_size), int(lay.prompt_size)])
	_check(int(lay.objective_size) >= 22 and int(lay.step_size) >= 20 and int(lay.prompt_size) >= 20, "hud581: the guide card is at least 22/20/20 px (is %d/%d/%d; old 21/19/19)" % [int(lay.objective_size), int(lay.step_size), int(lay.prompt_size)])
	# Contrast of the prompt text over the worst bright background under the fill.
	var fill: Color = hud.BADGE_FILL
	var over_white := Color(
		fill.r * fill.a + 1.0 * (1.0 - fill.a),
		fill.g * fill.a + 1.0 * (1.0 - fill.a),
		fill.b * fill.a + 1.0 * (1.0 - fill.a),
		1.0)
	var worst: float = minf(_contrast(hud.PROMPT_TEXT, over_white), _contrast(hud.HINT_TEXT, over_white))
	print("HUD581 CONTRAST badge_alpha=%.3f over_white_worst=%.2f" % [fill.a, worst])
	_check(fill.a >= 0.93, "hud581: the badge fill is denser than the old 0.874 alpha (is %.3f)" % fill.a)
	_check(worst >= 9.0, "hud581: prompt and hint text keep at least 9:1 over a white scene (is %.2f; old 7.6)" % worst)
	# --- What the 1200x690 frame actually paints.
	var prompt_rect: Rect2
	var control_rect: Rect2
	if hud.has_method("prompt_badge_rect"):
		prompt_rect = hud.prompt_badge_rect()
		control_rect = hud.control_badge_rect()
	else:
		# Old layout (6bb2764): 17 px prompt and 16 px strip on a 38 px badge, so
		# the pixel count is read over the badge the old code really painted.
		var font: Font = hud.get_theme_default_font()
		var p_label := str(hud.prompt_text)
		var p_w: float = font.get_string_size(p_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 32.0
		prompt_rect = Rect2(hud_size.x * 0.5 - p_w * 0.5, hud_size.y - 76.0 - 19.0, p_w, 38.0)
		var c_label := "✦  Click    ✧  F    ↻  Q    ♪  R    ▤  C    Ⅱ  Esc"
		var c_w: float = font.get_string_size(c_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 32.0
		control_rect = Rect2(hud_size.x * 0.5 - c_w * 0.5, hud_size.y - 28.0 - 19.0, c_w, 38.0)
	print("HUD581 RECTS prompt=%s control=%s" % [str(prompt_rect), str(control_rect)])
	_check(hud.has_method("prompt_badge_rect") and prompt_rect.size.y >= 42.0, "hud581: the prompt badge is at least 42 px tall (is %.0f; old 38)" % prompt_rect.size.y)
	_check(not prompt_rect.intersects(control_rect), "hud581: the prompt badge and control strip do not overlap")
	await _capture(SHOT)
	# Measure the glyphs with no caption up so a caption over the band (the old
	# defect) cannot be counted as prompt text; the still above keeps the caption.
	hud.caption_time = 0.0
	hud.caption_card.visible = false
	hud.queue_redraw()
	await _frames(6)
	var img: Image = await _grab_frame()
	_check(img != null and img.get_size() == Vector2i(1200, 690), "hud581: the still is a 1200x690 frame (%s)" % (str(img.get_size()) if img != null else "null"))
	if img != null and img.get_size() == Vector2i(1200, 690):
		var pm: Dictionary = _glyph_metrics(img, prompt_rect)
		var cm: Dictionary = _glyph_metrics(img, control_rect)
		print("HUD581 PIXELS prompt_count=%d prompt_span=%d prompt_image_rect=%s control_count=%d control_span=%d control_image_rect=%s" % [int(pm.count), int(pm.span), str(pm.rect), int(cm.count), int(cm.span), str(cm.rect)])
		_check(int(pm.count) >= 250, "hud581: the prompt glyphs paint at least 250 stroke pixels at 1200x690 (is %d; old 187)" % int(pm.count))
		_check(int(pm.span) >= 15, "hud581: the prompt glyphs span at least 15 frame pixels (is %d; old 13)" % int(pm.span))
		_check(int(cm.count) >= 220, "hud581: the control strip glyphs paint at least 220 stroke pixels at 1200x690 (is %d; old 175)" % int(cm.count))
		_check(int(cm.span) >= 14, "hud581: the control strip glyphs span at least 14 frame pixels (is %d; old 13)" % int(cm.span))
	_complete()
