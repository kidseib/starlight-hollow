#!/bin/bash
# 647b diagnostic copy 2 of qa_third_person (prints only; checks untouched).
set -e
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
D=/c/Users/error/freebuff/build/647b-diag/run2
rm -rf "$D"; mkdir -p "$D"
cp "$ROOT/godot/tools/qa/qa_base.gd" "$D/qa_base.gd"
cp "$ROOT/godot/tools/qa/qa_third_person.gd" "$D/qa_third_person.gd"
sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$D/qa_third_person.gd"
awk '
/^\t\tvar assisted: bool = explorer.current_target == target$/ {
  print
  print "\t\tvar _hc = explorer.aim.get_collider()"
  print "\t\tprint(\"DIAG_BAND d=%.2f direct=%s assisted=%s pitch=%.4f yaw=%.4f cam=%s camf=%.3f safe=%.3f hit=%s hitzap=%s cur=%s blocked=%s focus=%s\") % [d, str(direct), str(assisted), explorer.look_pitch, explorer.rotation.y, str(explorer.camera.global_position), asin(clampf((-explorer.camera.global_basis.z).y, -1.0, 1.0)), explorer._cam_safe, str(_hc.get_path()) + \":\" + (_hc.get_class() if _hc != null else \"-\"), str(_hc is ZapTarget), str(explorer.current_target.get_path() if explorer.current_target != null else \"-\"), str(explorer.aim_blocked), str(explorer.aim_focus_point)])"
  next
}
{ print }
' "$D/qa_third_person.gd" > "$D/tmp.gd" && mv "$D/tmp.gd" "$D/qa_third_person.gd"
# steep-down and aim-line prints: look_pitch history at arrival (after travel) and before the steep look
awk '
/^\t\tvar focus_check := / { print }
{ print }
' "$D/qa_third_person.gd" > /dev/null
grep -c "DIAG_" "$D/qa_third_person.gd"
