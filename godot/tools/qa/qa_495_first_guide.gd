# Piece 495 guard: hand-hold the first hub puzzle. Windowed suite entry
# ("first_guide|window|tools/qa/qa_495_first_guide.gd").
#
# On a fresh save at the real load-in spot it reads the HUD's guide card, the
# world marker at the first sunbeam and the screen-edge arrow, then walks the
# three sunbeams through the real OpeningQuest.collect() path and checks the
# objective and counter advance, and that only the third sunbeam unlocks the
# arches. Layout rects are measured at the 1280x720 window canvas and at a
# 960x540 handheld canvas: the guide must not cover the reticle, must fit the
# view, and must keep the view clear (covered area printed).
#
# Stills (with -- <dir>): 495-load-in-objective-marker.png,
# 495-after-first-sunbeam.png, 495-after-third-lands-open.png.
extends "res://tools/qa/qa_base.gd"

const RETICLE_RADIUS := 26.0
const MAX_COVER := 0.16
var _captured_marker := {}


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _view_rect(view: Vector2) -> Rect2:
	return Rect2(Vector2.ZERO, view)


func _reticle_hit(rect: Rect2, view: Vector2, radius := RETICLE_RADIUS) -> bool:
	var c := view * 0.5
	var nearest := Vector2(clampf(c.x, rect.position.x, rect.end.x), clampf(c.y, rect.position.y, rect.end.y))
	return c.distance_to(nearest) <= radius


func _guide_layout_checks(tag: String, view: Vector2, touch: bool, dir: Vector2) -> void:
	var hud = game.hud
	var lay: Dictionary = hud.guide_layout(view, dir, true, touch)
	var card: Rect2 = lay.card
	var prompt: Rect2 = lay.prompt
	var arrow: Rect2 = lay.arrow_rect
	var safe: Rect2 = lay.safe_rect
	var vr := _view_rect(view)
	var inside := vr.encloses(card) and vr.encloses(prompt) and vr.encloses(arrow) and vr.encloses(safe)
	var reticle_clear := not _reticle_hit(card, view) and not _reticle_hit(prompt, view) and not _reticle_hit(arrow, view)
	var apart := not card.intersects(prompt) and not card.intersects(arrow) and not prompt.intersects(arrow)
	var covered: float = (card.get_area() + prompt.get_area() + arrow.get_area()) / (view.x * view.y)
	var center_clear := not _reticle_hit(card, view, 40.0) and not _reticle_hit(prompt, view, 40.0) and not _reticle_hit(arrow, view, 40.0)
	print("GUIDE495 LAYOUT tag='%s' view=%s touch=%s card=%s prompt=%s arrow=%s safe=%s title_px=%d objective_px=%d step_px=%d prompt_px=%d covered=%.1f%% inside=%s reticle_clear=%s apart=%s center_clear=%s" % [
		tag, str(view.round()), str(touch), str(card), str(prompt), str(arrow), str(safe),
		int(lay.title_size), int(lay.objective_size), int(lay.step_size), int(lay.prompt_size),
		covered * 100.0, str(inside), str(reticle_clear), str(apart), str(center_clear)])
	_check(inside, "%s: the guide card, prompt and edge arrow fit inside the view" % tag)
	_check(reticle_clear, "%s: no guide piece covers the centre reticle (clear radius %.0f px)" % [tag, RETICLE_RADIUS])
	_check(apart, "%s: the guide card, prompt and edge arrow do not overlap each other" % tag)
	_check(covered <= MAX_COVER, "%s: the guide covers %.1f%% of the view (limit %.0f%%)" % [tag, covered * 100.0, MAX_COVER * 100.0])
	_check(center_clear, "%s: the guide leaves the central view band clear" % tag)
	_check(int(lay.objective_size) >= 18 and int(lay.step_size) >= 18 and int(lay.prompt_size) >= 18, "%s: guide text is at least 18 px (objective %d, step %d, prompt %d)" % [tag, int(lay.objective_size), int(lay.step_size), int(lay.prompt_size)])


