extends SceneTree

var errors := 0
var base := "user://storage-paths-%d" % Time.get_ticks_usec()


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    var root_a := ProjectSettings.globalize_path(base).path_join("install-a")
    var root_b := ProjectSettings.globalize_path(base).path_join("install-b")
    var root_c := ProjectSettings.globalize_path(base).path_join("install-c")
    _check(StoragePaths.portable_save_base(root_a, "normal") == root_a.path_join("data/saves/normal/starlight-hollow-adventure"),
        "Normal save lives under the install's data folder")
    _check(StoragePaths.portable_save_base(root_a, "dev") != StoragePaths.portable_save_base(root_a, "normal"),
        "Developer saves use a separate profile")
    _check(StoragePaths.portable_save_base(root_a, "../../escape") == StoragePaths.portable_save_base(root_a, "normal"),
        "Unknown profiles cannot escape the data folder")
    _check(StoragePaths.portable_settings_path(root_a, "normal") == root_a.path_join("data/settings/normal.cfg"),
        "Settings live beside, not inside, save slots")

    var save_a := StoragePaths.portable_save_base(root_a)
    _check(DirAccess.make_dir_recursive_absolute(save_a.get_base_dir()) == OK, "Install A creates its own save directory")
    _write(save_a + "-0.json", "{\"version\":1,\"revision\":3}")
    _write(StoragePaths.portable_settings_path(root_a), "[comfort]\nvoice=0.4\n")
    _check(FileAccess.get_file_as_string(save_a + "-0.json").contains("\"revision\":3"), "Install A stores its own progress")
    _check(not FileAccess.file_exists(StoragePaths.portable_save_base(root_b) + "-0.json"), "Install B starts empty")
    _check(not FileAccess.file_exists(StoragePaths.portable_settings_path(root_b)), "Install B has independent settings")

    DirAccess.make_dir_recursive_absolute(root_c.get_base_dir())
    _copy_dir(root_a, root_c)
    _check(FileAccess.get_file_as_string(StoragePaths.portable_save_base(root_c) + "-0.json").contains("\"revision\":3"),
        "Moving the install folder preserves progress")
    _check(FileAccess.get_file_as_string(StoragePaths.portable_settings_path(root_c)).contains("voice=0.4"),
        "Moving the install folder preserves settings")

    var legacy_base := ProjectSettings.globalize_path(base).path_join("legacy-save")
    var migrated_base := ProjectSettings.globalize_path(base).path_join("migrated-save")
    var legacy_settings := legacy_base + "-settings.cfg"
    _write(legacy_base + "-0.json", '{"version":1,"revision":7}')
    _write(legacy_settings, "[comfort]\nlarge=true\n")
    var migrated := StoragePaths.migrate_between(legacy_base, migrated_base, legacy_settings, migrated_base + "-settings.cfg")
    _check(migrated == 2, "A legacy save and its settings can be adopted once")
    _check(FileAccess.get_file_as_string(migrated_base + "-0.json").contains("\"revision\":7"), "The adopted slot keeps its progress")
    _check(StoragePaths.migrate_between(legacy_base, migrated_base, legacy_settings, migrated_base + "-settings.cfg") == 0,
        "Adoption never overwrites an existing portable slot")

    var legacy := "user://starlight-hollow-adventure-legacy-test-%d.json" % Time.get_ticks_usec()
    _write(legacy, "{\"version\":1}")
    var candidates := StoragePaths.legacy_candidates()
    _check(legacy in candidates, "Legacy saves are discoverable for an explicit import")
    _check(not FileAccess.file_exists(StoragePaths.portable_save_base(root_b) + "-0.json"),
        "Discovering a legacy save does not auto-import it")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(legacy))
    DirAccess.remove_absolute(ProjectSettings.globalize_path(base))
    print("Storage paths smoke: %d failure(s)" % errors)
    quit(1 if errors else 0)


func _copy_dir(from: String, to: String) -> void:
    var dir := DirAccess.open(from)
    if dir == null:
        return
    DirAccess.make_dir_recursive_absolute(to)
    dir.list_dir_begin()
    var name := dir.get_next()
    while name != "":
        var source := from.path_join(name)
        var dest := to.path_join(name)
        if dir.current_is_dir():
            _copy_dir(source, dest)
        else:
            DirAccess.copy_absolute(source, dest)
        name = dir.get_next()
    dir.list_dir_end()


func _write(path: String, text: String) -> void:
    DirAccess.make_dir_recursive_absolute(path.get_base_dir())
    var file := FileAccess.open(path, FileAccess.WRITE)
    if file:
        file.store_string(text)
        file.close()


func _check(result: bool, message: String) -> void:
    if result:
        print("PASS: ", message)
    else:
        errors += 1
        push_error(message)
