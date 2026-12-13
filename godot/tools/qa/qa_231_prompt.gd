extends "res://tools/qa/qa_base.gd"

## Piece 231 audit: does the bundle's hold prompt ever paint?
##
## 229's note captions `229-thing-2m-prompt.png` as "the prompt line up". The
## committed still shows no prompt text, and a fresh run of the same probe does
## not either. This checks the two candidate causes: the HUD hides the prompt
## while a caption is on the channel (`hud.gd:488`), and the control hint owns the
## bottom row (`hud.gd:503`).
##
##   <godot> --path godot --resolution 1920x1080 --audio-driver Dummy \
##     --qa-no-focus-pause --script res://tools/qa/qa_231_prompt.gd -- <out>

const STAND_2M := Vector3(-6.50, 0.0, 28.40)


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
	var spot := STAND_2M
	spot.y = float(game.world.height_at(spot.x, spot.z)) + 0.12
	explorer.global_position = spot
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(bundle.global_position + Vector3(0.0, 0.22, 0.0))
	await _seconds(0.6)
	await _frames(6)
	_report("t0")
	await _capture("231-prompt-t0")
	var guard := 0
	while float(game.hud.caption_time) > 0.0 and guard < 900:
		await _frames(1)
		guard += 1
	await _frames(6)
	_report("drained")
	await _capture("231-prompt-drained")
	print("S231_PROMPT wait_frames=%d" % guard)


func _report(tag: String) -> void:
	print("S231_PROMPT tag=%s prompt='%s' offer=%s caption_time=%.2f card=%s hud=%s touch=%s" % [
		tag, str(game.hud.prompt_text), str(game.bundle.prompt_text()),
		float(game.hud.caption_time), str(game.hud.caption_card.visible),
		str(game.hud.size), str(explorer.touch_mode),
	])
	_check(not str(game.bundle.prompt_text()).is_empty(), "%s: the bundle offers its line" % tag)