func _snapshot(tag: String) -> void:
	await RenderingServer.frame_post_draw
	var hud = game.hud
	var view := Vector2(hud.size)
	print("GUIDE495 STATE tag='%s' view=%s window=%s active=%s title='%s' objective='%s' step='%s' prompt='%s' card=%s prompt_rect=%s arrow_shown=%s arrow_pos=%s arrow_angle_deg=%.1f target_screen=%s target_on_screen=%s card_draws=%d" % [
		tag, str(view.round()), str(root.size), str(hud.guide_active), hud.guide_title, hud.guide_objective, hud.guide_step, hud.guide_prompt,
		str(hud.guide_card_rect), str(hud.guide_prompt_rect), str(hud.guide_arrow_visible), str(hud.guide_arrow_pos.round()),
		rad_to_deg(hud.guide_arrow_angle), str(hud.guide_arrow_target_screen.round()), str(hud.guide_target_on_screen), hud.guide_draws])


func _arrow_checks(tag: String, expect_objective: String, expect_step: String) -> Dictionary:
	var hud = game.hud
	var opening = game.opening
	var target: Vector3 = hud.guide_target if hud.guide_target.is_finite() else opening.current_position()
	var cam: Camera3D = explorer.camera
	var view := Vector2(hud.size)
	var to_target: Vector3 = target - cam.global_position
	var target_screen: Vector2 = cam.unproject_position(target)
	var behind: bool = cam.is_position_behind(target)
	var center := view * 0.5
	var target_dir: Vector2 = Vector2(to_target.x, -to_target.y) if behind else target_screen - center
	if target_dir.length() < 0.001:
		target_dir = Vector2(0, 1)
	target_dir = target_dir.normalized()
	var arrow_dir: Vector2 = hud.guide_arrow_pos - center
	if arrow_dir.length() < 0.001:
		arrow_dir = Vector2(0, 1)
	arrow_dir = arrow_dir.normalized()
	var angle_err: float = absf(wrapf(atan2(target_dir.y, target_dir.x) - hud.guide_arrow_angle, -PI, PI))
	var edge_gap: float = minf(minf(hud.guide_arrow_rect.position.x, hud.guide_arrow_rect.position.y), minf(view.x - hud.guide_arrow_rect.end.x, view.y - hud.guide_arrow_rect.end.y))
	var dist: float = cam.global_position.distance_to(target)
	var on_screen: bool = not behind and target_screen.x >= 0.0 and target_screen.y >= 0.0 and target_screen.x <= view.x and target_screen.y <= view.y
	print("GUIDE495 ARROW tag='%s' target_world=(%.2f,%.2f,%.2f) camera=(%.2f,%.2f,%.2f) dist=%.2f marker_screen=%s on_screen=%s behind=%s arrow_shown=%s arrow_pos=%s arrow_angle_deg=%.1f target_angle_deg=%.1f position_angle_deg=%.1f angle_err_deg=%.2f edge_gap_px=%.1f far_rule=%.1f" % [
		tag, target.x, target.y, target.z, cam.global_position.x, cam.global_position.y, cam.global_position.z, dist,
		str(target_screen.round()), str(on_screen), str(behind), str(hud.guide_arrow_visible), str(hud.guide_arrow_pos.round()),
		rad_to_deg(hud.guide_arrow_angle), rad_to_deg(atan2(target_dir.y, target_dir.x)), rad_to_deg(atan2(arrow_dir.y, arrow_dir.x)), rad_to_deg(angle_err), edge_gap, hud.GUIDE_FAR])
	_check(hud.guide_active, "%s: the guide card is active" % tag)
	_check(hud.guide_objective == expect_objective, "%s: objective reads '%s' (got '%s')" % [tag, expect_objective, hud.guide_objective])
	_check(hud.guide_step == expect_step, "%s: step counter reads '%s' (got '%s')" % [tag, expect_step, hud.guide_step])
	_check(not hud.guide_prompt.is_empty(), "%s: the small guide prompt is present ('%s')" % [tag, hud.guide_prompt])
	_check(hud.guide_arrow_visible, "%s: the edge arrow is shown (target %.2f m away, far rule %.1f m, on_screen=%s)" % [tag, dist, hud.GUIDE_FAR, str(on_screen)])
	_check(hud.guide_arrow_visible and angle_err <= deg_to_rad(6.0), "%s: the edge arrow points at the target (arrow %.1f deg, target %.1f deg, error %.2f deg)" % [
		tag, rad_to_deg(hud.guide_arrow_angle), rad_to_deg(atan2(target_dir.y, target_dir.x)), rad_to_deg(angle_err)])
	_check(_view_rect(view).encloses(hud.guide_arrow_rect), "%s: the edge arrow is inside the view at %s" % [tag, str(hud.guide_arrow_rect)])
	_check(edge_gap <= 20.0, "%s: the edge arrow sits at the screen edge (%.1f px gap, pos %s)" % [tag, edge_gap, str(hud.guide_arrow_pos.round())])
	_check(not _reticle_hit(hud.guide_arrow_rect, view), "%s: the edge arrow is clear of the reticle" % tag)
	return {"dir": target_dir, "on_screen": on_screen, "screen": target_screen, "dist": dist, "target": target}


