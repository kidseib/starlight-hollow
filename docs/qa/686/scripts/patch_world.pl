#!/usr/bin/perl
# Piece 686: world hooks (Grove glide gap, glide block while carrying a stone,
# first-time hint words). CRLF kept.
use strict; use warnings;

sub load_file { my $p = shift; local $/; open my $fh, '<:raw', $p or die "$p: $!"; my $s = <$fh>; close $fh; return \$s; }
sub save_file { my ($p, $r) = @_; open my $fh, '>:raw', $p or die "$p: $!"; print $fh $$r; close $fh; print "written $p\n"; }
sub patch {
    my ($r, $name, $old, $new) = @_;
    my $i = index($$r, $old);
    die "MISS $name\n" if $i < 0;
    substr($$r, $i, length($old)) = $new;
    print "ok $name\n";
}

my $ir = load_file('godot/world/adventure/island_runtime.gd');
patch($ir, 'ir-var', "var meadow_answer\r\n",
"var meadow_answer\r\n".
"## 686: the Grove glide gap (take-off ledge, 10 m gap, landing terrace, wind\r\n".
"## lantern). Preloaded: a new class_name needs an editor rescan to register.\r\n".
"const GlideGapScript := preload(\"res://world/glide_gap.gd\")\r\n".
"var glide_gap: Node3D = null\r\n");
patch($ir, 'ir-hook', "\tif id == \"grove\":\r\n\t\t_add_meadow_answer()\r\n",
"\tif id == \"grove\":\r\n\t\t_add_meadow_answer()\r\n\t\t_add_glide_gap()\r\n");
patch($ir, 'ir-func', "func _add_meadow_answer() -> void:\r\n",
"## 686: the Grove glide gap. Site chosen from the clearance scan in\r\n".
"## docs/qa/686/logs/site_scan.log and site_scan2.log: the strip x in [-42,-10],\r\n".
"## z in [-11,-9] holds nothing but flat ground (the nearest trunk is at\r\n".
"## (-4, -10), 3.4 m behind the last step). It does not move any Grove content.\r\n".
"func _add_glide_gap() -> void:\r\n".
"\tif not OS.get_environment(\"STARLIGHT_QA_NO_GLIDE_GAP\").is_empty():\r\n".
"\t\treturn\r\n".
"\tvar at := Vector3(-18.0, 0.0, -10.0)\r\n".
"\tglide_gap = GlideGapScript.new()\r\n".
"\tadd_child(glide_gap)\r\n".
"\tglide_gap.setup(at, _ground_at(at.x, at.z), Vector3(-1.0, 0.0, 0.0))\r\n".
"\tglide_gap.rewarded.connect(func() -> void:\r\n".
"\t\tnarrated.emit([\"\", \"The wind lantern is lit! The leaf carried you across.\"]))\r\n".
"\r\n".
"\r\n".
"func _add_meadow_answer() -> void:\r\n");
save_file('godot/world/adventure/island_runtime.gd', $ir);

my $mw = load_file('godot/world/meadow.gd');
patch($mw, 'hint', "explorer.glide_hint.connect(func() -> void: hud.show_hint(\"\xE2\x86\x91  Hold to float down on your sail\"))",
"explorer.glide_hint.connect(func() -> void: hud.show_hint(\"\xE2\x86\x91  Hold jump to glide on a leaf\"))");
patch($mw, 'blocked', "func _glide_blocked() -> bool:\r\n\tif is_instance_valid(star_lantern) and star_lantern.carrying:\r\n\t\treturn true\r\n\treturn is_instance_valid(entry_beat)\r\n",
"func _glide_blocked() -> bool:\r\n".
"\tif is_instance_valid(star_lantern) and star_lantern.carrying:\r\n".
"\t\treturn true\r\n".
"\t# 686: a carry-lesson stone in her hand is never flown over a drop: the\r\n".
"\t# glide is not offered while a loose stone is carried.\r\n".
"\tif is_instance_valid(island):\r\n".
"\t\tfor lesson: LessonStation in island.lessons:\r\n".
"\t\t\tif lesson.carrying >= 0:\r\n".
"\t\t\t\treturn true\r\n".
"\treturn is_instance_valid(entry_beat)\r\n");
save_file('godot/world/meadow.gd', $mw);
