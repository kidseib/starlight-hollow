#!/usr/bin/perl
# 689a: apply the explorer.gd and meadow.gd edits with exact LF text.
use strict; use warnings;
my $root = "/c/Users/error/freebuff/projects/StarlightHollow";
sub slurp { my ($f) = @_; open my $fh, "<:raw", $f or die "$f: $!"; local $/; my $s = <$fh>; close $fh; return $s; }
sub spit { my ($f, $s) = @_; open my $fh, ">:raw", $f or die "$f: $!"; print $fh $s; close $fh; }
sub rep {
    my ($sref, $lit, $rep, $name) = @_;
    my $i = index($$sref, $lit);
    die "NO MATCH: $name\n" if $i < 0;
    my $n = 0;
    while ($i >= 0) { $n++; $i = index($$sref, $lit, $i + 1); }
    die "MULTI MATCH: $name ($n)\n" if $n > 1;
    $i = index($$sref, $lit);
    substr($$sref, $i, length($lit), $rep);
}

my $ex = slurp("$root/godot/player/explorer.gd");
my $ex_crlf = index($ex, "\r\n") >= 0;
$ex =~ s/\r\n/\n/g;
rep(\$ex, "signal glide_hint\n",
    "signal glide_hint\n## 689a: a fall with room while the hands are full (a carried lesson stone, the\n## carried lantern or a beat). One short line, on a cooldown; it never spends\n## the one-time glide hint, which is not saved.\nsignal glide_blocked_hint\n", "signal");
rep(\$ex, "const GLIDE_HINT_ROOM := 0.90\n",
    "const GLIDE_HINT_ROOM := 0.90\n## 689a: seconds before the hands-full hint may show again.\nconst GLIDE_BLOCKED_HINT_COOL := 6.0\n", "const");
rep(\$ex, "const GLIDE_MOTES := 12\n",
    "## 689a: the leaf sits this far ahead of her feet (body local -Z) so the chase\n## camera sees it past her body; measured in docs/qa/689a-glide-fix.md.\nconst GLIDE_LEAF_FORWARD := -0.62\nconst GLIDE_MOTES := 12\n", "motes");
rep(\$ex, "var glide_hinted := false\n",
    "var glide_hinted := false\n## 689a: cooldown of the hands-full hint, seconds.\nvar glide_blocked_hint_cool := 0.0\n", "var");
rep(\$ex, "\t\tglide_time += delta\n",
    "\t\tglide_time += delta\n\t\tglide_blocked_hint_cool = maxf(0.0, glide_blocked_hint_cool - delta)\n", "tick");
rep(\$ex, "\t\t\t\tglide_hinted = true\n\t\t\t\tglide_hint.emit()\n",
    "\t\t\t\tglide_hinted = true\n\t\t\t\tglide_hint.emit()\n\t\t# 689a: the same fall with room while the hands are full gets one short\n\t\t# line that says why the leaf stays shut. It does not touch glide_hinted.\n\t\tif not gliding and glide_blocked and holding_jump and not spring_air and velocity.y < 0.0 \\\n\t\t\t\tand glide_time > GLIDE_HINT_AIR and glide_blocked_hint_cool <= 0.0:\n\t\t\tvar below_blocked := _ground_below(global_position)\n\t\t\tif below_blocked > -1.0e8 and global_position.y - below_blocked > GLIDE_HINT_ROOM:\n\t\t\t\tglide_blocked_hint_cool = GLIDE_BLOCKED_HINT_COOL\n\t\t\t\tglide_blocked_hint.emit()\n", "hint");
rep(\$ex, "\tglide_leaf.visible = false\n\tif is_instance_valid(body):",
    "\tglide_leaf.visible = false\n\tglide_leaf.position = Vector3(0.0, 0.0, GLIDE_LEAF_FORWARD)\n\tif is_instance_valid(body):", "leafpos");
$ex =~ s/\n/\r\n/g if $ex_crlf;
spit("$root/godot/player/explorer.gd", $ex);
print "explorer.gd ok (crlf=$ex_crlf)\n";

my $m = slurp("$root/godot/world/meadow.gd");
my $m_crlf = index($m, "\r\n") >= 0;
$m =~ s/\r\n/\n/g;
my $arrow = "\xe2\x86\x91";
my $dash = "\xe2\x80\x94";
my $line = "\texplorer.glide_hint.connect(func() -> void: hud.show_hint(\"$arrow  Hold jump to glide on a leaf\"))";
rep(\$m, $line . "\n",
    $line . "\n\t# 689a: hands full (a carried lesson stone, the carried lantern or a beat): one\n\t# short line that says why the leaf stays shut; the glide hint is not spent.\n\texplorer.glide_blocked_hint.connect(func() -> void: hud.show_hint(\"Hands full $dash put it down to glide\"))\n", "meadow");
$m =~ s/\n/\r\n/g if $m_crlf;
spit("$root/godot/world/meadow.gd", $m);
print "meadow.gd ok (crlf=$m_crlf)\n";
