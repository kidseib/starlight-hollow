extends SceneTree

var errors := 0
# 478: the old time-based name could collide with a leftover scratch folder from
# an earlier run and fail four checks. The fixed marker plus this process id
# cannot collide with another run; the folder is emptied at the start and
# removed at the end, and `_finalize()` removes it on any early quit too.
const SCRATCH_MARKER := "storage-paths-smoke-478"
var base := "user://%s-pid%d" % [SCRATCH_MARKER, OS.get_process_id()]


func _initialize() -> void:
    call_deferred("_run")


func _finalize() -> void:
    _remove_tree(base)


func _run() -> void:
    _remove_tree(base)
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

    StoragePaths.configure_test_root(root_a)
    _check(StoragePaths.portable() and StoragePaths.test_root_active(), "A test install can opt into portable paths")
    _check(StoragePaths.save_base() == StoragePaths.portable_save_base(root_a), "The injected root drives the normal save path")
    _check(StoragePaths.settings_path() == StoragePaths.portable_settings_path(root_a), "The injected root drives settings")
    StoragePaths.configure_test_root(root_a, "dev")
    _check(StoragePaths.profile_for_run() == "dev", "The injected profile is explicit")
    _check(StoragePaths.save_base("dev") == StoragePaths.portable_save_base(root_a, "dev"), "Developer progress has a separate root")
    _check(StoragePaths.settings_path("dev") == StoragePaths.portable_settings_path(root_a, "dev"), "Developer settings are separate")
    StoragePaths.configure_test_root(root_a, "normal")

    var fresh_root := ProjectSettings.globalize_path(base).path_join("fresh-install")
    StoragePaths.configure_test_root(fresh_root)
    _check(StoragePaths.prepare() == OK, "A writable fresh install prepares its data folders")
    _check(DirAccess.dir_exists_absolute(fresh_root.path_join("data/logs")), "Logs live under the portable data root")
    _check(DirAccess.dir_exists_absolute(fresh_root.path_join("data/screenshots")), "Screenshots live under the portable data root")
    _check(not FileAccess.file_exists(StoragePaths.save_base() + "-0.json"), "A fresh install starts without inherited progress")

    # An unwritable install has to fail the same way on Windows as on Linux, so
    # the simulation cannot rely on chmod (absent on Windows). A file standing
    # where the data folder belongs makes every directory and file write below
    # it fail on every platform, which is the real condition being tested.
    var readonly_root := ProjectSettings.globalize_path(base).path_join("readonly-install")
    DirAccess.make_dir_recursive_absolute(readonly_root)
    var blocker := readonly_root.path_join("data")
    _write(blocker, "not a directory")
    StoragePaths.configure_test_root(readonly_root)
    var readonly_result := StoragePaths.ensure_writable()
    _check(readonly_result != OK, "An unwritable install reports a save failure")
    _check(StoragePaths.portable_error() != OK, "The storage error is visible to the game")
    DirAccess.remove_absolute(blocker)

    var auto_root := ProjectSettings.globalize_path(base).path_join("no-auto-import")
    var auto_legacy := "user://starlight-hollow-adventure-0.json"
    var previous_legacy := FileAccess.get_file_as_string(auto_legacy)
    _write(auto_legacy, '{"version":1,"revision":42}')
    StoragePaths.configure_test_root(auto_root)
    StoragePaths.prepare()
    _check(not FileAccess.file_exists(StoragePaths.save_base() + "-0.json"), "Prepare never silently imports a user:// save")
    _check(StoragePaths.migrate_legacy() == 1, "Legacy adoption remains an explicit call")
    _check(FileAccess.file_exists(StoragePaths.save_base() + "-0.json"), "Explicit legacy adoption copies the save")
    var adopt_root := ProjectSettings.globalize_path(base).path_join("first-run-adopt")
    StoragePaths.configure_test_root(adopt_root)
    _check(StoragePaths.prepare() == OK, "A portable first run prepares before adoption")
    _check(StoragePaths.adopt_legacy_once() == 1, "The first portable run adopts the old save")
    _check(FileAccess.file_exists(StoragePaths.save_base() + "-0.json"), "The adopted save is ready before loading")
    _check(StoragePaths.adopt_legacy_once() == 0, "Adoption happens only once")
    if previous_legacy.is_empty():
        DirAccess.remove_absolute(ProjectSettings.globalize_path(auto_legacy))
    else:
        _write(auto_legacy, previous_legacy)
    StoragePaths.clear_test_root()

    var legacy := "user://starlight-hollow-adventure-legacy-test-%d.json" % Time.get_ticks_usec()
    _write(legacy, "{\"version\":1}")
    var candidates := StoragePaths.legacy_candidates()
    _check(legacy in candidates, "Legacy saves are discoverable for an explicit import")
    _check(not FileAccess.file_exists(StoragePaths.portable_save_base(root_b) + "-0.json"),
        "Discovering a legacy save does not auto-import it")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(legacy))
    _remove_tree(base)
    print("Storage paths smoke: %d failure(s)" % errors)
    quit(1 if errors else 0)


func _remove_tree(path: String) -> void:
    var dir := DirAccess.open(path)
    if dir == null:
        return
    dir.list_dir_begin()
    var name := dir.get_next()
    while name != "":
        var child := path.path_join(name)
        if dir.current_is_dir():
            _remove_tree(child)
        else:
            DirAccess.remove_absolute(ProjectSettings.globalize_path(child))
        name = dir.get_next()
    dir.list_dir_end()
    DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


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
