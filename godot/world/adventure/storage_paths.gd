class_name StoragePaths
extends RefCounted

## Resolves mutable game data for a portable Windows install. Exported Windows
## builds keep saves, settings, logs and screenshots beside the EXE. Editor,
## headless and mobile runs keep the historical user:// paths so old saves and
## test fixtures continue to load.

const DATA_DIR := "data"
const LEGACY_BASE := "user://starlight-hollow-adventure"
const PROFILES := ["normal", "dev"]


static var _portable_cache := -1


static func portable() -> bool:
    if _portable_cache != -1:
        return _portable_cache == 1
    if not OS.has_feature("windows") or OS.has_feature("editor"):
        _portable_cache = 0
        return false
    var root := portable_root(OS.get_executable_path().get_base_dir())
    if DirAccess.make_dir_recursive_absolute(root) != OK:
        _portable_cache = 0
        return false
    var probe := root.path_join(".starlight-write-test")
    var file := FileAccess.open(probe, FileAccess.WRITE)
    if file == null:
        _portable_cache = 0
        return false
    file.store_string("ok")
    file.close()
    DirAccess.remove_absolute(probe)
    _portable_cache = 1
    return true


static func root() -> String:
    if portable():
        return portable_root(OS.get_executable_path().get_base_dir())
    return ProjectSettings.globalize_path("user://")


static func portable_root(exe_dir: String) -> String:
    return exe_dir.path_join(DATA_DIR)


static func profile_for_run() -> String:
    return "dev" if developer_enabled() else "normal"


static func sanitize_profile(profile: String) -> String:
    return profile if profile in PROFILES else "normal"


static func portable_save_base(exe_dir: String, profile := "normal") -> String:
    return portable_root(exe_dir).path_join("saves").path_join(sanitize_profile(profile)).path_join("starlight-hollow-adventure")


static func portable_settings_path(exe_dir: String, profile := "normal") -> String:
    return portable_root(exe_dir).path_join("settings").path_join(sanitize_profile(profile) + ".cfg")


static func save_base(profile := "normal") -> String:
    var safe := sanitize_profile(profile)
    if portable():
        return portable_save_base(OS.get_executable_path().get_base_dir(), safe)
    if safe == "normal":
        return LEGACY_BASE
    return LEGACY_BASE + "-" + safe


static func settings_path(profile := "normal") -> String:
    var safe := sanitize_profile(profile)
    if portable():
        return portable_settings_path(OS.get_executable_path().get_base_dir(), safe)
    if safe == "normal":
        return LEGACY_BASE + "-settings.cfg"
    return LEGACY_BASE + "-" + safe + "-settings.cfg"


static func log_dir() -> String:
    return root().path_join("logs") if portable() else "user://logs"


static func screenshot_dir() -> String:
    return root().path_join("screenshots") if portable() else "user://screenshots"


static func cache_dir() -> String:
    return root().path_join("cache") if portable() else "user://cache"


static func ensure_parent(path: String) -> Error:
    return DirAccess.make_dir_recursive_absolute(path.get_base_dir())


static func prepare(profile := "normal") -> Error:
    var made := ensure_parent(save_base(profile))
    if made != OK:
        return made
    made = ensure_parent(settings_path(profile))
    if made != OK:
        return made
    migrate_legacy(profile)
    return OK


static func migrate_between(source_base: String, target_base: String, source_settings: String, target_settings: String) -> int:
    var copied := 0
    ensure_parent(target_base)
    ensure_parent(target_settings)
    for slot in 2:
        var source := "%s-%d.json" % [source_base, slot]
        var target := "%s-%d.json" % [target_base, slot]
        if FileAccess.file_exists(source) and not FileAccess.file_exists(target):
            if DirAccess.copy_absolute(source, target) == OK:
                copied += 1
    if FileAccess.file_exists(source_settings) and not FileAccess.file_exists(target_settings):
        if DirAccess.copy_absolute(source_settings, target_settings) == OK:
            copied += 1
    return copied


static func migrate_legacy(profile := "normal") -> int:
    if not portable() or profile != "normal":
        return 0
    var marker := root().path_join(".legacy-imported")
    if FileAccess.file_exists(marker):
        return 0
    var copied := migrate_between(LEGACY_BASE, save_base("normal"), LEGACY_BASE + "-settings.cfg", settings_path("normal"))
    if copied > 0:
        var file := FileAccess.open(marker, FileAccess.WRITE)
        if file:
            file.store_string("Migrated once from user:// on first portable launch.")
            file.close()
    return copied


static func ensure_writable() -> Error:
    var base := save_base("normal")
    var parent := base.get_base_dir()
    var made := prepare("normal")
    if made != OK:
        return made
    var probe := parent.path_join(".starlight-write-test")
    var file := FileAccess.open(probe, FileAccess.WRITE)
    if file == null:
        return FileAccess.get_open_error()
    file.store_string("ok")
    file.close()
    DirAccess.remove_absolute(probe)
    return OK


static func developer_enabled() -> bool:
    var args := OS.get_cmdline_args()
    if "--dev" in args or "--developer" in args:
        return true
    if not portable():
        return OS.is_debug_build()
    var opt_in := root().path_join("developer.enabled")
    return FileAccess.file_exists(opt_in)


static func legacy_candidates() -> Array[String]:
    var result: Array[String] = []
    var dir := DirAccess.open("user://")
    if dir == null:
        return result
    dir.list_dir_begin()
    var name := dir.get_next()
    while name != "":
        if not dir.current_is_dir() and (name.begins_with("starlight-hollow-adventure-") or name == "starlight-hollow-adventure-settings.cfg"):
            result.append("user://" + name)
        name = dir.get_next()
    dir.list_dir_end()
    result.sort()
    return result


static func describe() -> String:
    return "portable=%s root=%s profile=%s" % [portable(), root(), profile_for_run()]
