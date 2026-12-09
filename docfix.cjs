const fs = require("fs");
function load(p){ return fs.readFileSync(p,"utf8").replace(/\r\n/g,"\n"); }
function save(p,t){ fs.writeFileSync(p, t.replace(/\n/g,"\r\n")); }
let r = load("README.md");
r = r.replace("chapter 1\n**85.2 s**, chapter 2 **32/0**, resume **8/0**, route **39/0**, returns walk\n**44/0**.", "chapter 1\n**85.5 s** (bar under 86), chapter 2 **32/0**, resume **8/0**, route **39/0**,\nreturns walk **44/0** — all five re-run on the stamp's code (`4ada09a`).");
save("README.md", r);
const block = fs.readFileSync("/tmp/msblock2.txt","utf8").replace(/\r\n/g,"\n").trimEnd().split("\n");
const ms = load("MISSION_STATE.md").split("\n");
const at = ms.findIndex((l)=>l.startsWith("# Starlight Hollow — Mission State"));
save("MISSION_STATE.md", ms.slice(0,at+1).concat([""],block,"",ms.slice(at+1)).join("\n"));
let h = load("HANDOFF.md");
h = h.replace("returns 44/0. Part B (one W-09 landmark) is not started; landmarks stay 6/10.", "returns 44/0 — all five re-measured on the stamp's code `4ada09a` at\n`docs/iterations/113-gates-on-the-stamp.md`. Part B (one W-09 landmark) is not\nshipped; landmarks stay 6/10, and the four remaining targets must be enumerated\nby name before the next art pass.");
save("HANDOFF.md", h);
let b = load("docs/BACKLOG.md");
b = b.replace("Four recorded targets remain. |", "Four recorded targets remain, but they are **not enumerated in one place**: the notes list only what was replaced. Enumerate the four by name and file before the next Part B pass, then author one. |");
save("docs/BACKLOG.md", b);
console.log("docs ok", r.includes("85.5 s"), h.includes("113-gates"), b.includes("not enumerated"));
