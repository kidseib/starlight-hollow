extends "res://tools/qa/qa_base.gd"

## 289: the nine build stills, shot from the stands 288 framed, by the build's own
## script — `world/qa_170_build.gd`, the same code the sealed EXE runs when the
## pack is built. The script is driven here with `driven = true`, so it does not
## start on its own and does not quit the tree, and no build is cut.
##
##   qa.ps1 -Out build/qa/289/stills -Scenario tools/qa/qa_289_stills.gd
##
## `boot_with_play()` is false: the build script finishes the cold open and begins
## play itself, the way it does inside the exported game.

var build: Node


func boot_with_play() -> bool:
	return false


func _scenario() -> void:
	build = load("res://world/qa_170_build.gd").new()
	build.name = "QaBuild170"
	build.driven = true
	build.game = game
	build.out_dir = out_dir
	game.add_child(build)
	await _seconds(0.6)
	await build._run()
	print("BUILD289 window=%s engine=%s version=%s stills=%d checks=%d failures=%d" % [
		str(DisplayServer.window_get_size()), Engine.get_version_info().string,
		str(ProjectSettings.get_setting("application/config/version", "")),
		build.stills.size(), int(build.checks), int(build.failures),
	])
	_check(build.stills.size() == 9, "the build script wrote nine stills (%d)" % build.stills.size())
	_check(int(build.failures) == 0, "the build script's own checks pass (%d check(s), %d failure(s))" % [
		int(build.checks), int(build.failures),
	])