func _marker_checks(tag: String) -> Dictionary:
	var opening = game.opening
	var cam: Camera3D = explorer.camera
	var marker: Node3D = opening.marker
	var marker_ok := is_instance_valid(marker) and marker.is_visible_in_tree()
	var meshes := marker.find_children("*", "MeshInstance3D", true, false) if is_instance_valid(marker) else []
	var drawn := 0
	for m in meshes:
		if (m as MeshInstance3D).is_visible_in_tree():
			drawn += 1
	var screen: Vector2 = cam.unproject_position(marker.global_position) if is_instance_valid(marker) else Vector2.ZERO
	var behind: bool = cam.is_position_behind(marker.global_position) if is_instance_valid(marker) else true
	var view := Vector2(game.hud.size)
	var on_screen: bool = not behind and screen.x >= 0.0 and screen.y >= 0.0 and screen.x <= view.x and screen.y <= view.y
	var near_target := is_instance_valid(marker) and Vector2(marker.global_position.x - opening.current_position().x, marker.global_position.z - opening.current_position().z).length() <= 1.0
	print("GUIDE495 MARKER tag='%s' visible=%s meshes=%d/%d at=(%.2f,%.2f,%.2f) screen=%s on_screen=%s behind=%s over_beam=%s" % [
		tag, str(marker_ok), drawn, meshes.size(), marker.global_position.x if is_instance_valid(marker) else 0.0,
		marker.global_position.y if is_instance_valid(marker) else 0.0, marker.global_position.z if is_instance_valid(marker) else 0.0,
		str(screen.round()), str(on_screen), str(behind), str(near_target)])
	_check(marker_ok and drawn >= 3, "%s: the floating marker is visible with halo and shaft meshes (%d/%d)" % [tag, drawn, meshes.size()])
	_check(on_screen, "%s: the first sunbeam marker projects on screen from the child's view (%s)" % [tag, str(screen.round())])
	_check(near_target, "%s: the marker sits over the current sunbeam" % tag)
	return {"on_screen": on_screen, "screen": screen}


