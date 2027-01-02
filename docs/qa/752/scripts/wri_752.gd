extends SceneTree
## Piece 752: writer child for the corrupt-save test. Writes the save in a loop
## (one more known story id each revision) and logs every completed write.
## Flags: --qa-752-writer=<base> --qa-752-log=<path>

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var base := ""
	var log_path := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--qa-752-writer="):
			base = arg.get_slice("=", 1)
		elif arg.begins_with("--qa-752-log="):
			log_path = arg.get_slice("=", 1)
	DirAccess.make_dir_recursive_absolute(base.get_base_dir())
	var catalog := AdventureContent.new()
	var ids: Array = ["roll-grove"]
	for zone_id: String in catalog.zones:
		ids.append("lantern-" + zone_id)
	for zone_id: String in catalog.zones:
		ids.append("leave-" + zone_id)
	var save := AdventureSave.new(catalog, base)
	save.solved[catalog.zones["grove"].stations[0].id] = true
	var logf := FileAccess.open(log_path, FileAccess.WRITE)
	var rev := 0
	while true:
		if rev < ids.size():
			save.story[ids[rev]] = true
		save.write()
		if save.checkpoint == rev:
			OS.delay_msec(2)
			continue
		rev = save.checkpoint
		if logf != null:
			logf.seek_end()
			logf.store_line("done rev=%d story=%d solved=%d" % [rev, save.story.size(), save.solved.size()])
			logf.flush()
		OS.delay_msec(1)
