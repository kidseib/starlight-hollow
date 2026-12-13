extends "res://tools/qa/qa_base.gd"

## Piece 229: one small thing in the Meadow that a tap cannot take and a held hand
## can, with the real code path and the real save.
##
## What it drives, in order:
##   1. while the opening arc still owns the hand, standing on the bundle and
##      holding the interact button gives nothing and shows no prompt;
##   2. with the lantern lit, the same stand shows one short hold line;
##   3. one tap gives nothing, and half a hold gives nothing;
##   4. a full hold lifts it, the fun layer's own pickup answer runs, the prompt
##      clears and the prop leaves the ground;
##   5. the flag is in the save in memory and on disk;
##   6. a second visit in the same save finds empty ground;
##   7. a separate process on the same save (STARLIGHT_QA_RESUME=1) finds the same.
##
## Stills, from the child's third-person camera: the thing at 8 m, at 2 m with the
## prompt up, the same stand mid-hold, and the ground after it is lifted.
##
##   <godot> --path godot --resolution 1920x1080 --audio-driver Dummy \
##     --qa-no-focus-pause --script res://tools/qa/qa_229_bundle.gd -- <out>

const FLAG := "meadow-bundle-open"
const STAND_8M := Vector3(-6.40, 0.0, 34.40)
const STAND_2M := Vector3(-6.50, 0.0, 28.40)

var tag := "run"
var bundle: Node3D
var fun_before := 0


func _scenario() -> void:
	tag = OS.get_environment("STARLIGHT_QA_TAG")
	if tag.is_empty():
		tag = "run"
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _wait_control()
	_ensure_playing()
	print("P229_SAVE base=%s tag=%s" % [str(game.save_base), tag])
	if OS.get_environment("STARLIGHT_QA_RESUME") == "1":
		await _resume_check()
		return
	bundle = game.bundle
	if not is_instance_valid(bundle):
		_check(false, "The Meadow builds the dropped bundle")
		return
	var in_group := root.get_tree().get_nodes_in_group("meadow_bundle").size()
	_check(in_group == 1, "Exactly one bundle stands in the Meadow (%d in the group)" % in_group)
	print("P229_PLACE at=%s tag=%s" % [str(bundle.global_position.round()), tag])
	# A. The opening owns the hand: the same stand, the same hold, nothing.
	game.progress.story["opening-lantern-ask"] = true
	game.progress.story.erase("star-lantern-lit")
	game.progress.write()
	await _seconds(0.3)
	var gated := bool(game._opening_arc())
	await _stand(STAND_2M, _bundle_eye())
	_check(gated, "The opening arc is armed for the first check")
	_check(game.hud.prompt_text == "", "During the opening the bundle shows no prompt (got '%s')" % game.hud.prompt_text)
	await _hold(KEY_E, 1.3)
	await _seconds(0.2)
	_check(not bool(bundle.taken), "During the opening a held button does not lift it")
	print("P229_GATE opening=%s prompt='%s' taken=%s" % [str(gated), game.hud.prompt_text, str(bundle.taken)])

	# B. A returning child: the lantern is lit, so the Meadow's hand is free.
	game.progress.story["opening-lantern-ask"] = false
	game.progress.story["star-lantern-lit"] = true
	game.progress.story["star-wick"] = true
	game.progress.write()
	await _seconds(0.3)
	_check(not bool(game._opening_arc()), "With the lantern lit the opening no longer owns the hand")
	fun_before = _fun_feedback()

	# C. The thing at 8 m, from the boots of the child.
	await _stand(STAND_8M, _bundle_eye())
	await _capture("229-thing-8m-%s" % tag)
	_report_size("8m")

	# D. Stand on it. The prompt is up; a tap and half a hold are not enough.
	await _stand(STAND_2M, _bundle_eye())
	var prompt: String = str(game.hud.prompt_text)
	print("P229_STAND gap=%.2f m prompt='%s'" % [explorer.global_position.distance_to(bundle.global_position), prompt])
	_check(prompt.contains("Hold"), "Standing beside it, the HUD asks for a hold ('%s')" % prompt)
	_check(prompt.split(" ").size() <= 12, "The line stays under twelve words (%d)" % prompt.split(" ").size())
	await _capture("229-thing-2m-%s" % tag)
	await _tap(KEY_E)
	await _seconds(0.25)
	await _tap(KEY_E)
	await _seconds(0.25)
	var hold_after_taps := float(bundle.get("hold"))
	_check(not bool(bundle.taken), "Two taps do not lift it (hold fell to %.2f)" % hold_after_taps)
	# Half a hold: the charge climbs and falls back, and nothing is taken. The
	# still is taken inside the hold, with a direct frame grab, because a capture
	# that waits half a second would finish the hold it is meant to photograph.
	await _key(KEY_E, true)
	await _seconds(0.45)
	var hold_mid := float(bundle.get("hold"))
	await _quick_shot("229-holding-%s" % tag)
	await _key(KEY_E, false)
	await _seconds(0.55)
	var hold_after := float(bundle.get("hold"))
	_check(not bool(bundle.taken), "Half a hold does not lift it (charge %.2f, then %.2f)" % [hold_mid, hold_after])
	_check(hold_after < 0.3, "The charge falls back when the hand leaves (%.2f)" % hold_after)
	print("P229_CHARGE mid=%.2f after_release=%.2f" % [hold_mid, hold_after])

	# E. The full hold.
	await _key(KEY_E, true)
	await _seconds(1.3)
	await _key(KEY_E, false)
	await _seconds(0.45)
	_check(bool(bundle.taken), "A held hand lifts it")
	var answered := _fun_feedback() - fun_before
	_check(answered >= 1, "The lift runs the fun layer's own pickup answer (%d)" % answered)
	_check(game.hud.prompt_text == "", "The prompt clears once it is lifted ('%s')" % game.hud.prompt_text)
	_check(not bool(bundle.visible), "The bundle leaves the ground")
	await _capture("229-gone-%s" % tag)

	# F. The save, in memory and on disk.
	var kept := bool(game.progress.story.get(FLAG, false))
	_check(kept, "The save holds the bundle as lifted")
	var on_disk := _disk_has_flag(FLAG)
	_check(on_disk, "The save file on disk holds %s" % FLAG)
	print("P229_SAVE memory=%s disk=%s base=%s" % [str(kept), str(on_disk), str(game.progress.base)])

	# G. A second visit in the same save: leave the Meadow and come back.
	var left := await _go("grove")
	_check(left, "The child leaves the Meadow for the Grove")
	var back := await _go("meadow")
	_check(back, "The child comes back to the Meadow")
	await _seconds(0.4)
	await _stand(STAND_2M, _bundle_eye())
	await _capture("229-return-%s" % tag)
	var still_gone: bool = not bool(bundle.visible) and str(game.hud.prompt_text) == ""
	_check(still_gone, "On the second visit the ground is empty and no prompt shows")
	print("P229_RETURN visible=%s prompt='%s' zone=%s" % [str(bundle.visible), game.hud.prompt_text, game.island.id])

	# H. A separate process reads the same save (STARLIGHT_QA_RESUME=1).
	print("P229_DONE tag=%s" % tag)


