class_name NarrationLog
extends RefCounted

## Small, bounded record of narration lifecycle events for the developer
## console. It never affects playback; it only makes stale-cue bugs visible.
##
## The log used to reopen, seek and close a file on every line. That put disk
## I/O on the main thread at exactly the moments a guide line or a lesson solve
## was landing, which is the worst possible time to spend a frame. Keep one
## append-only handle for the run and let the OS buffer the writes; the in-memory
## ring remains authoritative for the developer console.

const LIMIT := 160

static var events: Array[Dictionary] = []
static var last_played := ""
static var _log_path := ""
static var _log_root := ""
static var _log_file: FileAccess


static func add(status: String, id: String, zone: String, source: String, reason := "") -> void:
    if status == "playing" and not id.is_empty():
        last_played = id
    var event := {
        "status": status,
        "id": id,
        "zone": zone,
        "source": source,
        "reason": reason,
        "time": Time.get_ticks_msec(),
    }
    events.append(event)
    _append(event)
    if events.size() > LIMIT:
        events.pop_front()


static func cancel_zone(zone: String, reason: String) -> void:
    add("cancelled", "", zone, "travel", reason)


static func _append(event: Dictionary) -> void:
    if _log_file == null or _log_root != StoragePaths.root():
        _close_file()
        _log_root = StoragePaths.root()
        var log_dir := StoragePaths.log_dir()
        DirAccess.make_dir_recursive_absolute(log_dir)
        _log_path = log_dir.path_join("narration-%d.log" % Time.get_unix_time_from_system())
        _log_file = FileAccess.open(_log_path, FileAccess.WRITE)
    if _log_file == null:
        return
    _log_file.store_line(JSON.stringify(event))
    if _log_file.get_error() != OK:
        _close_file()


static func flush() -> void:
    if _log_file != null:
        _log_file.flush()


static func _close_file() -> void:
    if _log_file != null:
        _log_file.flush()
        _log_file.close()
        _log_file = null


static func describe(limit := 24) -> String:
    var lines: Array[String] = []
    var first := maxi(0, events.size() - limit)
    for i in range(first, events.size()):
        var event: Dictionary = events[i]
        lines.append("%6d ms  %-9s  %-24s  zone=%s  source=%s  %s" % [
            int(event.time), event.status, event.id, event.zone, event.source, event.reason,
        ])
    return "\n".join(lines) if not lines.is_empty() else "No narration events yet."
