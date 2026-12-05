extends SceneTree

var errors := 0
var catalog: AdventureContent


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	catalog = AdventureContent.new()
	var directory := DirAccess.open("res://assets/adventure_voice")
	_check(directory != null, "Voice directory opens")
	var files: Array[String] = []
	if directory:
		directory.list_dir_begin()
		var name := directory.get_next()
		while name != "":
			if name.ends_with(".ogg"):
				files.append(name)
			name = directory.get_next()
		directory.list_dir_end()
	_check(files.size() >= 500, "At least 500 shipped voice clips are present (%d)" % files.size())
	var shortest := 999.0
	var silent := 0
	for file in files:
		var stream: AudioStream = load("res://assets/adventure_voice/" + file)
		if stream == null:
			silent += 1
			continue
		shortest = minf(shortest, stream.get_length())
		if stream.get_length() <= 0.04:
			silent += 1
	_check(silent == 0, "Every shipped voice clip decodes to audio (%d silent)" % silent)
	_check(shortest >= 0.04, "Shortest shipped clip is audible (%.2fs)" % shortest)
	var referenced := {}
	_collect_pairs(catalog.lines, referenced)
	_collect_pairs(catalog.zones, referenced)
	_collect_pairs(catalog.hub, referenced)
	_collect_pairs(catalog.garden, referenced)
	_collect_pairs(catalog.sun_clock, referenced)
	_collect_pairs(catalog.sky_writer, referenced)
	_collect_pairs(catalog.hours, referenced)
	_collect_pairs(catalog.hour_hint, referenced)
	var missing := 0
	for id: String in referenced:
		if not FileAccess.file_exists("res://assets/adventure_voice/%s.ogg" % id):
			missing += 1
	_check(missing == 0, "Every referenced line has a shipped clip (%d missing)" % missing)
	print("Voice library: %d files, %d referenced ids, shortest %.2fs" % [files.size(), referenced.size(), shortest])
	quit(1 if errors else 0)


func _collect_pairs(value, out: Dictionary) -> void:
	if value is Array:
		if value.size() == 2 and value[0] is String and value[1] is String:
			if FileAccess.file_exists("res://assets/adventure_voice/%s.ogg" % value[0]):
				out[value[0]] = value[1]
		for item in value:
			_collect_pairs(item, out)
	elif value is Dictionary:
		for key in value:
			_collect_pairs(value[key], out)


func _check(condition: bool, description: String) -> void:
	if not condition:
		errors += 1
		push_error(description)
	else:
		print("PASS: ", description)
