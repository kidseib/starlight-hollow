# Piece 593 guard (item 9, the arrival title overlay does not ghost over the card):
#   The 578 walk saw the loading title still fading over the task card at a
#   fresh start. This guard boots a fresh save through the real Play button,
#   freezes a mid-fade frame, and compares the guide-card rect with the card
#   forced off: if the card is painted under the fading title the pixels differ;
#   if the HUD waits for the title to finish they match. It also checks the
#   caption card is not up under the fading title, and after the title is gone
#   the card IS painted. Captures 593_start_fade.png and 593_start_card.png.
#   qa.ps1 -Out build/qa/593/start_splash -Scenario tools/qa/qa_593_start_splash.gd
extends "res://tools/qa/qa_base.gd"


func boot_with_play() -> bool:
	return false


func _grab() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _diff_in_rect(a: Image, b: Image, rect: Rect2, label: String) -> int:
	var differing := 0
	if a == null or b == null or a.get_size() != b.get_size():
		print("P593 SPLASH diff=%s image_sizes_differ a=%s b=%s" % [label, str(a.get_size() if a != null else Vector2i.ZERO), str(b.get_size() if b != null else Vector2i.ZERO)])
		return -1
	var hud_size := Vector2(game.hud.size)
	var ratio := Vector2(a.get_size()) / hud_size
	var x0: int = clampi(int(floor(rect.position.x * ratio.x)), 0, a.get_width() - 1)
	var x1: int = clampi(int(ceil(rect.end.x * ratio.x)), 0, a.get_width())
	var y0: int = clampi(int(floor(rect.position.y * ratio.y)), 0, a.get_height() - 1)
	var y1: int = clampi(int(ceil(rect.end.y * ratio.y)), 0, a.get_height())
	for y in range(y0, y1):
		for x in range(x0, x1):
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				differing += 1
	print("P593 SPLASH diff=%s differing=%d rect=%s image=%s hud=%s" % [label, differing, str(rect), str(a.get_size()), str(hud_size)])
	return differing


## Freeze the frame, capture with the guide card on and off, and count the
## pixels that change inside the card rect.
func _card_pixels(label: String) -> int:
	Engine.time_scale = 0.0
	# Stop the game tick too: the guide refresh would turn the card straight back on.
	game.set_process(false)
	await _frames(2)
	var hud = game.hud
	var kept_active: bool = hud.guide_active
	var kept_rect: Rect2 = hud.guide_card_rect
	var a: Image = await _grab()
	hud.guide_active = false
	hud.queue_redraw()
	for i in 3:
		await RenderingServer.frame_post_draw
	var b: Image = await _grab()
	hud.guide_active = kept_active
	hud.queue_redraw()
	game.set_process(true)
	Engine.time_scale = 1.0
	await _frames(1)
	var rect: Rect2 = kept_rect if kept_rect.size.x > 10.0 else Rect2(18, 18, 360, 128)
	var diff := _diff_in_rect(a, b, rect, label)
	if label == "mid_fade" and a != null:
		var png := out_dir.path_join("593_start_fade.png")
		a.save_png(png)
	return diff


func _scenario() -> void:
	await _frames(4)
	await _press_play()
	var picture: Control = null
	var veil: Node = null
	var wait_started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - wait_started < 20000:
		await process_frame
		veil = game.hud.get_node_or_null("FirstViewWarmupVeil")
		if veil != null:
			picture = veil.get_node_or_null("LoadingSplash")
		if picture != null:
			break
	_check(picture != null, "593 splash: the loading title appears on the handover veil")
	if picture == null:
		_complete()
		return
	var fade_wait := Time.get_ticks_msec()
	while Time.get_ticks_msec() - fade_wait < 20000:
		await process_frame
		if not is_instance_valid(picture) or bool(picture.get("fade_out_started")):
			break
	_check(is_instance_valid(picture) and bool(picture.get("fade_out_started")), "593 splash: the title starts its fade-out")
	var mid_alpha := -1.0
	var mid_wait := Time.get_ticks_msec()
	while is_instance_valid(picture) and Time.get_ticks_msec() - mid_wait < 3000:
		var alpha := float(picture.call("fade_alpha"))
		if alpha < 0.78 and alpha > 0.20:
			mid_alpha = alpha
			break
		await process_frame
	_check(mid_alpha > 0.0, "593 splash: a mid-fade frame is sampled (alpha %.2f)" % mid_alpha)
	var caption_up: bool = game.hud.caption_card.visible
	var guide_on: bool = game.hud.guide_active
	var mid_diff := await _card_pixels("mid_fade")
	print("P593 SPLASH mid alpha=%.2f guide_active=%s caption_card=%s card_pixels=%d" % [mid_alpha, str(guide_on), str(caption_up), mid_diff])
	_check(mid_diff >= 0 and mid_diff < 20, "593 splash: the task card is not painted under the fading title (old: visible; differing card pixels now %d)" % mid_diff)
	_check(not caption_up, "593 splash: the caption card is not painted under the fading title (now %s)" % str(caption_up))
	# Let the fade finish, then the card must be painted on the clean first view.
	var after_wait := Time.get_ticks_msec()
	while Time.get_ticks_msec() - after_wait < 5000:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await process_frame
	_check(game.hud.get_node_or_null("FirstViewWarmupVeil") == null, "593 splash: the title and veil are gone after the fade")
	await _seconds(0.25)
	var after_diff := await _card_pixels("after_fade")
	print("P593 SPLASH after card_pixels=%d guide_active=%s caption_card=%s" % [after_diff, str(game.hud.guide_active), str(game.hud.caption_card.visible)])
	_check(after_diff > 200, "593 splash: the task card is painted once the title is gone (%d pixels)" % after_diff)
	await _capture("593_start_card")
	_complete()
