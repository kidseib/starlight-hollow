# Piece 581 guard (item 4, captions keep clear of the prompt and click pill):
#   The 578 walk saw a caption sit on the pill band and behind the current
#   prompt: after Q the pill was hidden under the caption, and a discovery
#   caption covered the Celebration Book prompt. This guard runs at 1200x690 at
#   the Meadow bundle (a real prompt), plays a real long caption line and
#   measures:
#     - the caption card and the prompt badge never overlap, and the caption
#       sits above the prompt band (and above the guide's small prompt);
#     - the prompt badge is still painted while the caption is up (pixel diff);
#     - a 217-character line fits inside the card at normal and largest caption
#       size, and the card stays on screen;
#     - the still 581-captions-prompt-long.
#   qa.ps1 -Out build/qa/581/captions -Scenario tools/qa/qa_581_captions_clear.gd
extends "res://tools/qa/qa_base.gd"

const STAND_2M := Vector3(-6.50, 0.0, 28.40)
## The longest caption line in content.json (the Clapping Glade intro).
const LONG_LINE := "This is the Clapping Glade. I will say a word and play one beat for each part. Listen, then copy my beats on the three drums. Each drum makes its own sound. Watch the beat lights, then zap the drums in the same order."
const SHOT := "581-captions-prompt-long"
const DRAWN_MIN := 200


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


## Pixels the prompt badge paints: the frame with the prompt against the same
## frozen frame with the prompt cleared, over the prompt badge rect.
func _prompt_pixels(rect: Rect2, label: String) -> Dictionary:
	await _frames(1)
	var kept: String = str(game.hud.prompt_text)
	Engine.time_scale = 0.0
	game.set_process(false)
	await _frames(2)
	game.hud.set_prompt(label)
	game.hud.queue_redraw()
	for i in 3:
		await RenderingServer.frame_post_draw
	var a: Image = root.get_texture().get_image()
	game.hud.set_prompt("")
	game.hud.queue_redraw()
	for i in 3:
		await RenderingServer.frame_post_draw
	var b: Image = root.get_texture().get_image()
	Engine.time_scale = 1.0
	game.set_process(true)
	game.hud.set_prompt(kept)
	var differing := 0
	if a != null and b != null and a.get_size() == b.get_size():
		var ratio: Vector2 = Vector2(a.get_size()) / game.hud.size
		var x0: int = clampi(int(floor(rect.position.x * ratio.x)), 0, a.get_width() - 1)
		var x1: int = clampi(int(ceil(rect.end.x * ratio.x)), 0, a.get_width())
		var y0: int = clampi(int(floor(rect.position.y * ratio.y)), 0, a.get_height() - 1)
		var y1: int = clampi(int(ceil(rect.end.y * ratio.y)), 0, a.get_height())
		for y in range(y0, y1):
			for x in range(x0, x1):
				if a.get_pixel(x, y) != b.get_pixel(x, y):
					differing += 1
	return {"differing": differing, "kept": kept}


