extends SceneTree
## Piece 752 scratch benchmark 2: journal write parts on this machine. Headless.

func _initialize() -> void:
	call_deferred("_run")

func _stats(tag: String, ms: Array) -> void:
	var sorted := ms.duplicate()
	sorted.sort()
	var total := 0.0
	for v in sorted:
		total += float(v)
	var n := sorted.size()
	print("BENCH752 %s n=%d min=%.3f med=%.3f mean=%.3f max=%.3f ms" % [tag, n, float(sorted[0]), float(sorted[n / 2]), total / float(n), float(sorted[n - 1])])

func _sample(n: int, fn: Callable) -> Array:
	var out: Array = []
	for i in n:
		var t0 := Time.get_ticks_usec()
		fn.call()
		out.append(float(Time.get_ticks_usec() - t0) / 1000.0)
	return out

func _run() -> void:
	var dir := "user://bench752b-%d" % Time.get_ticks_usec()
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir + "/progress-seat.jsonl"
	var line := JSON.stringify({"version": 1, "story": "roll-grove"})
	# 1. open-create cost (cold and warm), then immediate append on the open handle
	var f := FileAccess.open(path, FileAccess.WRITE_READ)
	print("BENCH752 opened=%s err=%d" % [str(f != null), f.get_error() if f != null else -1])
	_stats("append_flush_open_handle", _sample(40, func() -> void:
		f.seek_end()
		f.store_line(line)
		f.flush()))
	_stats("append_noflush_open_handle", _sample(40, func() -> void:
		f.seek_end()
		f.store_line(line)))
	f.close()
	# 2. open existing with READ_WRITE + append + flush + keep open (first-seat model)
	_stats("open_rw_append_flush", _sample(20, func() -> void:
		var g := FileAccess.open(path, FileAccess.READ_WRITE)
		g.seek_end()
		g.store_line(line)
		g.flush()
		g.close()))
	# 3. open create (truncate) + append + flush + close
	_stats("open_write_append_flush_close", _sample(20, func() -> void:
		var g := FileAccess.open(path, FileAccess.WRITE_READ)
		g.store_line(line)
		g.flush()
		g.close()))
	# 4. rename alone
	_stats("rename_only", _sample(20, func() -> void:
		var g := FileAccess.open(path + ".t", FileAccess.WRITE_READ)
		g.store_line(line)
		g.close()
		DirAccess.rename_absolute(path + ".t", path)))
	# 5. remove alone
	_stats("remove_alone", _sample(20, func() -> void:
		var g := FileAccess.open(path + ".r", FileAccess.WRITE_READ)
		g.store_line(line)
		g.close()
		DirAccess.remove_absolute(path + ".r")))
	# 6. read the journal back (load cost)
	var r := FileAccess.get_file_as_string(path)
	print("BENCH752 journal_bytes=%d lines=%d" % [r.length(), r.split("\n", false).size()])
	quit(0)
