extends SceneTree
## Storage durability checks: corrupt, truncated and hostile save files must never
## crash the game or silently wipe progress, and legacy import must not clobber
## an existing campaign.

var errors := 0
var catalog: AdventureContent


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    catalog = AdventureContent.new()
    await _corrupt_second_slot_recovers()
    await _both_slots_corrupt_start_fresh()
    await _hostile_revisions_are_ignored()
    await _legacy_import_keeps_progress()
    await _settings_round_trip()
    print("Storage recovery smoke: %d failure(s)" % errors)
    quit(1 if errors else 0)


func _make_root() -> String:
    var root := "user://storage-recovery-%d" % Time.get_ticks_usec()
    DirAccess.make_dir_recursive_absolute(root)
    return root


func _solve_zone(save: AdventureSave, zone: String) -> void:
    for lesson: Dictionary in catalog.zones[zone].stations:
        save.solved[lesson.id] = true
    save.stars[zone] = true


func _corrupt_second_slot_recovers() -> void:
    var root := _make_root()
    var save := AdventureSave.new(catalog, root.path_join("progress"))
    _solve_zone(save, "grove")
    save.write()
    _solve_zone(save, "falls")
    save.write()
    var newest := save.checkpoint
    FileAccess.open(root.path_join("progress-0.json"), FileAccess.WRITE).store_string("{\"version\":1,")
    var reloaded := AdventureSave.new(catalog, root.path_join("progress"))
    _check(reloaded.checkpoint > 0 and reloaded.checkpoint <= newest,
        "A truncated slot falls back to the surviving checkpoint")
    _check(reloaded.stars.has("grove"), "Recovery keeps earlier progress instead of wiping it")


func _both_slots_corrupt_start_fresh() -> void:
    var root := _make_root()
    FileAccess.open(root.path_join("progress-0.json"), FileAccess.WRITE).store_string("not json at all")
    FileAccess.open(root.path_join("progress-1.json"), FileAccess.WRITE).store_string("[1,2,3]")
    var save := AdventureSave.new(catalog, root.path_join("progress"))
    _check(save.checkpoint == 0, "Unreadable saves start a clean campaign")
    _check(save.stars.is_empty(), "Unreadable saves do not invent stars")
    _solve_zone(save, "grove")
    save.write()
    _check(save.checkpoint == 1, "The game can save again over a corrupt install")
    var reloaded := AdventureSave.new(catalog, root.path_join("progress"))
    _check(reloaded.stars.has("grove"), "The repaired save is readable next run")


func _hostile_revisions_are_ignored() -> void:
    var root := _make_root()
    var cases := {
        "0": "{\"version\":1,\"revision\":\"99\",\"stars\":[\"grove\"]}",
        "1": "{\"version\":1,\"revision\":999999999,\"stars\":[\"grove\"]}",
    }
    for slot: String in cases:
        FileAccess.open(root.path_join("progress-%s.json" % slot), FileAccess.WRITE).store_string(cases[slot])
    var save := AdventureSave.new(catalog, root.path_join("progress"))
    _check(save.checkpoint == 0 and save.stars.is_empty(), "String and out-of-range revisions are rejected")


func _legacy_import_keeps_progress() -> void:
    var root := _make_root()
    var save := AdventureSave.new(catalog, root.path_join("progress"))
    save.stars["grove"] = true
    save.solved[catalog.zones["grove"].stations[0].id] = true
    save.write()
    var solved_before := save.solved.size()
    var payload := JSON.stringify({"solved": [catalog.zones["falls"].stations[0].id], "sparkles": 12})
    var code := "SH1." + AdventureSave._legacy_checksum(payload) + "." + Marshalls.utf8_to_base64(payload).replace("+", "-").replace("/", "_")
    _check(save.import_legacy(code), "A well formed legacy code is accepted")
    _check(save.stars.has("grove"), "Legacy import never drops existing stars")
    _check(save.solved.size() >= solved_before, "Legacy import merges instead of replacing")
    var bogus := "SH1.deadbeef." + Marshalls.utf8_to_base64("{\"stars\":[\"grove\"]}")
    _check(not save.import_legacy(bogus), "A tampered legacy code is rejected")


func _settings_round_trip() -> void:
    var root := _make_root()
    var path := StoragePaths.portable_settings_path(root)
    DirAccess.make_dir_recursive_absolute(path.get_base_dir())
    var config := ConfigFile.new()
    config.set_value("audio", "music", 0.35)
    config.set_value("video", "quality", "low")
    _check(config.save(path) == OK, "Settings write to the portable root")
    var reread := ConfigFile.new()
    _check(reread.load(path) == OK, "Settings read back from the portable root")
    _check(is_equal_approx(float(reread.get_value("audio", "music", 1.0)), 0.35), "Settings values survive a round trip")
    _check(String(reread.get_value("video", "quality", "")) == "low", "Settings text values survive a round trip")


func _check(result: bool, message: String) -> void:
    if result:
        print("PASS: ", message)
    else:
        errors += 1
        push_error(message)
