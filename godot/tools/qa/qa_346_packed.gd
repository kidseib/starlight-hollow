extends "res://tools/qa/qa_base.gd"

## 346: the packed 170 framing at the packaged 1920x1050 viewport, driven
## through the same `world/qa_170_build.gd` the sealed build runs.
##
##   qa.ps1 -Out build/qa/346-before-packed -Scenario tools/qa/qa_346_packed.gd
##   qa.ps1 -Out build/qa/346-after-packed  -Scenario tools/qa/qa_346_packed.gd

var build: Node


func boot_with_play() -> bool:
	return false


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1920, 1050))
	root.size = Vector2i(1920, 1050)
	build = load("res://world/qa_170_build.gd").new()
	build.name = "QaBuild170"
	build.driven = true
	build.game = game
	build.out_dir = out_dir
	game.add_child(build)
	await _seconds(0.6)
	await build._run()
	print("BUILD346 window=%s viewport=%s stills=%d checks=%d failures=%d" % [
		str(DisplayServer.window_get_size()), str(root.size),
		build.stills.size(), int(build.checks), int(build.failures),
	])
	_check(build.stills.size() == 9, "the 170 script wrote nine stills (%d)" % build.stills.size())
	_check(int(build.failures) == 0, "the 170 script's own checks pass (%d check(s), %d failure(s))" % [
		int(build.checks), int(build.failures),
	])
