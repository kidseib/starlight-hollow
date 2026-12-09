const fs=require("fs"); const p="docs/iterations/112-ledge-grab.md"; let t=fs.readFileSync(p,"utf8").replace(/\r\n/g,"\n");
t=t.replace("then pulls up for 0.42 s. `qa_ledge_beat` measures **17.5 ms** from the press\nto the catch (the engine reports 0.0: the same frame), and the child stands on\nthe 3.19 m top for 12 physics frames.","then pulls up for 0.42 s. `qa_ledge_beat` measures **10.0 ms** from the press\nto the catch (the engine reports 0.0: the same frame), and the child stands on\nthe 3.19 m top for 98 physics frames and is still there after 0.8 s.");
t=t.replace("## Not done in this pass","""## The hop after the pull-up

The press that started the catch stayed `pending_jump` for the whole grab,
because the grab path returns before the input flag is cleared. When the pull
ended, the flag re-armed the jump buffer and the child hopped off the top about
12 frames later. The catch and the end of the pull now clear `pending_jump` as
well as `jump_buffer`, and a 0.15 s grace covers the landing. The probe now
checks both the frames on top and the settled feet after 0.8 s: 14 checks, 0
failures, 98 frames on top, settled 3.21 m on a 3.19 m top.

## Not done in this pass""");
fs.writeFileSync(p,t.replace(/\n/g,"\r\n"));
console.log("note final", t.includes("98 frames"));
