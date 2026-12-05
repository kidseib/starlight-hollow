extends SceneTree

## The Falls argument is remembered per save, not per visit. That only works if
## its flag survives the loader's whitelist, which drops every story key the
## game did not author. Without this check the regression shows up as a child
## hearing the same five lines on every trip to the mill.

var errors := 0
var base := "user://story-flags-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var content := AdventureContent.new()
	var save := AdventureSave.new(content, base)
	_check(not save.story.has("wick-honey"), "A new save has not heard the argument")
	save.story["wick-honey"] = true
	save.write()
	var reloaded := AdventureSave.new(content, base)
	_check(reloaded.story.has("wick-honey"), "The argument is remembered after a reload")
	_check(bool(reloaded.story.get("wick-honey", false)), "The remembered flag is still true")

	# A save file can contain anything at all. The loader must keep only keys the
	# game authored, or a damaged file grows a story nobody wrote.
	var hostile := base + "-hostile"
	var file := FileAccess.open("%s-1.json" % hostile, FileAccess.WRITE)
	_check(file != null, "The hostile save could be written")
	if file != null:
		file.store_string(JSON.stringify({
			"version": 1, "revision": 9, "zone": "falls",
			"story": ["wick-honey", "invented-by-a-child"],
		}))
		file.close()
	var recovered := AdventureSave.new(content, hostile)
	_check(recovered.story.has("wick-honey"), "A damaged save keeps the known flag")
	_check(not recovered.story.has("invented-by-a-child"), "A damaged save cannot invent a story flag")

	_remove(base)
	_remove(hostile)
	print("Story flags smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _remove(path: String) -> void:
	for slot in 2:
		var file := "%s-%d.json" % [path, slot]
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file))


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error(message)
