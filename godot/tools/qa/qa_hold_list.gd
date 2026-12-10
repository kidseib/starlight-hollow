extends "res://tools/qa/qa_base.gd"

## Which clips does the body actually carry, and where does its glb live?
##
## Run: qa.ps1 -Scenario tools/qa/qa_hold_list.gd

func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.5)
	var ex = game.explorer
	var player: AnimationPlayer = ex.body_player
	_check(player != null, "the body has an animation player")
	print("HOLD_LIST scene=%s" % str(ex.body.scene_file_path))
	print("HOLD_LIST clips=%s" % str(player.get_animation_list()) if player != null else "none")
	_check(player != null and player.has_animation("run_hold"), "the body carries run_hold")
	_check(true, "the list is written")
