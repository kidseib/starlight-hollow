extends "res://tools/qa/qa_base.gd"

## Piece 232: a caption timer with no caption on screen must not hold the prompt.
##
## The HUD drew the prompt only while `caption_time <= 0`, so any line that set
## the timer and did not paint a card (captions switched off in the comfort
## settings is the real child-facing case, and the one piece 231 measured) kept
## every prompt in the game off the screen for the whole timer.
##
## What this measures, at the Meadow bundle stand and with a visible caption:
##   A. blocked case - prompt text set, timer running, no card, prompt not drawn;
##   B. the opposite case - a card really on screen still holds the prompt down;
##   C. after the card goes - the prompt is drawn again;
##   D. `SpeechPolicy.waiting()` against the literal it replaced, three shapes.
##
## Drawing is measured in pixels, not by reading the condition: the same frame is
## grabbed twice, once with the world's own prompt and once with the prompt
## cleared, and the badge's rectangle is compared. A frozen world keeps
## `_update_prompt` from writing the text back between the two grabs.
##
##   <godot> --path godot --resolution 1920x1080 --audio-driver Dummy \
##     --qa-no-focus-pause --script res://tools/qa/qa_232_prompt.gd -- <out>

const STAND_2M := Vector3(-6.50, 0.0, 28.40)
## A painted badge changes about 21,000 pixels inside its rectangle; two frames
## of the same frozen world differ on fewer than 60. Anything over this is the
## badge, anything under it is the frame's own variance.
const DRAWN_MIN := 200

## Whether a caption card was on screen on the frame the still was saved from.
var still_card := true
## The line 229's own still was taken under: a long real story line, so the timer
## is well over 3 s when the state is read.
const LINE := "One sunbeam! Mossy Puff sneezed it out. Two more to find!"


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _wait_control()
	_ensure_playing()
	game.progress.story["opening-lantern-ask"] = false
	game.progress.story["star-lantern-lit"] = true
	game.progress.story["star-wick"] = true
	game.progress.write()
	await _seconds(0.4)
	var bundle: Node3D = game.bundle
	_check(is_instance_valid(bundle), "The bundle exists")
	if not is_instance_valid(bundle):
		return
	await _stand(STAND_2M, bundle.global_position + Vector3(0.0, 0.22, 0.0))
	await _drain()

	# A. The blocked case. Captions are off, which is a comfort setting a child
	# can reach and the state piece 231's run was in: `say()` still starts the
	# timer and the voice still plays, but no card can be up.
	game.hud.captions_enabled = false
	game.hud.say(LINE, 3.0)
	await _frames(3)
	_state("blocked")
	_check(not str(game.hud.prompt_text).is_empty(), "A: the bundle still offers its line")
	_check(float(game.hud.caption_time) > 0.0, "A: a caption timer is running")
	_check(not game.hud.caption_card.visible, "A: no caption card is on screen")
	var blocked_px: int = await _prompt_pixels()
	print("S232_DRAW tag=blocked caption_time=%.2f card=%s px=%d drawn=%s" % [
		float(game.hud.caption_time), str(game.hud.caption_card.visible), blocked_px,
		str(blocked_px > DRAWN_MIN),
	])
	_check(blocked_px > DRAWN_MIN, "A: the prompt is drawn while no caption is on screen (%d px)" % blocked_px)
	# It must still be down a second later: the timer is not what holds it.
	await _seconds(0.5)
	_check(float(game.hud.caption_time) > 0.0, "A: the timer is still running after half a second")
	var blocked_later: int = await _prompt_pixels()
	print("S232_DRAW tag=blocked_later caption_time=%.2f card=%s px=%d drawn=%s" % [
		float(game.hud.caption_time), str(game.hud.caption_card.visible), blocked_later,
		str(blocked_later > DRAWN_MIN),
	])
	_check(blocked_later > DRAWN_MIN, "A: the prompt is still drawn half a second into the timer (%d px)" % blocked_later)

	# B. The opposite case. Captions on, the same line: the card is up, and the
	# prompt stays down exactly as it did before the change.
	game.hud.captions_enabled = true
	game.hud.caption_time = 0.0
	game.hud.say(LINE, 3.0)
	await _frames(3)
	_state("card_up")
	_check(game.hud.caption_card.visible, "B: the caption card is on screen")
	_check(not str(game.hud.prompt_text).is_empty(), "B: the bundle still offers its line")
	var card_px: int = await _prompt_pixels()
	print("S232_DRAW tag=card_up caption_time=%.2f card=%s px=%d drawn=%s" % [
		float(game.hud.caption_time), str(game.hud.caption_card.visible), card_px,
		str(card_px > DRAWN_MIN),
	])
	_check(card_px <= DRAWN_MIN, "B: a visible caption still holds the prompt down (%d px)" % card_px)

	# C. The card goes when the timer ends, and the prompt comes back.
	game.hud.advance_caption()
	await _until_no_card(600)
	_state("drained")
	_check(not game.hud.caption_card.visible, "C: the card is gone once the line is over")
	var drained_px: int = await _prompt_pixels()
	print("S232_DRAW tag=drained caption_time=%.2f card=%s px=%d drawn=%s" % [
		float(game.hud.caption_time), str(game.hud.caption_card.visible), drained_px,
		str(drained_px > DRAWN_MIN),
	])
	_check(drained_px > DRAWN_MIN, "C: the prompt is drawn again once the card is gone (%d px)" % drained_px)
	# The still 229 captioned as "the prompt line up", taken at the same stand and
	# the same resolution, with the prompt actually painted this time.
	var still_px: int = await _prompt_pixels("229-thing-2m-prompt")
	_check(still_px > DRAWN_MIN, "C: the retaken still has the prompt painted (%d px)" % still_px)
	_check(not still_card, "C: the frame the still was taken on had no card")
	_state("still")

	# D. `waiting()` must return the array the old literal returned, for every
	# shape: two slots, three slots carrying WAIT, three slots carrying FORCE.
	_shape_case("two", ["opening-lantern-next", "I wonder who lit the other return lanterns. Let's go find them."])
	_shape_case("wait", ["opening-lantern-next", "I wonder who lit the other return lanterns. Let's go find them.", true])
	_shape_case("must", ["secret-meadow-kettle", "The kettle sings when the moon comes up.", "must"])
	_shape_case("empty_caption", ["", ""])