## Second boot on the save the first run left behind.
func _resume_check() -> void:
	await _seconds(1.0)
	bundle = game.bundle
	if not is_instance_valid(bundle):
		_check(false, "A resumed boot still builds the bundle node")
		return
	_check(bool(game.progress.story.get(FLAG, false)), "A resumed save still holds %s" % FLAG)
	_check(bool(bundle.taken), "A resumed boot arrives with the bundle already lifted")
	await _stand(STAND_2M, _bundle_eye())
	await _capture("229-resumed-%s" % tag)
	_check(not bool(bundle.visible), "A resumed boot finds no bundle on the ground")
	_check(game.hud.prompt_text == "", "A resumed boot shows no prompt for it ('%s')" % game.hud.prompt_text)
	print("P229_RESUME taken=%s visible=%s prompt='%s'" % [str(bundle.taken), str(bundle.visible), game.hud.prompt_text])


func _bundle_eye() -> Vector3:
	if not is_instance_valid(bundle):
		return Vector3.ZERO
	return bundle.global_position + Vector3(0.0, 0.22, 0.0)


## Stand where a child stands: on the ground, feet down, aimed at the thing.
func _stand(at: Vector3, look: Vector3) -> void:
	var spot := at
	spot.y = float(game.world.height_at(at.x, at.z)) + 0.12
	explorer.global_position = spot
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(look)
	await _seconds(0.6)
	await _frames(6)


## How tall the thing is in the child's own frame: the pixel height of its own
## bounds at that distance, so "it reads at 8 m" is a number and not an opinion.
func _report_size(where: String) -> void:
	var camera := explorer.camera
	var low := bundle.global_position + Vector3(0.0, 0.02, 0.0)
	var high := bundle.global_position + Vector3(0.0, 0.68, 0.0)
	var a := camera.unproject_position(low)
	var b := camera.unproject_position(high)
	var rect := camera.get_viewport().get_visible_rect()
	var gap := explorer.global_position.distance_to(bundle.global_position)
	var on_screen: bool = rect.has_point(a) and not camera.is_position_behind(low)
	print("P229_READ where=%s gap=%.2f m px_height=%.1f screen=%s on_screen=%s frame=%s" % [
		where, gap, absf(b.y - a.y), str(a.round()), str(on_screen), str(rect.size),
	])
	_check(on_screen, "The bundle is inside the child's frame from %s" % where)


## A shot taken on the frame it is asked for, without the half-second a full
## capture waits: the only way to photograph a charge that lasts 0.9 s.
func _quick_shot(name: String) -> void:
	_ensure_playing()
	for i in 3:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out_dir.path_join(name + ".png"))


func _fun_feedback() -> int:
	if is_instance_valid(game.island) and game.island.get("fun_pass") != null:
		return int(game.island.fun_pass.feedback_count)
	return 0


## The save slot is written by the game, not by the probe: read the JSON it wrote.
func _disk_has_flag(flag: String) -> bool:
	for slot in 2:
		var path := "%s-%d.json" % [str(game.progress.base), slot]
		var raw := FileAccess.get_file_as_string(path)
		if raw.is_empty():
			continue
		var parser := JSON.new()
		if parser.parse(raw) != OK or not parser.data is Dictionary:
			continue
		var story: Variant = (parser.data as Dictionary).get("story", [])
		if story is Array and (story as Array).has(flag):
			return true
		if story is Dictionary and (story as Dictionary).has(flag):
			return true
	return false