## 636: read the line the game shows for the active input device instead of
## keeping a stale copy of the sentence here. The game owns the words and the
## device transform (WASD/Mouse/Q: -> stick/B: on a pad); the guard checks that
## the line on screen is that line and that it names the first action.
func opening_line_guard() -> String:
	return game.hud._device_words(game.opening.guide_intro_line())


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.8)
	_ensure_playing()
	await _seconds(0.4)
	_ensure_playing()
	var hud = game.hud
	var view := Vector2(hud.size)
	print("GUIDE495 VIEW window=%s hud=%s quality=%s" % [str(root.size), str(view.round()), str(hud.quality)])
	_check(game.island.id == "meadow", "the child loads into Sunbeam Meadow")
	_check(not game.progress.opening_ready() and game.progress.sunbeam_count() == 0, "fresh save starts with 0 of 3 sunbeams lit")
	await _snapshot("load-in")
	# The objective card must be present on the load-in frame, in the HUD's own
	# guide style, with readable text sizes and a non-empty objective.
	var card: Rect2 = hud.guide_card_rect
	_check(hud.guide_active and hud.guide_title == "Sunbeam Meadow", "load-in: guide card is drawn ('%s')" % hud.guide_title)
	_check(not hud.guide_objective.is_empty() and hud.guide_objective.contains("Mossy Puff"), "load-in: objective line is present and names the first step ('%s')" % hud.guide_objective)
	_check(hud.guide_step == "☀ 0 of 3 sunbeams lit", "load-in: step counter starts at the right value ('%s')" % hud.guide_step)
	_check(hud.guide_prompt.contains("Move") and hud.guide_prompt.contains("Look") and hud.guide_prompt.contains("Q"), "load-in: small prompt tells what to press ('%s')" % hud.guide_prompt)
	_check(card.size.x > 200.0 and card.size.y >= 100.0 and _view_rect(view).encloses(card), "load-in: card is readable at %s (%.0fx%.0f px, title/objective/step >= 18 px)" % [str(view.round()), card.size.x, card.size.y])
	# Speech ordering: the existing lantern/story lines own the caption band at
	# load-in; the new one-time controls hint must wait behind them.
	var busy: bool = game.voice.playing or not game.line_queue.is_empty() or not game.queued_recording.is_empty()
	print("GUIDE495 SPEECH load-in busy=%s voice_playing=%s caption_card=%s hint_text='%s' pending=%s intro='%s'" % [
		str(busy), str(game.voice.playing), str(hud.caption_card.visible), hud.hint_text, str(game.first_guide_hint_pending), str(game.opening.intro_line())])
	_check(busy and game.first_guide_hint_pending and not hud.hint_text.begins_with("Move with WASD"), "load-in: the new controls line waits behind the lantern/Moss speech instead of talking over it")
	# Marker, arrow and layout at the real load-in.
	var m: Dictionary = _marker_checks("load-in")
	var a: Dictionary = _arrow_checks("load-in", "Free Mossy Puff from the sleepy vines", "☀ 0 of 3 sunbeams lit")
	_check(hud.guide_arrow_target_screen.distance_to(a.screen) <= 2.0, "load-in: the HUD edge arrow reads the same marker target as the guard (screen delta %.2f px)" % hud.guide_arrow_target_screen.distance_to(a.screen))
	_check(m.on_screen or hud.guide_arrow_visible, "load-in: the marker is on screen or the edge arrow points to it")
	# Layout checks at the actual window canvas (a 1280x720 window is the
	# project's 1152x648 canvas with expand) and at a 960x540 handheld canvas.
	_guide_layout_checks("1280x720 window canvas", view, explorer.touch_mode, a.dir)
	_guide_layout_checks("handheld 960x540", Vector2(960.0, 540.0), true, a.dir)
	await _capture("495-load-in-objective-marker")

	# The one-time controls line must arrive only after the existing lantern and
	# Moss/story speech has finished, then the small prompt stays readable.
	var quiet_wait := 0.0
	while game._speech_busy() and quiet_wait < 45.0:
		await _seconds(0.25)
		quiet_wait += 0.25
	await _frames(6)
	await RenderingServer.frame_post_draw
	print("GUIDE495 HINT wait_s=%.2f speech_busy=%s hint_text='%s' caption_card=%s prompt='%s' story_flag=%s" % [
		quiet_wait, str(game._speech_busy()), hud.hint_text, str(hud.caption_card.visible), hud.guide_prompt, str(game.progress.story.get("first-guide-intro", false))])
	_check(not game._speech_busy(), "the existing load-in speech finishes instead of being cut or looped (quiet after %.2f s)" % quiet_wait)
	_check(hud.hint_text == opening_line_guard(), "after the lantern/Moss speech is quiet, the one-time controls line shows: '%s' (got '%s')" % [opening_line_guard(), hud.hint_text])
	_check(hud.hint_text.contains("vines") and hud.hint_text.contains("Q:"), "the one-time controls line names step 0's real action and key ('%s')" % hud.hint_text)
	var pad_was: bool = hud.pad_active
	hud.pad_active = true
	var pad_intro: String = hud._device_words(game.opening.guide_intro_line())
	hud.pad_active = pad_was
	_check(pad_intro.contains("Left stick") and pad_intro.contains("B:") and not pad_intro.contains("WASD") and not pad_intro.contains("Q:"), "the pad reads the one-time controls line in pad words ('%s')" % pad_intro)
	_check(hud.guide_active and not hud.guide_prompt.is_empty(), "the small guide prompt stays on screen after the one-time line")

	# --- First sunbeam: free the vines, then collect through the real path. ---
	var opening = game.opening
	opening.rescue_ready = true
	opening._update_marker()
	await _frames(2)
	opening.collect("meadow-sunbeam-mossy")
	await _frames(6)
	await _snapshot("after-first")
	var a1: Dictionary = _arrow_checks("after-first", "Catch the floating sunbeam", "☀ 1 of 3 sunbeams lit")
	_guide_layout_checks("after-first handheld 960x540", Vector2(960.0, 540.0), true, a1.dir)
	await _seconds(0.5)
	await _capture("495-after-first-sunbeam")

	# --- Second sunbeam. ---
	opening.collect("meadow-sunbeam-trail")
	await _frames(6)
	await _snapshot("after-second")
	var a2: Dictionary = _arrow_checks("after-second", "Look up and zap the golden bud", "☀ 2 of 3 sunbeams lit")
	_guide_layout_checks("after-second handheld 960x540", Vector2(960.0, 540.0), true, a2.dir)

	# --- Before the third: the arches must still be locked. ---
	var grove: Node3D = null
	var words: Node3D = null
	for p in game.island.portals:
		if String(p.get_meta("destination", "")) == "grove":
			grove = p
		elif String(p.get_meta("destination", "")) == "words":
			words = p
	var grove_locked_before := grove != null and bool(grove.get_meta("locked", true))
	var words_locked_before := words != null and bool(words.get_meta("locked", true))
	print("GUIDE495 ARCH before-third grove_locked=%s words_locked=%s opening_ready=%s" % [str(grove_locked_before), str(words_locked_before), str(game.progress.opening_ready())])
	_check(grove_locked_before and words_locked_before and not game.progress.opening_ready(), "before the third sunbeam, the land arches are still locked")

	# --- Third sunbeam: lands open, guide points at the Grove arch. ---
	opening.collect("meadow-sunbeam-root")
	await _frames(8)
	await _snapshot("after-third")
	var grove_locked_after := grove != null and bool(grove.get_meta("locked", true))
	var words_locked_after := words != null and bool(words.get_meta("locked", true))
	var grove_target: Vector3 = game._guide_to_arch("grove") + Vector3.UP * 2.0
	var target_dist: float = hud.guide_target.distance_to(grove_target)
	print("GUIDE495 ARCH after-third opening_ready=%s grove_locked=%s words_locked=%s grove_thicket=%s words_thicket=%s target_dist_to_grove=%.2f" % [
		str(game.progress.opening_ready()), str(grove_locked_after), str(words_locked_after),
		str(grove != null and is_instance_valid(grove.get_meta("thicket"))), str(words != null and is_instance_valid(words.get_meta("thicket"))), target_dist])
	var a3: Dictionary = _arrow_checks("after-third", "The lands are open! Follow an arch", "☀ 3 of 3 sunbeams lit")
	_check(game.progress.opening_ready() and not grove_locked_after and not words_locked_after, "after the third sunbeam, the land arches open")
	_check(target_dist <= 0.5, "after the third sunbeam, the edge arrow moves to the first land arch (Grove, %.2f m from target)" % target_dist)
	_check(a3.dist > 0.0 and a3.on_screen, "after the third sunbeam, the Grove arch is in view from the load-in")
	_guide_layout_checks("after-third handheld 960x540", Vector2(960.0, 540.0), true, a3.dir)
	# The lands-open line arrives once the third-sunbeam / Grove speech is quiet.
	var lands_wait := 0.0
	while game._speech_busy() and lands_wait < 25.0:
		await _seconds(0.25)
		lands_wait += 0.25
	await _frames(6)
	await RenderingServer.frame_post_draw
	print("GUIDE495 LANDS_LINE wait_s=%.2f speech_busy=%s hint_text='%s' caption='%s' objective='%s' prompt='%s'" % [
		lands_wait, str(game._speech_busy()), hud.hint_text, hud.caption.text, hud.guide_objective, hud.guide_prompt])
	_check(hud.hint_text == game.opening.lands_open_line(), "after the third sunbeam speech is quiet, the lands-open line shows: '%s' (got '%s')" % [game.opening.lands_open_line(), hud.hint_text])
	_check(hud.guide_objective.contains("lands are open") and hud.guide_step == "☀ 3 of 3 sunbeams lit", "the guide card still says the lands are open and 3 of 3 after the line")
	await _capture("495-after-third-lands-open")
	print("GUIDE495 DONE view=%s checks=%d failures=%d" % [str(view.round()), checks, errors])
	_complete()