func _state(tag: String) -> void:
	print("S232_STATE tag=%s prompt='%s' caption_time=%.2f card=%s enabled=%s active=%s hud=%s caption='%s'" % [
		tag, str(game.hud.prompt_text), float(game.hud.caption_time),
		str(game.hud.caption_card.visible), str(game.hud.captions_enabled),
		str(explorer.active), str(game.hud.size), str(game.hud.caption.text).left(48),
	])


## Pixels the prompt badge puts on screen: the frame with the world's own prompt
## against the same frame with the prompt cleared, over the badge's rectangle.
##
## Time is stopped for the two grabs (`Engine.time_scale = 0`), so the grass, the
## water and every shader that reads `TIME` hold the same pose and the only thing
## that can differ is the badge. The first number printed is the noise floor: the
## same two grabs with the prompt left alone, which must be 0 for the rest to
## mean anything.
func _prompt_pixels(shot := "") -> int:
	# A frame first: the previous measurement leaves the HUD's prompt cleared, and
	# the world writes it back in its own `_process`. Reading the field too early
	# measured two identical frames with no prompt in either.
	await _frames(1)
	var kept: String = str(game.hud.prompt_text)
	var noise: int = await _freeze_diff(kept, kept)
	var differing: int = await _freeze_diff(kept, "", shot)
	game.hud.set_prompt(kept)
	print("S232_FLOOR px=%d drawn_min=%d kept='%s'" % [noise, DRAWN_MIN, kept])
	return differing


func _freeze_diff(before: String, after: String, shot := "") -> int:
	Engine.time_scale = 0.0
	game.set_process(false)
	await _frames(2)
	game.hud.set_prompt(before)
	game.hud.queue_redraw()
	var a: Image = await _grab()
	# The still is this frame - the one the count is read from - so a line that
	# starts a moment later cannot slip under the shot.
	if not shot.is_empty() and a != null:
		still_card = game.hud.caption_card.visible
		a.save_png(out_dir.path_join(shot + ".png"))
		print("S232_SHOT name=%s size=%s card=%s caption_time=%.2f" % [
			shot, str(a.get_size()), str(still_card), float(game.hud.caption_time),
		])
	game.hud.set_prompt(after)
	game.hud.queue_redraw()
	var b: Image = await _grab()
	game.set_process(true)
	Engine.time_scale = 1.0
	if a == null or b == null or a.get_size() != b.get_size():
		return -1
	# The HUD is laid out at the game viewport's size and the window frame is
	# larger, so the badge rectangle is mapped through the same ratio before it is
	# read. Reading HUD coordinates in image space measured grass, not the badge.
	var box: Rect2i = _badge_box(a)
	var differing := 0
	for y in range(box.position.y, min(box.end.y, a.get_height())):
		for x in range(box.position.x, min(box.end.x, a.get_width())):
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				differing += 1
	return differing


## Where `_draw` puts the badge: centred, 76 px up from the bottom of the HUD,
## 38 tall - mapped from HUD space into the pixels of the frame that was grabbed.
func _badge_box(frame: Image) -> Rect2i:
	var hud_size: Vector2 = game.hud.size
	var ratio: Vector2 = Vector2(frame.get_size()) / hud_size
	var centre := Vector2(hud_size.x * 0.5, hud_size.y - 76.0) * ratio
	var half := Vector2(460.0, 26.0) * ratio
	return Rect2i(int(centre.x - half.x), int(centre.y - half.y), int(half.x * 2.0), int(half.y * 2.0))


func _grab() -> Image:
	for i in 3:
		await RenderingServer.frame_post_draw
	return root.get_texture().get_image()





## A caption that is up must reach its own end before the prompt is read: the
## Meadow can follow one line with a short one, and the still is only honest on a
## frame with no card at all.
func _until_no_card(limit: int) -> void:
	var waited := 0
	while game.hud.caption_card.visible and waited < limit:
		await _frames(1)
		waited += 1
	print("S232_NO_CARD waited=%d caption_time=%.2f card=%s" % [
		waited, float(game.hud.caption_time), str(game.hud.caption_card.visible),
	])
	await _frames(3)


func _shape_case(label: String, line: Array) -> void:
	var old: Array = [line[0], line[1], true]
	var got: Array = SpeechPolicy.waiting(line)
	var same: bool = got.size() == old.size()
	if same:
		for i in old.size():
			if got[i] != old[i] or typeof(got[i]) != typeof(old[i]):
				same = false
	print("S232_WAIT shape=%s slots=%d out=%s old=%s equal=%s" % [
		label, got.size(), str(got), str(old), str(same),
	])
	_check(same, "D: waiting(%s) is the literal it replaced (%s)" % [label, str(got)])


func _drain() -> void:
	var guard := 0
	while float(game.hud.caption_time) > 0.0 and guard < 900:
		await _frames(1)
		guard += 1
	await _frames(4)


func _stand(at: Vector3, look: Vector3) -> void:
	var spot := at
	spot.y = float(game.world.height_at(at.x, at.z)) + 0.12
	explorer.global_position = spot
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(look)
	await _seconds(0.6)
	await _frames(6)
