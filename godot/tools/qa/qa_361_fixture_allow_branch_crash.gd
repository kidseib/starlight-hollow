extends "res://tools/qa/qa_base.gd"

## Piece 361 audit: mimics a guarded early-exit branch (qa_238_secrets RESUME
## shape): the branch awaits a helper and then calls _allow_early_exit(). If the
## helper crashes, does the opt-out still apply?

var mode := "1"


func _branch_work() -> void:
	await _frames(1)
	var missing: Node = null
	var path_missing := missing.get_path()
	print("AUD361_FIXTURE unreachable path=%s" % str(path_missing))


func _scenario() -> void:
	await _frames(2)
	if mode == "1":
		await _branch_work()
		_allow_early_exit()
		return
	_check(true, "never reached")
	_complete()
