class_name StoragePaths
extends RefCounted

## Resolves mutable game data for a portable Windows install. Exported Windows
## builds keep saves, settings, logs and screenshots beside the EXE. Editor,
## headless and mobile runs keep the historical user:// paths so old saves and
## test fixtures continue to load. Tests may inject an explicit install root.

const DATA_DIR := "data"
const LEGACY_BASE := "user://starlight-hollow-adventure"
const PROFILES := ["normal", "dev"]

static var _root_override := ""
static var _profile_override := ""
static var _portable_cache := -1
static var _portable_error := OK


static func configure_test_root(root: String, profile := "normal") -> void:
    _root_override = root.simplify_path()
    _profile_override = sanitize_profile(profile)
    _portable_cache = -1
    _portable_error = OK


static func clear_test_root() -> void:
    _root_override = ""
    _profile_override = ""
    _portable_cache = -1
    _portable_error = OK


static func test_root_active() -> bool:
    return not _root_override.is_empty()


static func portable() -> bool:
    if not _root_override.is_empty():
        return true
    if _portable_cache != -1:
        return _portable_cache == 1
    var target := OS.has_feature("windows") and not OS.has_feature("editor")
    _portable_cache = 1 if target else 0
    if target:
        _probe_portable_root()
    return target


static func portable_error() -> Error:
    return _portable_error


static func root() -> String:
    if not _root_override.is_empty():
        return portable_root(_root_override)
    if portable():
        return portable_root(OS.get_executable_path().get_base_dir())
    return ProjectSettings.globalize_path("user://")


static func portable_root(exe_dir: String) -> String:
    return exe_dir.path_join(DATA_DIR)


static func profile_for_run() -> String:
    if not _profile_override.is_empty():
        return _profile_override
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
        var install := _root_override if not _root_override.is_empty() else OS.get_executable_path().get_base_dir()
        return portable_save_base(install, safe)
    if safe == "normal":
        return LEGACY_BASE
    return LEGACY_BASE + "-" + safe


static func settings_path(profile := "normal") -> String:
    var safe := sanitize_profile(profile)
    if portable():
        var install := _root_override if not _root_override.is_empty() else OS.get_executable_path().get_base_dir()
        return portable_settings_path(install, safe)
    if safe == "normal":
        return LEGACY_BASE + "-settings.cfg"
    return LEGACY_BASE + "-" + safe + "-settings.cfg"


static func log_dir() -> String:
    return root().path_join("logs")


static func screenshot_dir() -> String:
    return root().path_join("screenshots")


static func cache_dir() -> String:
    return root().path_join("cache")


static func ensure_parent(path: String) -> Error:
    return DirAccess.make_dir_recursive_absolute(path.get_base_dir())


static func prepare(profile := "normal") -> Error:
    var made := ensure_parent(save_base(profile))
    if made != OK:
        return made
    made = ensure_parent(settings_path(profile))
    if made != OK:
        return made
    made = DirAccess.make_dir_recursive_absolute(log_dir())
    if made != OK:
        return made
    made = DirAccess.make_dir_recursive_absolute(screenshot_dir())
    if made != OK:
        return made
    return DirAccess.make_dir_recursive_absolute(cache_dir())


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


## Explicit adoption. prepare() never calls this; the game opts in once on a
## portable first run so an Alpha 7 save keeps loading after moving the game.
static func migrate_legacy(profile := "normal") -> int:
    if not portable() or profile != "normal":
        return 0
    return migrate_between(LEGACY_BASE, save_base("normal"), LEGACY_BASE + "-settings.cfg", settings_path("normal"))


static func adopt_legacy_once(profile := "normal") -> int:
    if not portable() or profile != "normal":
        return 0
    var marker := root().path_join("legacy-import.checked")
    if FileAccess.file_exists(marker):
        return 0
    var copied := migrate_legacy(profile)
    var file := FileAccess.open(marker, FileAccess.WRITE)
    if file:
        file.store_string("checked")
        file.close()
    return copied


static func ensure_writable() -> Error:
    var made := prepare("normal")
    if made != OK:
        _portable_error = made
        return made
    var parent := save_base("normal").get_base_dir()
    var probe := parent.path_join(".starlight-write-test")
    var file := FileAccess.open(probe, FileAccess.WRITE)
    if file == null:
        _portable_error = FileAccess.get_open_error()
        return _portable_error
    file.store_string("ok")
    file.close()
    DirAccess.remove_absolute(probe)
    _portable_error = OK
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
    var error_text := "ok" if _portable_error == OK else "error=%d" % _portable_error
    return "portable=%s root=%s profile=%s writable=%s" % [portable(), root(), profile_for_run(), error_text]


static func _probe_portable_root() -> void:
    var root_dir := portable_root(OS.get_executable_path().get_base_dir())
    var made := DirAccess.make_dir_recursive_absolute(root_dir)
    if made != OK:
        _portable_error = made
        return
    var probe := root_dir.path_join(".starlight-write-test")
    var file := FileAccess.open(probe, FileAccess.WRITE)
    if file == null:
        _portable_error = FileAccess.get_open_error()
        return
    file.store_string("ok")
    file.close()
    DirAccess.remove_absolute(probe)
    _portable_error = OK
