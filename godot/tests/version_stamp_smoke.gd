extends SceneTree

## 312: before this file, no test read a version at all. A grep of `tests/` and
## `tools/qa/` for `godot-alpha` found nothing, so a build could carry one stamp
## in `godot/VERSION`, another in `project.godot` and a third in its own boot
## line, and every gate would stay green (audit 310, §8).
##
## This check reads the three places a version actually comes from, by three
## different roads, and fails if any two disagree or if the string is not the
## `godot-alpha.<n>.<n>` form the release workflow accepts (AGENTS.md §13):
##
##   1. `res://VERSION` — the file `build.ps1` writes `BUILD.txt` from.
##   2. `config/version="…"` in `res://project.godot` — read as text, so the
##      file on disk is checked and not only what the engine loaded.
##   3. `application/config/version` as the running engine holds it — the value
##      the boot line prints as `version=…` and the pack carries in
##      `project.binary`.
##
## Nine checks, always the same nine, so the suite's pass count moves by a known
## number. It reads no game value and changes nothing.

const FORM := "^godot-alpha\\.[0-9]+\\.[0-9]+$"

var errors := 0


func _initialize() -> void:
        call_deferred("_run")


func _run() -> void:
        var file := _text("res://VERSION").strip_edges()
        var project := _text("res://project.godot")
        var literal := _config_version(project)
        var live := str(ProjectSettings.get_setting("application/config/version", ""))

        _check(not file.is_empty(), "godot/VERSION reads and is not empty (%s)" % file)
        _check(_well_formed(file), "VERSION is the godot-alpha.<n>.<n> form (%s)" % file)
        _check(not literal.is_empty(), "project.godot carries config/version as text")
        _check(_well_formed(literal), "project.godot's config/version is the godot-alpha.<n>.<n> form (%s)" % literal)
        _check(not live.is_empty(), "the running engine holds application/config/version")
        _check(_well_formed(live), "the running engine's version is the godot-alpha.<n>.<n> form (%s)" % live)
        _check(file == literal, "VERSION and project.godot agree (%s vs %s)" % [file, literal])
        _check(file == live, "VERSION and the running engine agree (%s vs %s)" % [file, live])
        _check(literal == live, "project.godot's text and the running engine agree (%s vs %s)" % [literal, live])

        print("Version stamp smoke: %d failure(s)" % errors)
        quit(1 if errors else 0)


## The whole file as text, or "" if it cannot be opened.
func _text(path: String) -> String:
        var handle := FileAccess.open(path, FileAccess.READ)
        if handle == null:
                printerr("FAIL: cannot open %s (error %d)" % [path, FileAccess.get_open_error()])
                return ""
        var body := handle.get_as_text()
        handle.close()
        return body


## The literal `config/version="…"` line in project.godot, as written. The engine
## holds the setting either way; this is what the file on disk says.
func _config_version(project: String) -> String:
        for line in project.split("\n"):
                var trimmed := line.strip_edges()
                if trimmed.begins_with("config/version="):
                        var value := trimmed.trim_prefix("config/version=").strip_edges()
                        return value.trim_prefix("\"").trim_suffix("\"")
        return ""


func _well_formed(value: String) -> bool:
        var pattern := RegEx.new()
        if pattern.compile(FORM) != OK:
                return false
        return pattern.search(value) != null and pattern.search(value).get_string() == value


func _check(ok: bool, label: String) -> void:
        if ok:
                print("PASS: ", label)
        else:
                errors += 1
                printerr("FAIL: ", label)