func _wrapped_height(line: String, width: float, font_size: int) -> float:
	var font: Font = game.hud.caption.get_theme_font("font")
	if font == null:
		font = game.hud.get_theme_default_font()
	return font.get_multiline_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, maxf(60.0, width - 32.0), font_size).y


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
	_check(is_instance_valid(bundle), "cap581: the Meadow bundle exists for a real prompt")
	if not is_instance_valid(bundle):
		_complete()
		return
	var hud = game.hud
	hud.captions_enabled = true
	await _stand(STAND_2M, bundle.global_position + Vector3(0.0, 0.22, 0.0))
	for i in 900:
		if str(hud.hint_text).is_empty():
			break
		await _frames(1)
	await _drain()
	var prompt_before: String = str(hud.prompt_text)
	_check(not prompt_before.is_empty(), "cap581: a real prompt is on screen before the caption ('%s')" % prompt_before)
	var prompt_rect: Rect2
	if hud.has_method("prompt_badge_rect"):
		prompt_rect = hud.prompt_badge_rect()
		_check(hud.has_method("caption_bottom_margin"), "cap581: the HUD reports its caption bottom margin")
	else:
		# Old layout (6bb2764): 17 px prompt on a 38 px badge.
		var font: Font = hud.get_theme_default_font()
		var p_label := str(hud.prompt_text)
		var p_w: float = font.get_string_size(p_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 32.0
		prompt_rect = Rect2(hud.size.x * 0.5 - p_w * 0.5, hud.size.y - 76.0 - 19.0, p_w, 38.0)
	var control_rect: Rect2
	if hud.has_method("control_badge_rect"):
		control_rect = hud.control_badge_rect()
	else:
		var c_label := "✦  Click    ✧  F    ↻  Q    ♪  R    ▤  C    Ⅱ  Esc"
		var c_w: float = hud.get_theme_default_font().get_string_size(c_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 32.0
		control_rect = Rect2(hud.size.x * 0.5 - c_w * 0.5, hud.size.y - 28.0 - 19.0, c_w, 38.0)
	# The guide's small prompt band (pure layout) for this fresh-save Meadow.
	var guide_prompt: Rect2 = hud.guide_layout(Vector2(hud.size), Vector2(0.0, 1.0), true, false).prompt
	# --- Normal caption size, the longest real line in the game.
	hud.set_caption_size(1, false)
	hud.say(LONG_LINE, 6.0)
	await process_frame
	await process_frame
	var card: Rect2 = hud.caption_card.get_rect()
	var card_h: float = card.size.y
	var text_h: float = _wrapped_height(LONG_LINE, card.size.x, int(hud.CAPTION_FONT_SIZES[0]))
	print("CAP581 DEFAULT window=%s hud=%s card=%s prompt=%s control=%s guide_prompt=%s text_h=%.1f caption=%s prompt_text='%s'" % [str(root.size), str(hud.size.round()), str(card), str(prompt_rect), str(control_rect), str(guide_prompt), text_h, str(hud.caption_card.visible), hud.prompt_text])
	_check(hud.caption_card.visible, "cap581: the caption card is on screen")
	_check(not str(hud.prompt_text).is_empty(), "cap581: the prompt is still offered while the caption plays ('%s')" % hud.prompt_text)
	_check(not card.intersects(prompt_rect), "cap581: the caption card does not overlap the prompt badge (card %s, prompt %s)" % [str(card), str(prompt_rect)])
	_check(card.end.y <= prompt_rect.position.y, "cap581: the caption card sits above the prompt band (card bottom %.1f, prompt top %.1f)" % [card.end.y, prompt_rect.position.y])
	_check(not card.intersects(control_rect), "cap581: the caption card does not overlap the control strip")
	_check(not card.intersects(guide_prompt), "cap581: the caption card does not overlap the guide's small prompt (card %s, guide prompt %s)" % [str(card), str(guide_prompt)])
	_check(card.position.y >= 0.0 and card.end.y <= hud.size.y and card.position.x >= 0.0 and card.end.x <= hud.size.x, "cap581: the caption card fits inside the view (%s in %s)" % [str(card), str(hud.size)])
	_check(card_h >= text_h + 12.0, "cap581: the 217-character line fits inside the card (text %.1f px, card %.1f px)" % [text_h, card_h])
	# The prompt badge is painted while the card is up (old code hid it).
	var px: Dictionary = await _prompt_pixels(prompt_rect, prompt_before)
	print("CAP581 DRAWN differing=%d drawn_min=%d kept='%s'" % [int(px.differing), DRAWN_MIN, px.kept])
	_check(int(px.differing) > DRAWN_MIN, "cap581: the prompt badge is still painted under the caption (%d pixels; old 0)" % int(px.differing))
	await _capture(SHOT)
	# --- Largest caption size: the long line still fits and stays clear.
	hud.set_caption_size(3, false)
	hud.caption_time = 0.0
	hud.say(LONG_LINE, 6.0)
	await process_frame
	await process_frame
	card = hud.caption_card.get_rect()
	card_h = card.size.y
	text_h = _wrapped_height(LONG_LINE, card.size.x, int(hud.CAPTION_FONT_SIZES[2]))
	print("CAP581 LARGEST card=%s text_h=%.1f prompt=%s" % [str(card), text_h, str(prompt_rect)])
	_check(hud.caption_card.visible, "cap581: the largest caption card is on screen")
	_check(not card.intersects(prompt_rect) and card.end.y <= prompt_rect.position.y, "cap581: the largest caption card stays above the prompt band (card %s, prompt %s)" % [str(card), str(prompt_rect)])
	_check(card.position.y >= 0.0 and card.end.y <= hud.size.y, "cap581: the largest caption card fits inside the view (%s)" % str(card))
	_check(card_h >= text_h + 12.0, "cap581: the 217-character line fits at the largest caption size (text %.1f px, card %.1f px)" % [text_h, card_h])
	_complete()
